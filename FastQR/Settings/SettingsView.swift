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
                        PageTitle(title: L10n.t("settings.title"),
                                  subtitle: L10n.t("settings.subtitle"))
                    }

                    ThemedSection(number: "01", title: L10n.t("settings.shortcuts")) {
                        ThemedRow(title: HotKeyCenter.Action.generate.title) {
                            ShortcutRecorder(action: .generate, model: model)
                        }
                        RowDivider()
                        ThemedRow(title: HotKeyCenter.Action.scan.title) {
                            ShortcutRecorder(action: .scan, model: model)
                        }
                        RowDivider()
                        HStack {
                            CardNote(text: L10n.t("settings.shortcutsNote"))
                            Spacer(minLength: 12)
                            Button(L10n.t("settings.defaults")) {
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

                    ThemedSection(number: "02", title: L10n.t("settings.creating")) {
                        ThemedRow(title: L10n.t("settings.correction")) {
                            PillSegments(selection: $s.correction, options: QRCorrection.allCases) { $0.label }
                        }
                        RowDivider()
                        CardNote(text: L10n.t("settings.correctionNote"))
                    }

                    ThemedSection(number: "03", title: L10n.t("settings.scanning")) {
                        Toggle(L10n.t("settings.copyResult"), isOn: $s.copyScanResult)
                        RowDivider()
                        ThemedRow(title: L10n.t("settings.permission")) {
                            if hasScreenPermission {
                                MonoLabel(text: L10n.t("settings.permissionOn"), color: Theme.muted)
                            } else {
                                Button(L10n.t("common.openSettings")) { model.openScreenRecordingSettings() }
                                    .buttonStyle(.ghost(compact: true))
                            }
                        }
                        RowDivider()
                        CardNote(text: L10n.t("settings.scanningNote"))
                    }

                    ThemedSection(number: "04", title: L10n.t("settings.system")) {
                        ThemedRow(title: L10n.t("settings.language")) {
                            PillSegments(selection: Binding(get: { s.language },
                                                            set: { model.setLanguage($0) }),
                                         options: AppLanguage.allCases) { $0.label }
                        }
                        RowDivider()
                        Toggle(L10n.t("settings.launchAtLogin"), isOn: Binding(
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
                Text(L10n.t("settings.savedInstantly"))
                Spacer()
                Text(L10n.t("settings.closeHint"))
            }
            .font(Theme.mono(11))
            .foregroundStyle(Theme.dim)
        }
        .frame(width: 560, height: 700)
        .themedWindow()
        .background {
            // ⌘W — aplikacja nie ma własnego menu, więc zamykanie okna obsługujemy sami.
            Button(L10n.t("common.close")) { NSApp.keyWindow?.performClose(nil) }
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
            loginError = L10n.t("settings.loginFailed", ["error": error.localizedDescription])
        }
        launchAtLogin = SMAppService.mainApp.status == .enabled
    }
}
