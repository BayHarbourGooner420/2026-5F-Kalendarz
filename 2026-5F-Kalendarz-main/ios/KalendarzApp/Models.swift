import SwiftUI

enum Dates {
    static var calendar: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.firstWeekday = 2
        return c
    }

    static func key(_ date: Date) -> String {
        let c = calendar
        return String(format: "%04d-%02d-%02d", c.component(.year, from: date),
                      c.component(.month, from: date), c.component(.day, from: date))
    }

    static func grid(_ date: Date) -> [Date] {
        let c = calendar
        guard let start = c.dateInterval(of: .month, for: date)?.start else { return [] }
        let offset = (c.component(.weekday, from: start) + 5) % 7
        return (0..<42).compactMap { c.date(byAdding: .day, value: $0 - offset, to: start) }
    }

    static func label(_ date: Date, _ format: String, _ id: Calendar.Identifier = .gregorian) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "pl_PL")
        f.calendar = Calendar(identifier: id)
        f.dateFormat = format
        return f.string(from: date)
    }
}

enum SystemDate: String, CaseIterable, Identifiable {
    case western = "Gregoriański", hijri = "Islamski", hebrew = "Żydowski"
    case chinese = "Chiński", indian = "Indyjski (Saka)"
    var id: String { rawValue }
    var color: Color {
        switch self {
        case .western: return .blue
        case .hijri: return .green
        case .hebrew: return .indigo
        case .chinese: return .red
        case .indian: return .orange
        }
    }
    func display(_ date: Date) -> String {
        switch self {
        case .western: return Dates.label(date, "d MMMM y")
        case .hijri: return Dates.label(date, "d MMMM y G", .islamicUmmAlQura)
        case .hebrew: return Dates.label(date, "d MMMM y", .hebrew)
        case .chinese: return Dates.label(date, "d MMMM U (r)", .chinese)
        case .indian: return Dates.label(date, "d MMMM y G", .indian)
        }
    }
}

struct Entry: Codable, Identifiable {
    var id = UUID()
    var date: Date
    var title = ""
    var notes = ""
    var location = ""
    var theme = SystemDate.western.rawValue
}

struct Holiday: Codable {
    let date: String
    let localName: String
    let countryCode: String
}

let countries = ["PL", "DE", "US", "JP", "IN", "TR", "NG", "GB", "FR", "IT", "ES", "CA", "BR", "CN"]

@MainActor
final class Holidays: ObservableObject {
    @Published var items: [Holiday] = []
    @Published var failed = [String]()
    @Published var loading = false

    func fetch(year: Int, codes: [String]) async {
        loading = true
        failed = []
        items = []
        let cache = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
        for code in codes {
            if Task.isCancelled { return }
            let file = cache.appendingPathComponent("holidays-\(year)-\(code).json")
            if let data = try? Data(contentsOf: file),
               let rows = try? JSONDecoder().decode([Holiday].self, from: data) {
                items += rows
                continue
            }
            do {
                let url = URL(string: "https://date.nager.at/api/v3/PublicHolidays/\(year)/\(code)")!
                let (data, response) = try await URLSession.shared.data(for: URLRequest(url: url, timeoutInterval: 8))
                try Task.checkCancellation()
                guard (response as? HTTPURLResponse)?.statusCode == 200 else { throw URLError(.badServerResponse) }
                let rows = try JSONDecoder().decode([Holiday].self, from: data)
                items += rows
                try? data.write(to: file, options: .atomic)
            } catch {
                if Task.isCancelled { return }
                failed.append(code)
            }
        }
        loading = false
    }
}
