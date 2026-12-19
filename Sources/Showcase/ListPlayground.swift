// Copyright 2023–2026 Skip
import SwiftUI

enum ListPlaygroundType: String, CaseIterable {
    case fixedContent
    case indexedContent
    case collectionContent
    case forEachContent
    case sectioned
    case empty
    case emptyItems
    case plainStyle
    case plainStyleSectioned
    case plainStyleEmpty
    case refreshable
    case hiddenBackground
    case hiddenBackgroundPlainStyle
    case editActions
    case observableEditActions
    case sectionedEditActions
    case plainStyleSectionedEditActions
    case onMoveDelete
    case swipeActions
    case positioned
    case badges
    case separatorAlignment
    case rowModifiers

    var title: String {
        switch self {
        case .fixedContent:
            return "Fixed Content"
        case .indexedContent:
            return "Indexed Content"
        case .collectionContent:
            return "Collection Content"
        case .forEachContent:
            return "ForEach Content"
        case .sectioned:
            return "Sectioned"
        case .empty:
            return "Empty"
        case .emptyItems:
            return "Empty Items"
        case .plainStyle:
            return "Plain Style"
        case .plainStyleSectioned:
            return "Plain Style Sectioned"
        case .plainStyleEmpty:
            return "Plain Style Empty"
        case .refreshable:
            return "Refreshable"
        case .hiddenBackground:
            return "Hidden Background"
        case .hiddenBackgroundPlainStyle:
            return "Hidden Background Plain Style"
        case .editActions:
            return "EditActions"
        case .sectionedEditActions:
            return "Sectioned EditActions"
        case .observableEditActions:
            return "Observable Plain Style EditActions"
        case .plainStyleSectionedEditActions:
            return "Plain Style Sectioned EditActions"
        case .onMoveDelete:
            return ".onMove, .onDelete"
        case .swipeActions:
            return ".swipeActions"
        case .positioned:
            return "Positioned"
        case .badges:
            return "Badges"
        case .separatorAlignment:
            return "Separator Alignment"
        case .rowModifiers:
            return "Row Modifiers"
        }
    }
}

struct ListPlayground: View {
    @State private var editActionsModel = ObservableEditActionsListPlayground.Model()

    var body: some View {
        List {
            ForEach(ListPlaygroundType.allCases, id: \.self) { type in
                NavigationLink(type.title, value: type)
            }
        }
        .toolbar {
            PlaygroundSourceLink(file: "ListPlayground.swift")
        }
        .navigationDestination(for: ListPlaygroundType.self) {
            switch $0 {
            case .fixedContent:
                FixedContentListPlayground()
                    .navigationTitle($0.title)
            case .indexedContent:
                IndexedContentListPlayground()
                    .navigationTitle($0.title)
            case .collectionContent:
                CollectionContentListPlayground()
                    .navigationTitle($0.title)
            case .forEachContent:
                ForEachContentListPlayground()
                    .navigationTitle($0.title)
            case .sectioned:
                SectionedListPlayground()
                    .navigationTitle($0.title)
            case .empty:
                EmptyListPlayground()
                    .navigationTitle($0.title)
            case .emptyItems:
                EmptyItemsListPlayground()
                    .navigationTitle($0.title)
            case .plainStyle:
                PlainStyleListPlayground()
                    .navigationTitle($0.title)
            case .plainStyleSectioned:
                PlainStyleSectionedListPlayground()
                    .navigationTitle($0.title)
            case .plainStyleEmpty:
                PlainStyleEmptyListPlayground()
                    .navigationTitle($0.title)
            case .refreshable:
                RefreshableListPlayground()
                    .navigationTitle($0.title)
            case .hiddenBackground:
                HiddenBackgroundListPlayground()
                    .navigationTitle($0.title)
            case .hiddenBackgroundPlainStyle:
                HiddenBackgroundPlainStyleListPlayground()
                    .navigationTitle($0.title)
            case .editActions:
                EditActionsListPlayground()
                    .navigationTitle($0.title)
            case .observableEditActions:
                ObservableEditActionsListPlayground(model: editActionsModel)
                    .navigationTitle($0.title)
            case .sectionedEditActions:
                SectionedEditActionsListPlayground()
                    .navigationTitle($0.title)
            case .plainStyleSectionedEditActions:
                PlainStyleSectionedEditActionsListPlayground()
                    .navigationTitle($0.title)
            case .onMoveDelete:
                OnMoveDeleteListPlayground()
                    .navigationTitle($0.title)
            case .swipeActions:
                SwipeActionsListPlayground()
                    .navigationTitle($0.title)
            case .positioned:
                PositionedListPlayground()
                    .navigationTitle($0.title)
            case .badges:
                BadgeListPlayground()
                    .navigationTitle($0.title)
            case .separatorAlignment:
                SeparatorAlignmentListPlayground()
                    .navigationTitle($0.title)
            case .rowModifiers:
                RowModifiersListPlayground()
                    .navigationTitle($0.title)
            }
        }
    }
}

