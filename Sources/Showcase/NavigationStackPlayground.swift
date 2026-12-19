// Copyright 2023–2026 Skip
import SwiftUI

struct NavigationStackPlayground: View {
    @Environment(\.dismiss) private var dismiss
    @State private var isPathBindingSheetPresented = false
    @State private var isPathBindingSheetWithInitialStackPresented = false
    @State private var isNavigationPathBindingSheetPresented = false
    @State private var nextIsPresented = false
    @State private var selectedItem: PathElement? = nil

    var body: some View {
        VStack(spacing: 16) {
            Button("Pop") {
                dismiss()
            }
            Button("Present with binding") {
                nextIsPresented = true
            }
            Button("Present with item binding") {
                selectedItem = PathElement(rawValue: 42)
            }
            Button("Path binding sheet") {
                isPathBindingSheetPresented = true
            }
            Button("Path binding sheet with initial stack") {
                isPathBindingSheetWithInitialStackPresented = true
            }
            Button("NavigationPath binding sheet") {
                isNavigationPathBindingSheetPresented = true
            }
            Divider()
            NavigationLink("NavigationLink") {
                Text("Pushed")
            }
            NavigationLink("NavigationLink .buttonStyle") {
                Text("Pushed")
            }
            .buttonStyle(.borderedProminent)
        }
        .navigationDestination(isPresented: $nextIsPresented) {
            Text("Pushed")
        }
        .navigationDestination(item: $selectedItem) { item in
            ItemDestinationView(item: item, previousSelectedItem: $selectedItem)
        }
        .sheet(isPresented: $isPathBindingSheetPresented) {
            PathBindingSheetContentView()
        }
        .sheet(isPresented: $isPathBindingSheetWithInitialStackPresented) {
            PathBindingSheetContentView(initialPath: [PathElement(rawValue: 1), PathElement(rawValue: 2)])
        }
        .sheet(isPresented: $isNavigationPathBindingSheetPresented) {
            NavigationPathBindingSheetContentView()
        }
        .toolbar {
            PlaygroundSourceLink(file: "NavigationStackPlayground.swift")
        }
    }
}

struct PathBindingSheetContentView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var path: [PathElement] = []

    init(initialPath: [PathElement] = []) {
        _path = State(initialValue: initialPath)
    }

    var body: some View {
        NavigationStack(path: $path) {
            PathElementView(element: PathElement(rawValue: 0), path: $path)
                .navigationDestination(for: PathElement.self) { element in
                    PathElementView(element: element, path: $path)
                }
                #if os(macOS)
                .toolbar {
                    Button("Dismiss") {
                        dismiss()
                    }
                }
                #else
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    Button("Dismiss") {
                        dismiss()
                    }
                }
                #endif
        }
    }
}

struct NavigationPathBindingSheetContentView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var path = NavigationPath()

    var body: some View {
        NavigationStack(path: $path) {
            NavigationPathElementView(element: PathElement(rawValue: 0), path: $path)
                .navigationDestination(for: PathElement.self) { element in
                    NavigationPathElementView(element: element, path: $path)
                }
                .navigationDestination(for: String.self) { value in
                    VStack(spacing: 16) {
                        Text("Value: \(value)")
                        Button("path.append(\(value + " X "))") {
                            path.append(value + " X ")
                        }
                        Button("path.removeLast()") {
                            path.removeLast()
                        }
                    }
                    #if os(macOS)
                    .navigationTitle(value)
                    #else
                    .navigationTitle(value)
                    .navigationBarTitleDisplayMode(.large)
                    #endif
                }
                #if os(macOS)
                .toolbar {
                    Button("Dismiss") {
                        dismiss()
                    }
                }
                #else
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    Button("Dismiss") {
                        dismiss()
                    }
                }
                #endif
        }
    }
}

struct PathElement: RawRepresentable, Hashable, CustomStringConvertible {
    let rawValue: Int
    var description: String {
        return rawValue.description
    }
}

struct PathElementView: View {
    @Environment(\.dismiss) private var dismiss
    let element: PathElement
    @Binding var path: [PathElement]

    var body: some View {
        VStack(spacing: 16) {
            Text("Path: \(path.map(\.description).joined(separator: ", "))")
            NavigationLink("Navigate forward", value: PathElement(rawValue: maxElement() + 1))
            if !path.isEmpty {
                Button("Navigate back") {
                    dismiss()
                }
            }
            Button("path.append(\(maxElement() + 1))") {
                path.append(PathElement(rawValue: maxElement() + 1))
            }
            Button("path += [\(maxElement() + 1), \(maxElement() + 2)]") {
                path += [PathElement(rawValue: maxElement() + 1), PathElement(rawValue: maxElement() + 2)]
            }
            if !path.isEmpty {
                Button("path.removeLast()") {
                    path.removeLast()
                }
            }
            if path.count >= 2 {
                Button("path.removeLast(2)") {
                    path.removeLast(2)
                }
                Button("path.removeLast(2); path.append(\(maxElement() + 1))") {
                    let next = PathElement(rawValue: maxElement() + 1)
                    path.removeLast(2)
                    path.append(next)
                }
                Button("path.reverse()") {
                    path.reverse()
                }
            }
        }
        .navigationTitle(element.description)
    }

    private func maxElement() -> Int {
        return path.max(by: { $0.rawValue < $1.rawValue })?.rawValue ?? 0
    }
}

struct NavigationPathElementView: View {
    @Environment(\.dismiss) private var dismiss
    let element: PathElement
    @Binding var path: NavigationPath

    var body: some View {
        VStack(spacing: 16) {
            Text("Path count: \(path.count)")
            NavigationLink("Navigate forward", value: PathElement(rawValue: path.count + 1))
            if !path.isEmpty {
                Button("Navigate back") {
                    dismiss()
                }
            }
            Button("path.append(\(path.count + 1))") {
                path.append(PathElement(rawValue: path.count + 1))
            }
            Button("path += [\(path.count + 1), \(path.count + 2)]") {
                let count = path.count
                path.append(PathElement(rawValue: count + 1))
                path.append(PathElement(rawValue: count + 2))
            }
            Button("path.append(\"X\")") {
                path.append("X")
            }
            if !path.isEmpty {
                Button("path.removeLast()") {
                    path.removeLast()
                }
            }
            if path.count >= 2 {
                Button("path.removeLast(2)") {
                    path.removeLast(2)
                }
            }
        }
        .navigationTitle(element.description)
    }
}

struct ItemDestinationView: View {
    @Environment(\.dismiss) private var dismiss
    let item: PathElement
    @Binding var previousSelectedItem: PathElement?
    @State private var nextSelectedItem: PathElement? = nil

    var body: some View {
        VStack(spacing: 16) {
            Text("Item value: \(item.rawValue)")
            Button("Navigate back (dismiss)") {
                dismiss()
            }
            Button("Navigate back (set nil)") {
                previousSelectedItem = nil
            }
            Button("Navigate forward to \(item.rawValue + 1)") {
                nextSelectedItem = PathElement(rawValue: item.rawValue + 1)
            }
        }
        .navigationTitle("Item \(item.rawValue)")
        .navigationDestination(item: $nextSelectedItem) { nextItem in
            ItemDestinationView(item: nextItem, previousSelectedItem: $nextSelectedItem)
        }
    }
}
