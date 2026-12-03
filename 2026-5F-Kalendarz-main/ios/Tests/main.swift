import Foundation

let c = Dates.calendar
for year in 2024...2032 {
    for month in 1...12 {
        let first = c.date(from: DateComponents(year: year, month: month, day: 1))!
        let grid = Dates.grid(first)
        precondition(grid.count == 42 && c.component(.weekday, from: grid[0]) == 2)
        precondition(Set(grid.map(Dates.key)).count == 42)
        let count = grid.filter { c.isDate($0, equalTo: first, toGranularity: .month) }.count
        precondition(count == c.range(of: .day, in: .month, for: first)!.count)
    }
}
let leap = c.date(from: DateComponents(year: 2028, month: 2, day: 29, hour: 12))!
precondition(Dates.key(leap) == "2028-02-29")
let entry = Entry(date: leap, title: "Zażółć", notes: "Test", location: "Wrocław")
let bytes = try JSONEncoder().encode([entry])
let saved = try JSONDecoder().decode([Entry].self, from: bytes)[0]
precondition(saved.id == entry.id && saved.date == leap && saved.title == entry.title && saved.location == entry.location)
print("OK – 108 miesięcy i zapis wydarzenia")
