import AppKit
import SwiftUI
import UniformTypeIdentifiers

/// Wspólny stan aplikacji: ustawienia i panele. Tu zaczynają się obie akcje (z menu i ze skrótów).
@MainActor @Observable
final class AppModel {
    static let shared = AppModel()

    let settings = SettingsStore()
    let panels = PanelController()
    @ObservationIgnored private let hotkeys = HotKeyCenter()

    /// Skróty, których nie udało się ustawić (np. zajęte przez inną aplikację) — do pokazania w Ustawieniach.
    private(set) var shortcutProblems: [HotKeyCenter.Action: String] = [:]

    /// Trwa skanowanie — kolejne naciśnięcia skrótu są w tym czasie pomijane.
    private var isScanning = false

    @ObservationIgnored private var settingsWindow: NSWindow?

    /// Nowsze wydanie z GitHuba (wtedy menu ma pozycję „Pobierz nową wersję”).
    private(set) var updateRelease: AppRelease?
    private(set) var updateStatus = ""   // postęp aktualizacji jednym kliknięciem (pusty, gdy nic się nie dzieje)
    @ObservationIgnored private var announcedUpdate = ""

    /// - Parameter openSettings: SmileyyHub „Open full settings”: od razu Ustawienia (powitanie przy następnym starcie).
    func start(openSettings: Bool = false) {
        hotkeys.onAction = { [weak self] action in
            switch action {
            case .generate: self?.generateFromClipboard()
            case .scan: self?.scanScreen()
            }
        }
        applyShortcuts()
        if openSettings {
            showSettings()
        } else {
            showWelcomeOnFirstLaunch()
        }
        if UpdateChecker.autoCheckAllowed {
            // FastQR działa w pasku menu całymi dniami: sprawdzamy przy starcie i raz na dobę.
            Task { [weak self] in
                try? await Task.sleep(for: .seconds(5))
                while !Task.isCancelled {
                    await self?.checkForUpdates(manual: false)
                    try? await Task.sleep(for: .seconds(24 * 60 * 60))
                }
            }
        }
    }

    // MARK: - Aktualizacje

    func checkForUpdates(manual: Bool = true) async {
        do {
            if let release = try await UpdateChecker.check(repo: "FastQR", app: "FastQR") {
                updateRelease = release
                if manual || (release.version != announcedUpdate && !panels.isShowing) {
                    announcedUpdate = release.version
                    showMessage(header: L10n.t("update.header"),
                                title: L10n.t("update.newTitle", ["version": release.version]),
                                message: L10n.t("update.newText"),
                                actions: [.init(title: SelfUpdater.installTitle, primary: true) { [weak self] in
                                              self?.panels.close()
                                              self?.downloadUpdate()
                                          },
                                          .init(title: L10n.t("update.later")) { [weak self] in self?.panels.close() }])
                }
            } else if manual {
                showMessage(header: L10n.t("update.header"), title: L10n.t("update.latestTitle"),
                            message: L10n.t("update.latestText", ["version": UpdateChecker.currentVersion]),
                            actions: [.init(title: L10n.t("common.done"), primary: true) { [weak self] in self?.panels.close() }])
            }
        } catch {
            guard manual else { return }
            showMessage(header: L10n.t("update.header"), title: L10n.t("update.failedTitle"),
                        message: error.localizedDescription,
                        actions: [.init(title: L10n.t("common.done"), primary: true) { [weak self] in self?.panels.close() }])
        }
    }

    /// Pobiera nową wersję, podmienia aplikację i uruchamia ją ponownie (bez możliwości: przeglądarka).
    func downloadUpdate() {
        guard let release = updateRelease else { return }
        SelfUpdater.updateOrOpen(release, status: { [weak self] in self?.updateStatus = $0 }, failed: { [weak self] text in
            self?.updateStatus = ""
            self?.showMessage(header: L10n.t("update.header"), title: L10n.t("update.failedTitle"), message: text,
                              actions: [.init(title: L10n.t("common.done"), primary: true) { [weak self] in self?.panels.close() }])
        })
    }

    // MARK: - Okna

    /// Zmienia język interfejsu od razu: widoki SwiftUI odświeżają się same, tytuł okna — tutaj.
    func setLanguage(_ language: AppLanguage) {
        settings.language = language
        settingsWindow?.title = L10n.t("settings.windowTitle")
        applyShortcuts()   // opisy problemów ze skrótami w nowym języku
    }

