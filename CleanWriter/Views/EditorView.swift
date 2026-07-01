import SwiftUI
import SwiftData

/// Editor screen: the TextKit 2 highlighting editor over a themed background,
/// wired to SwiftData autosave with a live theme switcher.
struct EditorView: View {
    @Bindable var document: Document
    @Environment(\.modelContext) private var context
    @Environment(\.scenePhase) private var scenePhase

    @State private var theme: EditorTheme = .default

    var body: some View {
        ZStack {
            Color(uiColor: theme.background)
                .ignoresSafeArea()

            HighlightingTextView(text: $document.body, theme: theme)
        }
        .navigationTitle(document.displayTitle)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Picker("Theme", selection: $theme) {
                        ForEach(EditorTheme.all) { preset in
                            Text(preset.name).tag(preset)
                        }
                    }
                } label: {
                    Image(systemName: "paintpalette")
                }
            }
        }
        .onChange(of: document.body) { document.touch() }
        .onChange(of: scenePhase) { _, phase in
            if phase != .active { save() }
        }
    }

    private func save() {
        guard context.hasChanges else { return }
        try? context.save()
    }
}
