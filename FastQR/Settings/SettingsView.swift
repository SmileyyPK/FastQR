import ServiceManagement
import SwiftUI

/// Okno ustawień — ciemne, w stylu strony smileyy.
struct SettingsView: View {
    let model: AppModel
    @State private var launchAtLogin = SMAppService.mainApp.status == .enabled
    @State private var loginError: String?
    @State private var hasScreenPermission = ScreenScanner.hasPermission

    var body: some View {
        @Bindable var s = model.settings
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 30) {
                    VStack(alignment: .leading, spacing: 22) {
                        BrandBar()
                        PageTitle(title: "Ustawienia",
                                  subtitle: "Skróty, wygląd kodów i skanowanie ekranu.")
                    }

                    ThemedSection(number: "01", title: "Skróty") {
                        ThemedRow(title: HotKeyCenter.Action.generate.title) {
                            ShortcutRecorder(action: .generate, model: model)
                        }
                        RowDivider()
                        ThemedRow(title: HotKeyCenter.Action.scan.title) {
                            ShortcutRecorder(action: .scan, model: model)
                        }
                        RowDivider()
                        HStack {
                            CardNote(text: "Skróty działają w każdej aplikacji. Kliknij pole i naciśnij nową kombinację.")
                            Spacer(minLength: 12)
                            Button("Domyślne") {
                                model.stopRecording()
                                // Najpierw zwalniamy oba, żeby zamiana miejscami nie trafiła na „już ustawiony”.
                                model.setShortcut(nil, for: .generate)
                                model.setShortcut(nil, for: .scan)
                                model.setShortcut(.generateDefault, for: .generate)
                                model.setShortcut(.scanDefault, for: .scan)
                            }
                            .buttonStyle(.ghost(compact: true))
                        }
                    }

                    ThemedSection(number: "02", title: "Tworzenie kodu") {
                        ThemedRow(title: "Korekcja błędów") {
                            PillSegments(selection: $s.correction, options: QRCorrection.allCases) { $0.label }
                        }
                        RowDivider()
                        CardNote(text: "Wyższa korekcja pozwala odczytać kod nawet wtedy, gdy jest częściowo zasłonięty lub zabrudzony, ale mieści mniej tekstu. M wystarcza prawie zawsze.")
                    }

                    ThemedSection(number: "03", title: "Skanowanie ekranu") {
                        Toggle("Kopiuj odczytany tekst do schowka", isOn: $s.copyScanResult)
                        RowDivider()
                        ThemedRow(title: "Zgoda na nagrywanie ekranu") {
                            if hasScreenPermission {
                                MonoLabel(text: "Włączona ✓", color: Theme.muted)
                            } else {
                                Button("Otwórz Ustawienia") { model.openScreenRecordingSettings() }
                                    .buttonStyle(.ghost(compact: true))
                            }
                        }
                        RowDivider()
                        CardNote(text: "Zrzut ekranu powstaje tylko w pamięci, na chwilę szukania kodu. Nic nie jest zapisywane ani wysyłane. Gdy na ekranie jest kilka kodów, kopiujesz wybrany przyciskiem.")
                    }

                    ThemedSection(number: "04", title: "System") {
                        Toggle("Uruchamiaj przy logowaniu", isOn: Binding(
                            get: { launchAtLogin },
                            set: { setLaunchAtLogin($0) }
                        ))
                        if let loginError {
                            CardNote(text: loginError, color: Theme.errorText)
                        }
                    }
                }
                .toggleStyle(.accentSwitch)
                .padding(.horizontal, 28)
                .padding(.top, 6)
                .padding(.bottom, 32)
            }

            FooterBar {
                Circle().fill(Theme.red).frame(width: 6, height: 6)
                Text("Zmiany zapisują się od razu")
                Spacer()
                Text("⌘W zamknij")
            }
            .font(Theme.mono(11))
            .foregroundStyle(Theme.dim)
        }
        .frame(width: 560, height: 700)
        .themedWindow()
        .background {
            // ⌘W — aplikacja nie ma własnego menu, więc zamykanie okna obsługujemy sami.
            Button("Zamknij") { NSApp.keyWindow?.performClose(nil) }
                .keyboardShortcut("w")
                .opacity(0)
                .accessibilityHidden(true)
        }
        .onReceive(NotificationCenter.default.publisher(for: NSWindow.didBecomeKeyNotification)) { _ in
            hasScreenPermission = ScreenScanner.hasPermission
            launchAtLogin = SMAppService.mainApp.status == .enabled
        }
    }

    private func setLaunchAtLogin(_ enabled: Bool) {
        do {
            if enabled {
                try SMAppService.mainApp.register()
            } else {
                try SMAppService.mainApp.unregister()
            }
            loginError = nil
        } catch {
            loginError = "Nie udało się zmienić autostartu: \(error.localizedDescription)"
        }
        launchAtLogin = SMAppService.mainApp.status == .enabled
    }
}