struct FixedContentListPlayground: View {
    var body: some View {
        List {
            Group {
                Text("Row 1")
                Text("Row 2")
            }
            VStack {
                Text("Row 3a")
                Text("Row 3b")
            }
        }
    }
}

struct IndexedContentListPlayground: View {
    var body: some View {
        List(100..<200) {
            Text("Row \($0)")
        }
    }
}

struct CollectionContentListPlayground: View {
    struct ListItem {
        let i: Int
        let s: String
    }

    func items() -> [ListItem] {
        var items: [ListItem] = []
        for i in 0..<100 {
            items.append(ListItem(i: i, s: "Item \(i)"))
        }
        return items
    }

    var body: some View {
        List(items(), id: \.i) {
            Text($0.s)
        }
    }
}

struct ForEachContentListPlayground: View {
    struct ListItem {
        let id: UUID // Test ID serialization
        let i: Int
        let s: String
    }

    func items() -> [ListItem] {
        var items: [ListItem] = []
        for i in 0..<10 {
            items.append(ListItem(id: UUID(), i: i, s: "Foreach object row \(i)"))
        }
        return items
    }

    var body: some View {
        List {
            Text("Standalone row 1")
            ForEach(0..<10) { index in
                Text("ForEach index row: \(index)")
            }
            .padding()
            .border(.blue)
            Text("Standalone row 2")
            ForEach(items(), id: \.id) {
                Text($0.s)
            }
            .padding()
            .border(.yellow)
            Text("Standalone row 3")
            ForEach(0..<10) { index1 in
                ForEach(1..<3) { index2 in
                    Text("Nested ForEach row: \(index1).\(index2)")
                }
            }
            .padding()
            .border(.green)
        }
    }
}

struct SectionedListPlayground: View {
    var body: some View {
        List {
            Section("Section 1") {
                Text("Row 1.1")
                SectionedListSectionContent(prefix: 1)
            }
            Section {
                Text("Row 2.1")
                SectionedListSectionContent(prefix: 2)
            } header: {
                Text("Section 2")
            } footer: {
                Text("Footer 2")
            }
            .padding(8)
            .border(.blue)
            ForEach(0..<2) { index in
                SectionedListSection(index: index)
            }
        }
    }
}

struct SectionedListSection: View {
    let index: Int

    var body: some View {
        Section("Section \(index)") {
            Text("Row \(index).1")
            SectionedListSectionContent(prefix: index)
        }
    }
}

struct SectionedListSectionContent: View {
    let prefix: Int

    var body: some View {
        ForEach(0..<10) { index in
            Text("ForEach row: \(prefix).\(index)")
        }
    }
}

struct EmptyListPlayground: View {
    var body: some View {
        List {
        }
    }
}

struct EmptyItemsListPlayground: View {
    var body: some View {
        List {
            EmptyView()
            Text("After initial empty row")
            Section("Section 1") {
                EmptyView()
                Text("After initial section empty row")
                EmptyView()
                Text("After another section empty row")
            }
            Section("Section 2") {
                Text("Before final section empty row")
                EmptyView()
            }
            Text("Before final empty row")
            EmptyView()
        }
    }
}

struct PlainStyleListPlayground: View {
    var body: some View {
        List(0..<100) {
            Text("Row \($0)")
        }
        .listStyle(.plain)
    }
}

struct PlainStyleSectionedListPlayground: View {
    var body: some View {
        List {
            Section("Section 1") {
                Text("Row 1.1")
                ForEach(0..<30) { index in
                    Text("ForEach row: 1.\(index)")
                }
            }
            Section {
                Text("Row 2.1")
                ForEach(0..<30) { index in
                    Text("ForEach row: 2.\(index)")
                }
            } header: {
                Text("Section 2")
            } footer: {
                Text("Footer 2")
            }
            Section {
                ForEach(0..<30) { index in
                    Text("ForEach row: 3.\(index)")
                }
            } footer: {
                Text("Footer 3")
            }
        }
        .listStyle(.plain)
    }
}

