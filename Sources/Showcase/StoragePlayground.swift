// Copyright 2023–2026 Skip
import SwiftUI

struct StoragePlayground: View {
    @AppStorage("boolAppStorage") private var boolAppStorage = false
    @AppStorage("doubleAppStorage") private var doubleAppStorage = 5.0
    @AppStorage("enumAppStorage") private var enumAppStorage = E.first

    let doubleAppStorageValues = [1.0, 5.0, 10.0, 20.0, 25.0]

    enum E: Int {
        case first, second, third
    }

    var body: some View {
        VStack(spacing: 16) {
            VStack {
                Text("Double AppStorage")
                Picker("Double AppStorage", selection: $doubleAppStorage) {
                    ForEach(doubleAppStorageValues, id: \.self) {
                        Text(String(Int($0)))
                    }
                }
                .pickerStyle(.segmented)
            }
            HStack {
                Text("Enum AppStorage")
                Spacer()
                Picker("Enum AppStorage", selection: $enumAppStorage) {
                    Text("First").tag(E.first)
                    Text("Second").tag(E.second)
                    Text("Third").tag(E.third)
                }
            }
            Toggle("Bool AppStorage", isOn: $boolAppStorage)
            NavigationLink("Push binding") {
                StoragePlaygroundBindingView(binding: $boolAppStorage)
            }
            NavigationLink("Push another", value: PlaygroundType.storage)
        }
        .padding()
        .toolbar {
            PlaygroundSourceLink(file: "StoragePlayground.swift")
        }
    }
}

struct StoragePlaygroundBindingView: View {
    @Binding var binding: Bool

    var body: some View {
        Toggle("Storage", isOn: $binding)
            .padding()
            .navigationTitle("Storage Binding")
    }
}
