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
                .help(recording ? L10n.t("shortcut.helpRecording") : L10n.t("shortcut.helpIdle"))
                .accessibilityLabel(L10n.t("shortcut.accessibility", ["action": action.title]))
                .accessibilityValue(shortcut?.displayString ?? L10n.t("shortcut.none"))

                if shortcut != nil && !recording {
                    Button {
                        model.setShortcut(nil, for: action)
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 9, weight: .bold))
                    }
                    .buttonStyle(.ghost(compact: true))
                    .help(L10n.t("shortcut.disable"))
                    .accessibilityLabel(L10n.t("shortcut.disableAccessibility", ["action": action.title]))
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
        if recording { return L10n.t("shortcut.press") }
        return shortcut?.displayString ?? L10n.t("shortcut.none")
    }
}