    func showSettings() {
        panels.close()
        if settingsWindow == nil {
            let window = NSWindow(contentViewController: NSHostingController(rootView: SettingsView(model: self)))
            window.title = L10n.t("settings.windowTitle")
            window.styleMask = [.titled, .closable, .miniaturizable]
            window.isReleasedWhenClosed = false
            window.center()
            NotificationCenter.default.addObserver(forName: NSWindow.willCloseNotification, object: window,
                                                   queue: .main) { [weak self] _ in
                MainActor.assumeIsolated { self?.stopRecording() }
            }
            settingsWindow = window
        }
        NSApp.activate()
        settingsWindow?.makeKeyAndOrderFront(nil)
    }

    /// Za pierwszym razem: krótko, gdzie jest aplikacja i jakie ma skróty.
    private func showWelcomeOnFirstLaunch() {
        let key = "welcomeShown"
        guard !UserDefaults.standard.bool(forKey: key) else { return }
        UserDefaults.standard.set(true, forKey: key)

        let generate = settings.generateShortcut?.displayString ?? "—"
        let scan = settings.scanShortcut?.displayString ?? "—"
        showMessage(
            header: L10n.t("welcome.header"),
            title: L10n.t("welcome.title"),
            message: L10n.t("welcome.text", ["generate": generate, "scan": scan]),
            actions: [
                .init(title: L10n.t("common.done"), primary: true) { [weak self] in self?.panels.close() },
                .init(title: L10n.t("common.settings")) { [weak self] in self?.showSettings() },
            ])
    }

    // MARK: - Skróty

    /// Rejestruje skróty z ustawień i zapisuje, które się nie udały.
    func applyShortcuts() {
        var problems: [HotKeyCenter.Action: String] = [:]
        for action in HotKeyCenter.Action.allCases {
            let shortcut = settings.shortcut(for: action)
            if case .failure(let error) = hotkeys.register(shortcut, for: action) {
                let name = shortcut?.displayString ?? ""
                switch error {
                case .taken: problems[action] = L10n.t("shortcut.taken", ["shortcut": name])
                case .failed(let status): problems[action] = L10n.t("shortcut.failed", ["shortcut": name, "code": status])
                }
            }
        }
        shortcutProblems = problems
    }

    /// Zapisuje nowy skrót (`nil` — wyłącza go). Gdy ten sam skrót ma już druga akcja, nic nie zmienia
    /// i zostawia podpowiedź w `shortcutHints`.
    func setShortcut(_ shortcut: Shortcut?, for action: HotKeyCenter.Action) {
        shortcutHints[action] = nil
        if let shortcut,
           let other = HotKeyCenter.Action.allCases.first(where: { $0 != action && settings.shortcut(for: $0) == shortcut }) {
            shortcutHints[action] = L10n.t("shortcut.conflict", ["shortcut": shortcut.displayString, "action": other.title])
        } else {
            settings.setShortcut(shortcut, for: action)
        }
        if recordingAction == nil { applyShortcuts() }
    }

    // MARK: - Nagrywanie skrótu

    /// Akcja, dla której właśnie nagrywamy skrót (tylko jedna naraz).
    private(set) var recordingAction: HotKeyCenter.Action?
    /// Podpowiedzi pod polem skrótu (np. „za mało klawiszy specjalnych”).
    private(set) var shortcutHints: [HotKeyCenter.Action: String] = [:]
    @ObservationIgnored private var recordingMonitor: Any?

