// Copyright 2023–2026 Skip
import SwiftUI

struct StatePlayground: View {
    @State private var tapCount = 0
    @State private var hasStateTapped: Bool? // Test optional vars
    @State private var tapCountObservable: TapCountObservable
    @State private var tapCountStruct: TapCountStruct
    @State private var tapCountRepository = TapCountRepository() // Test ForEach observable
    @State private var idToggle = false

    init() {
        // Test that we can initialze state property wrappers
        _tapCountObservable = State(initialValue: TapCountObservable())
        _tapCountStruct = State(wrappedValue: TapCountStruct())
    }

    var body: some View {
        List {
            Section {
                NavigationLink("Push another", value: PlaygroundType.state)
                NavigationLink("Push binding view") {
                    StatePlaygroundDestinationBindingView(tapCount: $tapCount)
                }
            }
            Section {
                if hasStateTapped == true {
                    Text("State tap count: \(tapCount)")
                } else {
                    Text("Tap below to increment state tap count")
                }
                Button("State") {
                    tapCount += 1
                    hasStateTapped = true
                }
                StatePlaygroundBindingView(tapCount: $tapCount)
            }
            Section {
                Text("Observable tap count: \(tapCountObservable.tapCount)")
                Button("Observable") {
                    tapCountObservable.tapCount += 1
                }
                StatePlaygroundBindingView(tapCount: $tapCountObservable.tapCount)
            }
            Section {
                Text("Struct tap count: \(tapCountStruct.tapCount)")
                Button("Struct") {
                    tapCountStruct.tapCount += 1
                }
                StatePlaygroundStructBindingView(tapCountStruct: $tapCountStruct)
            }
            Section {
                Text("Struct tap count (field): \(tapCountStruct.tapCount)")
                Button("Struct (field)") {
                    tapCountStruct.tapCount += 1
                }
                StatePlaygroundBindingView(tapCount: $tapCountStruct.tapCount)
            }
            Section {
                ForEach(tapCountRepository.items) { item in
                    Text("Repository item tap count: \(item.tapCount)")
                }
                Button("Add item") { tapCountRepository.add() }
                Button("Increment last") { tapCountRepository.increment() }
            }
            Section {
                NavigationLink("ForEach state") {
                    StatePlaygroundForEachView()
                }
            }
            Section {
                VStack {
                    StatePlaygroundIdView()
                        .id(idToggle)
                    Button("Refresh") {
                        idToggle.toggle()
                    }
                }
            }
        }
        .onChange(of: tapCount) {
            logger.log("onChange(of: tapCount): \($0)")
        }
        .onChange(of: tapCountObservable.tapCount) {
            logger.log("onChange(of: tapCountObservable.tapCount): \($0)")
        }
        .onChange(of: tapCountStruct.tapCount) {
            logger.log("onChange(of: tapCountStruct.tapCount): \($0)")
        }
        .toolbar {
            PlaygroundSourceLink(file: "StatePlayground.swift")
        }
    }
}

struct StatePlaygroundBindingView: View {
    @Binding var tapCount: Int
    var body: some View {
        Button("Binding") {
            tapCount += 1
        }
    }
}

struct StatePlaygroundStructBindingView: View {
    @Binding var tapCountStruct: TapCountStruct
    var body: some View {
        Button("Binding") {
            tapCountStruct.tapCount += 1
        }
    }
}

struct StatePlaygroundDestinationBindingView: View {
    @Binding var tapCount: Int

    var body: some View {
        VStack {
            SubView1(tapCount: _tapCount)
            SubView2(tapCount: _tapCount)
        }
        .navigationTitle("Binding View")
    }

    struct SubView1: View {
        @Binding var tapCount: Int

        var body: some View {
            Button("Bound tap count 1: \(tapCount)") {
                tapCount += 1
            }
            .buttonStyle(.bordered)
        }
    }

    struct SubView2: View {
        @Binding var tapCount: Int

        var body: some View {
            Button("Bound tap count 2: \(tapCount)") {
                tapCount += 1
            }
            .buttonStyle(.bordered)
        }
    }
}

struct StatePlaygroundForEachView: View {
    @State private var tapCount = 0

    var body: some View {
        VStack {
            ForEach(0..<1) { i in
                Text("ForEach taps: \(tapCount)")
                    .onTapGesture {
                        tapCount += 1
                    }
            }
        }
    }
}

struct StatePlaygroundIdView: View {
    @State private var count = 0

    var body: some View {
        VStack {
            Text("Count for id: \(count)")
            Button("Increment") {
                count += 1
            }
        }
    }
}
