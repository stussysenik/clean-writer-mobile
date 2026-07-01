import SwiftUI
import SwiftData

struct DocumentListView: View {
    @Environment(\.modelContext) private var context
    @Query(
        filter: #Predicate<Document> { $0.deletedAt == nil },
        sort: \Document.updatedAt,
        order: .reverse
    )
    private var documents: [Document]

    @State private var path: [Document] = []

    var body: some View {
        NavigationStack(path: $path) {
            Group {
                if documents.isEmpty {
                    ContentUnavailableView {
                        Label("No Documents", systemImage: "doc.text")
                    } description: {
                        Text("Tap + to start writing.")
                    }
                } else {
                    List {
                        ForEach(documents) { document in
                            NavigationLink(value: document) {
                                DocumentRow(document: document)
                            }
                        }
                        .onDelete(perform: delete)
                    }
                }
            }
            .navigationTitle("Clean Writer")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button(action: create) {
                        Label("New Document", systemImage: "square.and.pencil")
                    }
                }
            }
            .navigationDestination(for: Document.self) { document in
                EditorView(document: document)
            }
        }
    }

    private func create() {
        let document = Document()
        context.insert(document)
        path.append(document)
    }

    private func delete(at offsets: IndexSet) {
        for index in offsets {
            documents[index].deletedAt = .now
            documents[index].touch()
        }
    }
}

private struct DocumentRow: View {
    let document: Document

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(document.displayTitle)
                .font(.headline)
                .lineLimit(1)
            HStack(spacing: 6) {
                Image(systemName: document.mode.symbol)
                Text(document.updatedAt, format: .relative(presentation: .named))
            }
            .font(.caption)
            .foregroundStyle(.secondary)
        }
        .padding(.vertical, 2)
    }
}