    /// Następne naciśnięcie klawisza w oknie Ustawień staje się skrótem. Na ten czas stare skróty
    /// nie działają (inaczej nie dałoby się nagrać ponownie tego samego).
    func startRecording(_ action: HotKeyCenter.Action) {
        stopRecording()
        shortcutHints[action] = nil
        recordingAction = action
        hotkeys.unregisterAll()
        recordingMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            self?.handleRecording(event) ?? event
        }
    }

    func stopRecording() {
        if let recordingMonitor { NSEvent.removeMonitor(recordingMonitor) }
        recordingMonitor = nil
        guard recordingAction != nil else { return }
        recordingAction = nil
        applyShortcuts()
    }

    private func handleRecording(_ event: NSEvent) -> NSEvent? {
        // Klawisze z innych okien (np. panelu z kodem) przerywają nagrywanie i działają normalnie.
        guard let action = recordingAction, let window = settingsWindow, event.window === window else {
            stopRecording()
            return event
        }
        let flags = event.modifierFlags.intersection(.deviceIndependentFlagsMask)
            .subtracting([.capsLock, .numericPad, .function])
        if event.keyCode == 53 && flags.isEmpty {   // Esc
            stopRecording()
            return nil
        }
        switch Shortcut.from(event: event) {
        case .success(let shortcut):
            setShortcut(shortcut, for: action)
            stopRecording()
        case .failure(.needsModifiers):
            shortcutHints[action] = L10n.t("shortcut.needsModifiers")
        case .failure(.onlyModifier):
            break
        }
        return nil
    }

    // MARK: - Kod QR ze schowka

    /// Tekst lub link ze schowka zamienia się w kod QR.
    func generateFromClipboard() {
        if let text = Clipboard.text() {
            showGenerator(text: text, note: nil)
        } else {
            showGenerator(text: "", note: L10n.t("generator.noClipboardText"))
        }
    }

    /// Pusty panel do wpisania tekstu.
    func generateFromTyping() {
        showGenerator(text: "", note: nil)
    }

    private func showGenerator(text: String, note: String?) {
        let state = GeneratorState(text: text, correction: settings.correction, note: note)
        panels.show(GeneratorView(state: state,
                                  save: { [weak self] png in self?.savePNG(png) },
                                  close: { [weak self] in self?.panels.close() }))
    }

    /// Okno „Zapisz” wymaga aktywnej aplikacji; panel w tym czasie zostaje na ekranie.
    private func savePNG(_ png: Data) {
        panels.hold { done in
            NSApp.activate()
            let savePanel = NSSavePanel()
            savePanel.title = L10n.t("save.title")
            savePanel.nameFieldStringValue = L10n.t("save.fileName")
            savePanel.allowedContentTypes = [.png]
            savePanel.canCreateDirectories = true
            savePanel.level = .modalPanel
            savePanel.begin { response in
                if response == .OK, let url = savePanel.url {
                    do {
                        try png.write(to: url, options: .atomic)
                    } catch {
                        let alert = NSAlert(error: error)
                        alert.runModal()
                    }
                }
                done()
            }
        }
    }

    // MARK: - Skanowanie ekranu

    /// Robi zrzut ekranu (tylko w pamięci) i pokazuje znalezione kody QR.
    func scanScreen() {
        guard !isScanning else { return }
        panels.close()

        guard ScreenScanner.hasPermission else {
            // Pierwszy raz: systemowe pytanie o zgodę. Później: od razu nasz panel z instrukcją.
            ScreenScanner.requestPermission()
            showPermissionHelp()
            return
        }

        isScanning = true
        Task {
            defer { isScanning = false }
            do {
                let codes = try await ScreenScanner.scan()
                let autoCopy = settings.copyScanResult && codes.count == 1
                if autoCopy { Clipboard.copy(codes[0]) }
                panels.show(ScanResultView(codes: codes, autoCopied: autoCopy,
                                           open: { [weak self] url in self?.open(url) },
                                           rescan: { [weak self] in self?.scanScreen() },
                                           close: { [weak self] in self?.panels.close() }))
            } catch ScreenScanner.Failure.noPermission {
                showPermissionHelp()
            } catch {
                showMessage(header: L10n.t("scan.header"),
                            title: L10n.t("scan.failedTitle"),
                            message: L10n.t("scan.failedText", ["error": error.localizedDescription]),
                            actions: [.init(title: L10n.t("common.relaunch"), primary: true) { [weak self] in self?.relaunch() }])
            }
        }
    }

    private func open(_ url: URL) {
        panels.close()
        NSWorkspace.shared.open(url)
    }

    private func showPermissionHelp() {
        showMessage(
            header: L10n.t("scan.header"),
            title: L10n.t("scan.permissionTitle"),
            message: L10n.t("scan.permissionText"),
            actions: [
                .init(title: L10n.t("common.openSettings"), primary: true) { [weak self] in self?.openScreenRecordingSettings() },
                .init(title: L10n.t("common.relaunch")) { [weak self] in self?.relaunch() },
            ])
    }

    private func showMessage(header: String, title: String, message: String, actions: [MessageView.Action]) {
        panels.show(MessageView(header: header, title: title, message: message, actions: actions,
                                close: { [weak self] in self?.panels.close() }))
    }

    func openScreenRecordingSettings() {
        panels.close()
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_ScreenCapture") {
            NSWorkspace.shared.open(url)
        }
    }

    /// Zamyka aplikację i otwiera ją od nowa (system widzi nową zgodę dopiero po ponownym uruchomieniu).
    func relaunch() {
        let path = Bundle.main.bundleURL.path
        let task = Process()
        task.executableURL = URL(fileURLWithPath: "/bin/sh")
        task.arguments = ["-c", "sleep 1; /usr/bin/open \"$0\"", path]
        do {
            try task.run()
            NSApp.terminate(nil)
        } catch {
            NSSound.beep()
        }
    }
}
