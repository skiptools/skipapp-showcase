// Copyright 2023–2026 Skip
import SwiftUI

struct MenuPlayground: View {
    @State private var primaryActionCount = 0
    @State private var disabledItemTapCount = 0
    @State private var isBold = false
    @State private var size = "Small"
    @State private var sort = "Name"

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                Menu("Default") {
                    Button("Option 1") { logger.log("Option 1") }
                    Button("Option 2") { logger.log("Option 2") }
                    Button("Option 3") { logger.log("Option 3") }
                }
                Menu("PrimaryAction: \(primaryActionCount)") {
                    Button("Option 1") { logger.log("Option 1") }
                    Button("Option 2") { logger.log("Option 2") }
                    Button("Option 3") { logger.log("Option 3") }
                } primaryAction: {
                    primaryActionCount += 1
                }
                Menu(".buttonStyle(.bordered)") {
                    Button("Option 1") { logger.log("Option 1") }
                    Button("Option 2") { logger.log("Option 2") }
                    Button("Option 3") { logger.log("Option 3") }
                }
                .buttonStyle(.bordered)
                Menu {
                    Button("Option 1") { logger.log("Option 1") }
                    Button("Option 2") { logger.log("Option 2") }
                    Button("Option 3") { logger.log("Option 3") }
                } label: {
                    Label("Label", systemImage: "heart.fill")
                }
                Menu("Label items") {
                    Button(action: { logger.log("Option 1") }) { Label("Option 1", systemImage: "heart.fill") }
                    Button(action: { logger.log("Option 2") }) { Label("Option 2", systemImage: "heart.fill") }
                    Button(action: { logger.log("Option 3") }) { Label("Option 3", systemImage: "heart.fill") }
                }
                Menu(".disabled(true) items: \(disabledItemTapCount)") {
                    Button("Option 1") { logger.log("Option 1") }
                    Button("Option 2") { disabledItemTapCount += 1 }
                        .disabled(true)
                    Button(action: { disabledItemTapCount += 1 }) { Label("Option 3", systemImage: "heart.fill") }
                        .disabled(true)
                    Menu("Nested") {
                        Button("Option 4") { disabledItemTapCount += 1 }
                    }
                    .disabled(true)
                    Section("Section") {
                        Button("Option 5") { disabledItemTapCount += 1 }
                    }
                    .disabled(true)
                }
                Menu("Toggle & Picker: \(isBold ? "bold" : "regular"), \(size), \(sort)") {
                    Toggle("Bold", isOn: $isBold)
                    Picker("Size", selection: $size) {
                        Text("Small").tag("Small")
                        Text("Large").tag("Large")
                    }
                    Picker("Sort", selection: $sort) {
                        Text("Name").tag("Name")
                        Text("Date").tag("Date")
                    }
                    .pickerStyle(.menu)
                }
                Menu("Text & Divider") {
                    Text("Text")
                    Button("Option 1") { logger.log("Option 1") }
                    Divider()
                    Button("Option 2") { logger.log("Option 2") }
                    Button("Option 3") { logger.log("Option 3") }
                }
                Menu("Section") {
                    Section("Section") {
                        Button("Option 1") { logger.log("Option 1") }
                    }
                    Button("Option 2") { logger.log("Option 2") }
                    Button("Option 3") { logger.log("Option 3") }
                }
                Menu("Nested menu") {
                    Menu("Nested") {
                        Button("Option 1") { logger.log("Option 1") }
                        Button("Option 2") { logger.log("Option 2") }
                        Menu("Nested Again") {
                            Button("Option 3") { logger.log("Option 3") }
                        }
                    }
                    Button("Option 3") { logger.log("Option 3") }
                    Button("Option 4") { logger.log("Option 4") }
                }
            }
            .toolbar {
                Menu("Menu") {
                    Button("Option 1") { logger.log("Option 1") }
                    Button("Option 2") { logger.log("Option 2") }
                    Button("Option 3") { logger.log("Option 3") }
                }
            }
            .padding()
        }
        .toolbar {
            PlaygroundSourceLink(file: "LabelPlayground.swift")
        }
    }
}