struct PlainStyleEmptyListPlayground: View {
    var body: some View {
        List {
        }
        .listStyle(.plain)
    }
}

struct RefreshableListPlayground: View {
    @Observable
    class Model {
        var items: [Int] = {
            var items: [Int] = []
            for i in 0..<50 {
                items.append(i)
            }
            return items
        }()
    }

    @State private var model = Model()

    var body: some View {
        List(model.items, id: \.self) { item in
            Text(verbatim: "Item \(item)")
        }
        .refreshable {
            do { try await Task.sleep(nanoseconds: 3_000_000_000) } catch { }
            let min = model.items[0]
            withAnimation { model.items.insert(min - 1, at: 0) }
        }
    }
}

struct HiddenBackgroundListPlayground: View {
    var body: some View {
        ZStack {
            Color.yellow.opacity(0.5)
            List {
                Section("Standard Row Background") {
                    ForEach(0..<30) { index in
                        Text("Row: 1.\(index)")
                    }
                }
                Section {
                    ForEach(0..<30) { index in
                        Text("Row: 2.\(index)")
                    }
                    .listRowBackground(Color.pink)
                    .listRowSeparator(.hidden)
                } header: {
                    Text("Pink Row Background")
                } footer: {
                    Text("... and hidden separators")
                }
            }
            .scrollContentBackground(.hidden)
        }
    }
}

