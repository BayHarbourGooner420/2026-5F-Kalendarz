import SwiftUI

@main
struct KalendarzApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.locale, Locale(identifier: "pl_PL"))
                .environment(\.calendar, Dates.calendar)
        }
    }
}
