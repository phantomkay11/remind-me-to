import SwiftData
import SwiftUI

struct ListView: View {
    enum Show: String, CaseIterable { case today = "Today", places = "Places", people = "People", done = "Done" }

    @State private var tab = Show.today
    @Query(sort: \Item.created, order: .reverse) private var items: [Item]

    private var open: [Item] { items.filter { !$0.done } }
    private var endOfToday: Date { Calendar.current.date(byAdding: .day, value: 1, to: Calendar.current.startOfDay(for: .now))! }
    private var people: [String] { Array(Set(items.compactMap(\.who))).sorted() }
    private var placeNames: [String] { Array(Set(open.compactMap(\.placeName))).sorted() }

    var body: some View {
        NavigationStack {
            List {
                switch tab {
                case .today:
                    section("Today", open.filter { ($0.due ?? .distantFuture) < endOfToday }.sorted { $0.due! < $1.due! })
                    section("Later", open.filter { ($0.due ?? .distantPast) >= endOfToday }.sorted { $0.due! < $1.due! })
                    section("Anytime", open.filter { $0.due == nil && $0.placeName == nil })
                case .places:
                    ForEach(placeNames, id: \.self) { name in
                        section(name, open.filter { $0.placeName == name })
                    }
                case .people:
                    ForEach(people, id: \.self) { name in
                        NavigationLink(value: name) {
                            LabeledContent(name, value: "\(open.filter { $0.who == name }.count) open")
                        }
                    }
                case .done:
                    section("Done", items.filter(\.done))
                }
            }
            .overlay { if isEmpty { ContentUnavailableView("Nothing here yet", systemImage: "checklist") } }
            .safeAreaInset(edge: .top) {
                Picker("Show", selection: $tab) {
                    ForEach(Show.allCases, id: \.self) { Text($0.rawValue) }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)
                .background(.bar)
            }
            .navigationTitle("List")
            .navigationDestination(for: String.self) { PersonView(name: $0) }
        }
    }

    private var isEmpty: Bool {
        switch tab {
        case .today: open.allSatisfy { $0.due == nil && $0.placeName != nil }
        case .places: placeNames.isEmpty
        case .people: people.isEmpty
        case .done: !items.contains(where: \.done)
        }
    }

    @ViewBuilder private func section(_ title: String, _ list: [Item]) -> some View {
        if !list.isEmpty {
            Section(title) { ForEach(list) { ItemRow(item: $0) } }
        }
    }
}

struct ItemRow: View {
    @Environment(\.modelContext) private var context
    @Query private var places: [Place]
    let item: Item

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Button(action: toggle) {
                Image(systemName: item.done ? "checkmark.circle.fill" : "circle").font(.title2)
            }
            .buttonStyle(.plain)
            .foregroundStyle(.tint)
            .accessibilityLabel(item.done ? "Mark not done" : "Mark done")

            VStack(alignment: .leading, spacing: 4) {
                Text(item.text).strikethrough(item.done)
                if !item.details.isEmpty {
                    Text(item.details).font(.subheadline).foregroundStyle(.secondary)
                }
            }
        }
        .swipeActions(edge: .leading) {
            Button(item.done ? "Undo" : "Done", action: toggle).tint(.green)
        }
        .swipeActions(edge: .trailing) {
            Button("Delete", role: .destructive) {
                Alerts.cancel(item)
                context.delete(item)
            }
        }
    }

    private func toggle() {
        item.done.toggle()
        Alerts.schedule(item, place: places.first { $0.name == item.placeName })  // cancels when done
    }
}

/// Everything you have for or with one person.
struct PersonView: View {
    let name: String
    @Query(sort: \Item.created, order: .reverse) private var items: [Item]

    var body: some View {
        let mine = items.filter { $0.who == name }
        List {
            let open = mine.filter { !$0.done }
            let done = mine.filter(\.done)
            if !open.isEmpty { Section("Open") { ForEach(open) { ItemRow(item: $0) } } }
            if !done.isEmpty { Section("Done") { ForEach(done) { ItemRow(item: $0) } } }
        }
        .navigationTitle(name)
    }
}
