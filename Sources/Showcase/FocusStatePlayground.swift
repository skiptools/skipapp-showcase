// Copyright 2025–2026 Skip
import SwiftUI

struct FocusStatePlayground: View {
    @State private var textA = ""
    @State private var textB = ""

    @FocusState private var focusBool: Bool
    @FocusState private var focusEnum: FocusField?

    var body: some View {
        Form {
            NavigationLink("Push") { Text("Pushed") }
            Text("Boolean: \(focusBool.description)")
            Text("Enum: \(focusEnum == .textA ? "A" : (focusEnum == .textB ? "B" : "nil"))")
            TextField("textA", text: $textA)
               .focused($focusBool)
               .focused($focusEnum, equals: .textA)
            TextField("textB", text: $textB)
                .focused($focusEnum, equals: .textB)
            Button("Set focus to A via Boolean") { focusBool = true }
            Button("Set focus to A via Enum") { focusEnum = .textA }
            Button("Set focus to B via Enum") { focusEnum = .textB }
            Button("Nil Enum") { focusEnum = nil }
        }
    }
}

enum FocusField: Int {
    case textA
    case textB
}
