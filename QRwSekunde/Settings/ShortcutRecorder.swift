import SwiftUI

/// Pole do nagrania skrótu: klik, naciśnięcie kombinacji, gotowe. Esc przerywa nagrywanie.
/// Samo nagrywanie jest w `AppModel` (jedno naraz, tylko w oknie Ustawień).
struct ShortcutRecorder: View {
    let action: HotKeyCenter.Action
    let model: AppModel

    private var shortcut: Shortcut? { model.settings.shortcut(for: action) }
    private var recording: Bool { model.recordingAction == action }

    var body: some View {
        VStack(alignment: .trailing, spacing: 6) {
            HStack(spacing: 6) {
                Button {
                    recording ? model.stopRecording() : model.startRecording(action)
                } label: {
                    Text(label)
                        .font(Theme.mono(12.5, .medium))
                        .foregroundStyle(recording ? Theme.red : (shortcut == nil ? Theme.dim : Theme.text))
                        .frame(minWidth: 130, minHeight: 30)
                        .padding(.horizontal, 10)
                        .background(RoundedRectangle(cornerRadius: 9, style: .continuous).fill(Theme.panel2))
                        .overlay(
                            RoundedRectangle(cornerRadius: 9, style: .continuous)
                                .stroke(recording ? Theme.red : Theme.line2, lineWidth: 1)
                        )
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .help(recording ? "Naciśnij nowy skrót albo Esc, żeby przerwać" : "Kliknij i naciśnij nowy skrót")
                .accessibilityLabel("Skrót: \(action.title)")
                .accessibilityValue(shortcut?.displayString ?? "brak")

                if shortcut != nil && !recording {
                    Button {
                        model.setShortcut(nil, for: action)
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 9, weight: .bold))
                    }
                    .buttonStyle(.ghost(compact: true))
                    .help("Wyłącz ten skrót")
                    .accessibilityLabel("Wyłącz skrót: \(action.title)")
                }
            }
            if let message = model.shortcutHints[action] ?? model.shortcutProblems[action] {
                Text(message)
                    .font(Theme.sans(11.5))
                    .foregroundStyle(Theme.errorText)
                    .multilineTextAlignment(.trailing)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: 260, alignment: .trailing)
            }
        }
    }

    private var label: String {
        if recording { return "Naciśnij skrót…" }
        return shortcut?.displayString ?? "brak"
    }
}
