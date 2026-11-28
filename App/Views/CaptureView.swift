import EventKit
import EventKitUI
import SwiftData
import SwiftUI

struct CaptureView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \Place.name) private var places: [Place]
    @Query private var items: [Item]
    @State private var text = ""
    @State private var draft = Parsed()
    @State private var saved: String?
    @State private var showCalendar = false
    @FocusState private var focused: Bool

    private var people: [String] { Array(Set(items.compactMap(\.who))).sorted() }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    TextField("Remind me to…", text: $text, axis: .vertical)
                        .font(.title2.weight(.semibold))
                        .lineLimit(2...6)
                        .focused($focused)
                        .padding()
                        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 20))

                    if !text.isEmpty {
                        preview
                    } else if let saved {
                        Label("Got it: \(saved)", systemImage: "checkmark.circle.fill")
                            .foregroundStyle(.tint)
                    } else {
                        Text("Try “Ask Sam about the invoice when I get to work” or “Call Dana by 4pm”. Tap the mic on the keyboard to speak.")
                            .foregroundStyle(.secondary)
                    }
                }
                .padding()
            }
            .navigationTitle("Remind Me To")
            .onAppear { focused = true }
            .onChange(of: text) {
                draft = Parser.parse(text, places: places.map(\.name), people: people)
            }
            .sheet(isPresented: $showCalendar) {
                EventEditView(title: draft.what, start: draft.due ?? .now) { showCalendar = false }
                    .ignoresSafeArea()
            }
        }
    }

    /// "Here's what I understood" — every part can be fixed before saving.
    private var preview: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("HERE'S WHAT I GOT").font(.caption.weight(.bold)).foregroundStyle(.secondary)

            TextField("What", text: $draft.what).font(.headline)

            if let due = draft.due {
                HStack {
                    DatePicker("When", selection: Binding(get: { due }, set: { draft.due = $0 }))
                    Button { draft.due = nil } label: { Image(systemName: "xmark.circle.fill") }
                        .buttonStyle(.plain).foregroundStyle(.secondary)
                        .accessibilityLabel("Remove time")
                }
            } else {
                Button("Add a time") {
                    draft.due = Calendar.current.date(byAdding: .hour, value: 1, to: .now)
                }
            }

            if places.isEmpty {
                Text("Save places like Home or Work in the Places tab to get arrival reminders.")
                    .font(.footnote).foregroundStyle(.secondary)
            } else {
                Picker("Where", selection: $draft.place) {
                    Text("Anywhere").tag(String?.none)
                    ForEach(places) { Text($0.name).tag(Optional($0.name)) }
                }
            }

            TextField("Who (optional)", text: Binding(get: { draft.who ?? "" },
                                                      set: { draft.who = $0.isEmpty ? nil : $0 }))

            HStack {
                Button("Save", action: save)
                    .buttonStyle(.borderedProminent)
                    .disabled(draft.what.isEmpty)
                if draft.due != nil {
                    Button("Add to calendar") { showCalendar = true }
                        .buttonStyle(.bordered)
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 20))
    }

    private func save() {
        let item = Item(text: draft.what, who: draft.who, due: draft.due, placeName: draft.place)
        context.insert(item)
        let place = places.first { $0.name == item.placeName }
        Task {
            await Alerts.ask()
            Alerts.schedule(item, place: place)
        }
        saved = item.text
        text = ""
    }
}

/// Apple's own "new event" sheet. The app never reads the calendar.
struct EventEditView: UIViewControllerRepresentable {
    let title: String
    let start: Date
    let onDone: () -> Void

    func makeUIViewController(context: Context) -> EKEventEditViewController {
        let store = EKEventStore()
        let event = EKEvent(eventStore: store)
        event.title = title
        event.startDate = start
        event.endDate = start.addingTimeInterval(30 * 60)
        let controller = EKEventEditViewController()
        controller.eventStore = store
        controller.event = event
        controller.editViewDelegate = context.coordinator
        return controller
    }

    func updateUIViewController(_ controller: EKEventEditViewController, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(onDone: onDone) }

    final class Coordinator: NSObject, EKEventEditViewDelegate {
        let onDone: () -> Void
        init(onDone: @escaping () -> Void) { self.onDone = onDone }
        func eventEditViewController(_ controller: EKEventEditViewController, didCompleteWith action: EKEventEditViewAction) {
            onDone()
        }
    }
}
