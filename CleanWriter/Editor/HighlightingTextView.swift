import SwiftUI
import UIKit

/// SwiftUI wrapper over `GlowCaretTextView` (TextKit 2). Provides a two-way binding to
/// the document body, runs POS analysis off the main thread on a debounced edit signal,
/// and applies attributed coloring without moving the caret or blocking input.
struct HighlightingTextView: UIViewRepresentable {
    @Binding var text: String
    var theme: EditorTheme

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    func makeUIView(context: Context) -> GlowCaretTextView {
        let view = GlowCaretTextView(usingTextLayoutManager: true) // force TextKit 2
        view.delegate = context.coordinator
        view.backgroundColor = .clear
        view.textColor = theme.text
        view.caretColor = theme.cursor
        view.font = UIFont.preferredFont(forTextStyle: .body)
        view.autocorrectionType = .yes
        view.keyboardDismissMode = .interactive
        view.textContainerInset = UIEdgeInsets(top: 16, left: 12, bottom: 16, right: 12)
        view.text = text
        view.typingAttributes = context.coordinator.baseAttributes(for: theme)
        context.coordinator.highlightNow(view)
        return view
    }

    func updateUIView(_ uiView: GlowCaretTextView, context: Context) {
        context.coordinator.parent = self

        // External text change (e.g. theme reload / sync) — set without disturbing caret.
        if uiView.text != text {
            let selection = uiView.selectedRange
            uiView.text = text
            uiView.selectedRange = selection
        }

        // Live recolor when the theme changes.
        if uiView.caretColor != theme.cursor {
            uiView.caretColor = theme.cursor
            uiView.typingAttributes = context.coordinator.baseAttributes(for: theme)
            context.coordinator.highlightNow(uiView)
        }
    }

    @MainActor
    final class Coordinator: NSObject, UITextViewDelegate {
        var parent: HighlightingTextView
        private var highlightTask: Task<Void, Never>?

        init(_ parent: HighlightingTextView) {
            self.parent = parent
        }

        func baseAttributes(for theme: EditorTheme) -> [NSAttributedString.Key: Any] {
            [
                .foregroundColor: theme.text,
                .font: UIFont.preferredFont(forTextStyle: .body),
            ]
        }

        func textViewDidChange(_ textView: UITextView) {
            // Local, instant: update the binding (SwiftData write) on every keystroke.
            parent.text = textView.text
            scheduleHighlight(textView)
        }

        func textViewDidChangeSelection(_ textView: UITextView) {
            (textView as? GlowCaretTextView)?.refreshGlowCaret()
        }

        /// Immediate highlight (no debounce) — used on load and theme change.
        func highlightNow(_ textView: UITextView) {
            let snapshot = textView.text ?? ""
            let theme = parent.theme
            let tokens = POSAnalyzer.analyze(snapshot)
            apply(tokens: tokens, expecting: snapshot, theme: theme, to: textView)
        }

        /// Debounced highlight: analysis runs off-main; application happens on main.
        private func scheduleHighlight(_ textView: UITextView) {
            highlightTask?.cancel()
            let snapshot = textView.text ?? ""
            let theme = parent.theme
            highlightTask = Task { [weak self] in
                try? await Task.sleep(for: .milliseconds(280))
                if Task.isCancelled { return }
                let tokens = await Task.detached(priority: .utility) {
                    POSAnalyzer.analyze(snapshot)
                }.value
                if Task.isCancelled { return }
                self?.apply(tokens: tokens, expecting: snapshot, theme: theme, to: textView)
            }
        }

        /// Applies foreground colors. Guards against stale results and never moves the caret.
        private func apply(
            tokens: [POSToken],
            expecting snapshot: String,
            theme: EditorTheme,
            to textView: UITextView
        ) {
            // Drop results if the text changed while analysis was in flight.
            guard textView.text == snapshot else { return }
            let storage = textView.textStorage
            let length = storage.length
            guard length > 0 else { return }

            let selection = textView.selectedRange
            storage.beginEditing()
            storage.addAttribute(.foregroundColor, value: theme.text, range: NSRange(location: 0, length: length))
            for token in tokens where NSMaxRange(token.range) <= length {
                storage.addAttribute(.foregroundColor, value: theme.color(for: token.kind), range: token.range)
            }
            storage.endEditing()
            textView.selectedRange = selection
        }
    }
}
