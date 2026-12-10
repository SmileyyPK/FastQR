import AppKit
import SwiftUI

/// Pole do nagrania skrótu: klik, naciśnięcie kombinacji, gotowe. Esc przerywa nagrywanie.
struct ShortcutRecorder: View {
    let action: HotKeyCenter.Action
    let model: AppModel

    @State private var recording = false
    @State private var monitor: Any?
    @State private var hint: String?

    private var shortcut: Shortcut? { model.settings.shortcut(for: action) }

    var body: some View {
        VStack(alignment: .trailing, spacing: 6) {
            HStack(spacing: 6) {
                Button {
                    recording ? stop() : start()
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
                        hint = model.setShortcut(nil, for: action)
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 9, weight: .bold))
                    }
                    .buttonStyle(.ghost(compact: true))
                    .help("Wyłącz ten skrót")
                    .accessibilityLabel("Wyłącz skrót: \(action.title)")
                }
            }
            if let message = hint ?? model.shortcutProblems[action] {
                Text(message)
                    .font(Theme.sans(11.5))
                    .foregroundStyle(Theme.errorText)
                    .multilineTextAlignment(.trailing)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: 260, alignment: .trailing)
            }
        }
        .onDisappear { stop() }
    }

    private var label: String {
        if recording { return "Naciśnij skrót…" }
        return shortcut?.displayString ?? "brak"
    }

    private func start() {
        hint = nil
        recording = true
        model.pauseShortcuts()
        monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
            let flags = event.modifierFlags.intersection(.deviceIndependentFlagsMask)
                .subtracting([.capsLock, .numericPad, .function])
            if event.keyCode == 53 && flags.isEmpty {   // Esc
                stop()
                return nil
            }
            switch Shortcut.from(event: event) {
            case .success(let shortcut):
                hint = model.setShortcut(shortcut, for: action)
                stop()
            case .failure(.needsModifiers):
                hint = "Użyj co najmniej dwóch klawiszy specjalnych, np. ⌃⌥ albo ⇧⌘. Klawisze F1–F20 mogą być same."
            case .failure(.onlyModifier):
                break
            }
            return nil
        }
    }

    private func stop() {
        if let monitor { NSEvent.removeMonitor(monitor) }
        monitor = nil
        if recording {
            recording = false
            model.applyShortcuts()
        }
    }
}
