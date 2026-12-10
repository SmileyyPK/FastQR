import Carbon.HIToolbox
import Foundation

/// Globalne skróty klawiszowe przez `RegisterEventHotKey` (Carbon). Działają w każdej aplikacji
/// i nie wymagają uprawnień Dostępności ani Monitorowania wejścia.
@MainActor
final class HotKeyCenter {
    enum Action: UInt32, CaseIterable {
        case generate = 1
        case scan = 2

        var title: String {
            switch self {
            case .generate: "Kod QR ze schowka"
            case .scan: "Skanuj kod QR z ekranu"
            }
        }
    }

    enum RegistrationError: Error, Equatable {
        /// Ten skrót ma już inna aplikacja albo system.
        case taken
        case failed(OSStatus)
    }

    /// Wywoływane po naciśnięciu skrótu.
    var onAction: ((Action) -> Void)?

    private var refs: [Action: EventHotKeyRef] = [:]
    private var handler: EventHandlerRef?
    /// „QRsk” — podpis naszych skrótów.
    private static let signature: OSType = 0x5152_736B

    init() {
        var spec = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
        let status = InstallEventHandler(GetApplicationEventTarget(), hotKeyHandler, 1, &spec,
                                         Unmanaged.passUnretained(self).toOpaque(), &handler)
        if status != noErr { NSLog("QRwSekunde: InstallEventHandler error \(status)") }
    }

    /// Ustawia skrót dla akcji (`nil` — bez skrótu). Poprzedni skrót tej akcji jest zwalniany.
    func register(_ shortcut: Shortcut?, for action: Action) -> Result<Void, RegistrationError> {
        unregister(action)
        guard let shortcut else { return .success(()) }

        var ref: EventHotKeyRef?
        let id = EventHotKeyID(signature: Self.signature, id: action.rawValue)
        let status = RegisterEventHotKey(shortcut.keyCode, shortcut.modifiers, id,
                                         GetApplicationEventTarget(), 0, &ref)
        guard status == noErr, let ref else {
            return .failure(status == OSStatus(eventHotKeyExistsErr) ? .taken : .failed(status))
        }
        refs[action] = ref
        return .success(())
    }

    func unregister(_ action: Action) {
        if let ref = refs.removeValue(forKey: action) {
            UnregisterEventHotKey(ref)
        }
    }

    func unregisterAll() {
        Action.allCases.forEach(unregister)
    }

    fileprivate func handle(_ id: EventHotKeyID) {
        guard id.signature == Self.signature, let action = Action(rawValue: id.id) else { return }
        // Poza obsługą zdarzenia Carbon — panel może od razu przejąć klawiaturę.
        DispatchQueue.main.async { [weak self] in
            self?.onAction?(action)
        }
    }
}

/// Funkcja C dla Carbon: odczytuje, który skrót naciśnięto, i przekazuje go do `HotKeyCenter`.
private func hotKeyHandler(_ next: EventHandlerCallRef?, _ event: EventRef?, _ userData: UnsafeMutableRawPointer?) -> OSStatus {
    guard let event, let userData else { return OSStatus(eventNotHandledErr) }
    var id = EventHotKeyID()
    let status = GetEventParameter(event, EventParamName(kEventParamDirectObject), EventParamType(typeEventHotKeyID),
                                   nil, MemoryLayout<EventHotKeyID>.size, nil, &id)
    guard status == noErr else { return status }
    let center = Unmanaged<HotKeyCenter>.fromOpaque(userData).takeUnretainedValue()
    MainActor.assumeIsolated { center.handle(id) }
    return noErr
}