struct HiddenBackgroundPlainStyleListPlayground: View {
    var body: some View {
        ZStack {
            Color.yellow.opacity(0.5)
            List {
                Section("Section 1") {
                    ForEach(0..<30) { index in
                        Text("Row: 1.\(index)")
                    }
                }
                Section {
                    ForEach(0..<30) { index in
                        Text("Row: 2.\(index)")
                    }
                    .listRowBackground(Color.pink)
                    .listRowSeparator(.hidden)
                } header: {
                    Text("Section 2")
                } footer: {
                    Text("Footer")
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
        }
    }
}

struct EditActionsListPlayground: View {
    struct ListItem {
        let i: Int
        let s: String
        var toggled = false
    }

    @State private var items = {
        var items: [ListItem] = []
        for i in 0..<50 {
            items.append(ListItem(i: i, s: "Item \(i)"))
        }
        return items
    }()

    var body: some View {
        #if !SKIP // Skip Fuse
        List($items, id: \.i, editActions: .all) { itemBinding in
            let item = itemBinding.wrappedValue
            if item.i % 5 == 0 {
                Text("\(item.s) .deleteDisabled")
                    .deleteDisabled(true)
            } else if item.i % 4 == 0 {
                Text("\(item.s) .moveDisabled")
                    .moveDisabled(true)
            } else {
                HStack {
                    Text(item.s)
                    Spacer()
                    Toggle("isOn", isOn: itemBinding.toggled)
                        .labelsHidden()
                }
            }
        }
        #elseif !SKIP_BRIDGE // Skip Lite
        List($items, id: \.i, editActions: .all) { $item in
            if item.i % 5 == 0 {
                Text("\(item.s) .deleteDisabled")
                    .deleteDisabled(true)
            } else if item.i % 4 == 0 {
                Text("\(item.s) .moveDisabled")
                    .moveDisabled(true)
            } else {
                HStack {
                    Text(item.s)
                    Spacer()
                    Toggle("isOn", isOn: $item.toggled)
                        .labelsHidden()
                }
            }
        }
        #endif
    }
}

struct ObservableEditActionsListPlayground: View {
    #if !SKIP // Skip Fuse
    @Observable class Model {
        var items: [ListItem] = {
            var items: [ListItem] = []
            for i in 0..<50 {
                items.append(ListItem(i: i, s: "Item \(i)"))
            }
            return items
        }()
    }
    struct ListItem {
        let i: Int
        let s: String
        var toggled = false
    }

    @Bindable var model: Model

    var body: some View {
        List($model.items, id: \.i, editActions: .all) { itemBinding in
            let item = itemBinding.wrappedValue
            HStack {
                Text(item.s)
                Spacer()
                Toggle("isOn", isOn: itemBinding.toggled)
                    .labelsHidden()
            }
        }
        .listStyle(.plain)
    }
    #elseif !SKIP_BRIDGE // Skip Lite
    class Model: ObservableObject {
        @Published var items: [ListItem] = {
            var items: [ListItem] = []
            for i in 0..<50 {
                items.append(ListItem(i: i, s: "Item \(i)"))
            }
            return items
        }()
    }
    struct ListItem {
        let i: Int
        let s: String
        var toggled = false
    }

    @ObservedObject var model: Model

    var body: some View {
        List($model.items, id: \.i, editActions: .all) { $item in
            HStack {
                Text(item.s)
                Spacer()
                Toggle("isOn", isOn: $item.toggled)
                    .labelsHidden()
            }
            .listStyle(.plain)
        }
    }
    #endif
}

struct SectionedEditActionsListPlayground: View {
    @State private var items0 = {
        var items: [Int] = []
        for i in 0..<10 {
            items.append(i)
        }
        return items
    }()
    @State private var items1 = {
        var items: [Int] = []
        for i in 11..<20 {
            items.append(i)
        }
        return items
    }()
    @State private var items2 = {
        var items: [Int] = []
        for i in 21..<30 {
            items.append(i)
        }
        return items
    }()

    var body: some View {
        List {
            Section("Section 0 (Fixed)") {
                ForEach(items0, id: \.self) { item in
                    Text("Item \(item)")
                }
            }
            Section("Section 1") {
                ForEach($items1, id: \.self, editActions: .all) { $item in
                    Text("Item \(item)")
                }
            }
            Section("Section 2") {
                ForEach($items2, id: \.self, editActions: .all) { $item in
                    Text("Item \(item)")
                }
            }
        }
    }
}

struct PlainStyleSectionedEditActionsListPlayground: View {
    @State private var items0 = {
        var items: [Int] = []
        for i in 0..<10 {
            items.append(i)
        }
        return items
    }()
    @State private var items1 = {
        var items: [Int] = []
        for i in 11..<20 {
            items.append(i)
        }
        return items
    }()
    @State private var items2 = {
        var items: [Int] = []
        for i in 21..<30 {
            items.append(i)
        }
        return items
    }()

    var body: some View {
        List {
            Section("Section 0 (Fixed)") {
                ForEach(items0, id: \.self) { item in
                    Text("Item \(item)")
                }
            }
            Section("Section 1") {
                ForEach($items1, id: \.self, editActions: .all) { $item in
                    Text("Item \(item)")
                }
            }
            Section("Section 2") {
                ForEach($items2, id: \.self, editActions: .all) { $item in
                    Text("Item \(item)")
                }
            }
        }
        .listStyle(.plain)
    }
}

struct OnMoveDeleteListPlayground: View {
    @State private var items0 = {
        var items: [Int] = []
        for i in 0..<10 {
            items.append(i)
        }
        return items
    }()
    @State private var items1 = {
        var items: [Int] = []
        for i in 11..<20 {
            items.append(i)
        }
        return items
    }()
    @State private var items2 = {
        var items: [Int] = []
        for i in 21..<30 {
            items.append(i)
        }
        return items
    }()

    @State private var actionString = ""
    @State private var action: () -> Void = {}
    @State private var actionIsPresented = false

    var body: some View {
        List {
            Section(".onMove") {
                ForEach(items0, id: \.self) { item in
                    Text("Item \(item)")
                }
                .onMove { fromOffsets, toOffset in
                    actionString = "Move \(fromOffsets.count) item(s)"
                    action = {
                        withAnimation { items0.move(fromOffsets: fromOffsets, toOffset: toOffset) }
                        action = {}
                    }
                    actionIsPresented = true
                }
            }
            Section(".onDelete") {
                ForEach(items1, id: \.self) { item in
                    Text("Item \(item)")
                }
                .onDelete { offsets in
                    actionString = "Delete \(offsets.count) item(s)"
                    action = {
                        withAnimation { items1.remove(atOffsets: offsets) }
                        action = {}
                    }
                    actionIsPresented = true
                }
            }
            Section(".onMove, .onDelete") {
                ForEach(items2, id: \.self) { item in
                    Text("Item \(item)")
                }
                .onMove { fromOffsets, toOffset in
                    actionString = "Move \(fromOffsets.count) item(s)"
                    action = {
                        withAnimation { items2.move(fromOffsets: fromOffsets, toOffset: toOffset) }
                        action = {}
                    }
                    actionIsPresented = true
                }
                .onDelete { offsets in
                    actionString = "Delete \(offsets.count) item(s)"
                    action = {
                        withAnimation { items2.remove(atOffsets: offsets) }
                        action = {}
                    }
                    actionIsPresented = true
                }
            }
        }
        .confirmationDialog(actionString, isPresented: $actionIsPresented) {
            Button(actionString, role: .destructive, action: action)
        }
    }
}

struct PositionedListPlayground: View {
    var body: some View {
        VStack {
            HStack {
                Button("Button 1") {
                    logger.log("Button 1")
                }
                .frame(maxWidth: .infinity)
                Button("Button 2") {
                    logger.log("Button 2")
                }
                .frame(maxWidth: .infinity)
                Button("Button 3") {
                    logger.log("Button 3")
                }
                .frame(maxWidth: .infinity)
            }
            .padding()
            List {
                ForEach(0..<100) { i in
                    Text("Row \(i)")
                }
            }
            .listStyle(.plain)
            Text("Content below")
                .font(.largeTitle)
        }
    }
}

struct BadgeListPlayground: View {
    var body: some View {
        List {
            Section("Badge with Count") {
                Text("Messages")
                    .badge(5)
                Text("Notifications")
                    .badge(42)
                Text("No badge (count 0)")
                    .badge(0)
            }

            Section("Badge with Text") {
                Text("Updates")
                    .badge("New")
                Text("Status")
                    .badge("Active")
            }

            Section("Badge Prominence") {
                Text("Standard (default)")
                    .badge(10)
                Text("Increased prominence")
                    .badge(10)
                    .badgeProminence(.increased)
                Text("Decreased prominence")
                    .badge(10)
                    .badgeProminence(.decreased)
            }

            Section("Navigation with Badges") {
                NavigationLink {
                    Text("Detail View")
                } label: {
                    Text("Inbox")
                }
                .badge(3)

                NavigationLink {
                    Text("Detail View")
                } label: {
                    Text("Spam")
                }
                .badge("99+")
            }
        }
    }
}

struct SwipeActionsListPlayground: View {
    @State private var rows: [Int] = Array(0..<12)
    @State private var lastAction = ""
    
    var body: some View {
        VStack(spacing: 0) {
            Text(lastAction.isEmpty ? "Swipe a row" : lastAction)
                .font(.footnote)
                .foregroundStyle(.secondary)
                .padding(8)
            List {
                ForEach(rows, id: \.self) { i in
                    Text("Row \(i) — Add to favorites")
                        .swipeActions(edge: .trailing) {
                            Button("Pin") {
                                lastAction = "Pinned row \(i)"
                            }
                            .tint(.purple)

                            Button("Delete", role: .destructive) {
                                lastAction = "Deleted row \(i)"
                            }
                        }
                        .swipeActions(edge: .leading) {
                            Button("Flag") {
                                lastAction = "Flagged row \(i)"
                            }
                            .tint(.orange)
                        }
                }
            }
        }
    }
}

struct SeparatorAlignmentListPlayground: View {
    var body: some View {
        List {
            Section("Default Alignment") {
                ForEach(0..<2) { index in
                    Text("Default row \(index + 1)")
                }
            }

            Section("Custom Alignment") {
                ForEach(0..<2) { index in
                    Text("Inset row \(index + 1)")
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .alignmentGuide(.listRowSeparatorLeading) { dimensions in
                            dimensions[.leading] + 40
                        }
                        .alignmentGuide(.listRowSeparatorTrailing) { dimensions in
                            dimensions[.trailing] - 20
                        }
                }
            }

            Section {
                ForEach(0..<2) { index in
                    HStack(spacing: 12) {
                        Image(systemName: "star.fill")
                            .foregroundStyle(.orange)
                            .frame(width: 32)
                        VStack(alignment: .leading) {
                            Text("Nested row \(index + 1)")
                            Text("Separator starts at this text")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .alignmentGuide(.listRowSeparatorLeading) { dimensions in
                            dimensions[.leading]
                        }
                        Spacer()
                    }
                }
            } header: {
                Text("Nested Content")
            }
        }
    }
}

/// When a row carries the same list row modifier twice, the innermost one applies.
struct RowModifiersListPlayground: View {
    var body: some View {
        List {
            Text("Background: green")
                .listRowBackground(Color.green)
            Text("Background: green, then red")
                .listRowBackground(Color.green)
                .listRowBackground(Color.red)
            Text("Separator: hidden")
                .listRowSeparator(.hidden)
            Text("Separator: hidden, then visible")
                .listRowSeparator(.hidden)
                .listRowSeparator(.visible)
            Text("Separator: visible, then hidden")
                .listRowSeparator(.visible)
                .listRowSeparator(.hidden)
            Text("Last row")
        }
    }
}
