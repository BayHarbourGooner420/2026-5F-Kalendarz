import SwiftUI

struct Editor: View {
    @Environment(\.dismiss) private var dismiss
    @State var item: Entry
    let existing: Bool
    let commit: (Entry, Bool) -> Void
    @State private var confirm = false

    var body: some View {
        NavigationStack {
            Form {
                TextField("Tytuł", text: $item.title)
                TextField("Miejsce", text: $item.location)
                DatePicker("Termin", selection: $item.date)
                Picker("Kalendarz", selection: $item.theme) {
                    ForEach(SystemDate.allCases) { Text($0.rawValue).tag($0.rawValue) }
                }
                Section("Opis") { TextEditor(text: $item.notes).frame(minHeight: 110) }
                if existing {
                    Button("Usuń wydarzenie", role: .destructive) { confirm = true }
                        .confirmationDialog("Usunąć wydarzenie?", isPresented: $confirm, titleVisibility: .visible) {
                            Button("Usuń", role: .destructive) { commit(item, true) }
                            Button("Anuluj", role: .cancel) {}
                        }
                }
            }
            .navigationTitle(existing ? "Edytuj wydarzenie" : "Nowe wydarzenie")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Anuluj") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Zapisz") { commit(item, false) }
                        .disabled(item.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
}
