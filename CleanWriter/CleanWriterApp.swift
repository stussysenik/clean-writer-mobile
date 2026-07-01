import SwiftUI
import SwiftData

@main
struct CleanWriterApp: App {
    var body: some Scene {
        WindowGroup {
            DocumentListView()
        }
        .modelContainer(for: Document.self)
    }
}
