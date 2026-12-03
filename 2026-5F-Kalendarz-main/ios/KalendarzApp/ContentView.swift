import SwiftUI

struct ContentView: View {
    @State private var day = Date()
    @State private var draft: Entry?
    @State private var settings = false
    @State private var converter = false
    @State private var retry = 0
    @StateObject private var holidays = Holidays()
    @AppStorage("countries") private var selected = "PL,DE,US,JP,IN,TR,NG"
    @AppStorage("theme") private var theme = SystemDate.western.rawValue
    @AppStorage("visible") private var visible = SystemDate.allCases.map(\.rawValue).joined(separator: ",")
    @AppStorage("entries-v1") private var data = Data()
    @State private var saveError = false

    private var tint: Color { SystemDate(rawValue: theme)?.color ?? .blue }
    private var year: Int { Dates.calendar.component(.year, from: day) }
    private var entries: [Entry] {
        (try? JSONDecoder().decode([Entry].self, from: data)) ?? []
    }
    private var todaysEntries: [Entry] {
        entries.filter { Dates.key($0.date) == Dates.key(day) }.sorted { $0.date < $1.date }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    HStack {
                        arrow(-1)
                        Spacer()
                        Text(Dates.label(day, "LLLL yyyy").capitalized).font(.title2.bold())
                        Spacer()
                        arrow(1)
                    }
                    grid
                    Divider()
                    details
                }.padding()
            }
            .navigationTitle("Kalendarz")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Dziś") { day = Date() }
                }
                ToolbarItemGroup(placement: .topBarTrailing) {
                    Button("Przelicz datę", systemImage: "arrow.left.arrow.right") { converter = true }
                    Button("Ustawienia", systemImage: "gearshape") { settings = true }
                }
            }
            .sheet(item: $draft) { entry in
                Editor(item: entry, existing: entries.contains { $0.id == entry.id }) { value, remove in
                    do {
                        var list = data.isEmpty ? [Entry]() : try JSONDecoder().decode([Entry].self, from: data)
                        list.removeAll { $0.id == value.id }
                        if !remove { list.append(value) }
                        data = try JSONEncoder().encode(list)
                        if !remove { day = value.date }
                    } catch { saveError = true }
                    draft = nil
                }
            }
            .alert("Nie udało się zapisać zmian", isPresented: $saveError) { Button("OK") {} }
            .sheet(isPresented: $settings) { preferences }
            .sheet(isPresented: $converter) { conversion }
            .task(id: "\(year)-\(selected)-\(retry)") {
                await holidays.fetch(year: year, codes: selected.components(separatedBy: ",").filter { countries.contains($0) })
            }
        }.tint(tint)
    }

    private func arrow(_ direction: Int) -> some View {
        Button {
            let c = Dates.calendar
            if let first = c.dateInterval(of: .month, for: day)?.start,
               let next = c.date(byAdding: .month, value: direction, to: first) { day = next }
        } label: {
            Image(systemName: direction < 0 ? "chevron.left" : "chevron.right").frame(width: 44, height: 44)
        }.accessibilityLabel(direction < 0 ? "Poprzedni miesiąc" : "Następny miesiąc")
    }

    private var grid: some View {
        let marks = Set(entries.map { Dates.key($0.date) })
        let holidaysByDay = Set(holidays.items.map(\.date))
        return LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 2), count: 7), spacing: 4) {
            ForEach(["Pn","Wt","Śr","Cz","Pt","So","Nd"], id: \.self) { Text($0).font(.caption.bold()) }
            ForEach(Dates.grid(day), id: \.self) { date in
                let key = Dates.key(date)
                let active = key == Dates.key(day)
                let c = Dates.calendar
                Button { day = date } label: {
                    VStack(spacing: 4) {
                        Text(String(c.component(.day, from: date))).font(.body.weight(.medium))
                        HStack(spacing: 3) {
                            if marks.contains(key) { Circle().fill(tint).frame(width: 6, height: 6) }
                            if holidaysByDay.contains(key) { Circle().fill(Color.pink).frame(width: 6, height: 6) }
                        }.frame(height: 6)
                    }
                    .frame(maxWidth: .infinity, minHeight: 46)
                    .background(active ? tint.opacity(0.19) : Color.clear, in: RoundedRectangle(cornerRadius: 12))
                    .overlay { if c.isDateInToday(date) { RoundedRectangle(cornerRadius: 12).stroke(tint) } }
                    .opacity(c.isDate(date, equalTo: day, toGranularity: .month) ? 1 : 0.45)
                    .contentShape(Rectangle())
                }.buttonStyle(.plain).accessibilityLabel(Dates.label(date, "d MMMM yyyy"))
            }
        }
    }

    @ViewBuilder private var details: some View {
        HStack {
            Text(Dates.label(day, "EEEE, d MMMM")).font(.headline)
            Spacer()
            Button {
                let date = Dates.calendar.date(bySettingHour: 12, minute: 0, second: 0, of: day) ?? day
                draft = Entry(date: date, theme: theme)
            } label: { Image(systemName: "plus.circle.fill").font(.largeTitle) }
            .accessibilityLabel("Dodaj wydarzenie")
        }
        ForEach(holidays.items.indices, id: \.self) { index in
            let h = holidays.items[index]
            if h.date == Dates.key(day) {
                Label("\(h.countryCode) · \(h.localName)", systemImage: "flag.fill")
                    .foregroundStyle(.pink).frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        if todaysEntries.isEmpty { Text("Brak własnych wydarzeń").foregroundStyle(.secondary) }
        ForEach(todaysEntries) { entry in
            Button { draft = entry } label: {
                HStack {
                    Text(Dates.label(entry.date, "HH:mm")).bold()
                        .foregroundStyle(SystemDate(rawValue: entry.theme)?.color ?? tint)
                    VStack(alignment: .leading) {
                        Text(entry.title).bold()
                        if !entry.location.isEmpty { Text(entry.location).font(.caption) }
                        if !entry.notes.isEmpty { Text(entry.notes).foregroundStyle(.secondary) }
                    }
                    Spacer()
                    Image(systemName: "pencil")
                }.padding().background(.thinMaterial, in: RoundedRectangle(cornerRadius: 14))
            }.buttonStyle(.plain)
        }
        if holidays.loading { ProgressView("Pobieram święta…") }
        if !holidays.failed.isEmpty {
            Text("Brak danych o świętach dla \(holidays.failed.joined(separator: ", ")).").font(.caption)
            Button("Spróbuj ponownie") { retry += 1 }
        }
    }

    private func toggle(_ value: String, in list: Binding<String>) -> Binding<Bool> {
        Binding(get: { list.wrappedValue.components(separatedBy: ",").contains(value) }, set: { on in
            var parts = list.wrappedValue.components(separatedBy: ",").filter { !$0.isEmpty && $0 != value }
            if on { parts.append(value) }
            list.wrappedValue = parts.joined(separator: ",")
        })
    }

    private var preferences: some View {
        NavigationStack {
            Form {
                Picker("Motyw", selection: $theme) {
                    ForEach(SystemDate.allCases) { Text($0.rawValue).tag($0.rawValue) }
                }
                Section("Kalendarze w przeliczniku") {
                    ForEach(SystemDate.allCases) { s in Toggle(s.rawValue, isOn: toggle(s.rawValue, in: $visible)) }
                }
                Section("Święta krajowe · Nager.Date") {
                    ForEach(countries, id: \.self) { code in
                        Toggle(Locale(identifier: "pl_PL").localizedString(forRegionCode: code) ?? code,
                               isOn: toggle(code, in: $selected))
                    }
                }
            }.navigationTitle("Ustawienia").toolbar { Button("Gotowe") { settings = false } }
        }
    }

    private var conversion: some View {
        NavigationStack {
            Form {
                DatePicker("Data", selection: $day, displayedComponents: .date)
                if visible.isEmpty { Text("Wybierz kalendarze w ustawieniach.") }
                ForEach(SystemDate.allCases) { s in
                    if visible.components(separatedBy: ",").contains(s.rawValue) {
                        Section(s.rawValue) { Text(s.display(day)) }
                    }
                }
            }.navigationTitle("Przelicz datę").toolbar { Button("Gotowe") { converter = false } }
        }
    }
}
