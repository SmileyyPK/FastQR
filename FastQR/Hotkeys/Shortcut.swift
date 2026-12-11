import AppKit
import Carbon.HIToolbox
import SwiftUI

/// Skrót klawiszowy: kod klawisza i modyfikatory w formacie Carbon (jak w `RegisterEventHotKey`).
struct Shortcut: Codable, Equatable, Hashable {
    var keyCode: UInt32
    var modifiers: UInt32
    /// Nazwa klawisza do wyświetlenia, np. „Q”, „F5”, „Spacja”.
    var key: String

    static let generateDefault = Shortcut(keyCode: UInt32(kVK_ANSI_Q),
                                          modifiers: UInt32(controlKey | optionKey), key: "Q")
    static let scanDefault = Shortcut(keyCode: UInt32(kVK_ANSI_S),
                                      modifiers: UInt32(controlKey | optionKey), key: "S")

    /// Np. „⌃⌥Q” — w kolejności jak w menu macOS.
    var displayString: String {
        var result = ""
        if modifiers & UInt32(controlKey) != 0 { result += "⌃" }
        if modifiers & UInt32(optionKey) != 0 { result += "⌥" }
        if modifiers & UInt32(shiftKey) != 0 { result += "⇧" }
        if modifiers & UInt32(cmdKey) != 0 { result += "⌘" }
        return result + displayKey
    }

    /// Nazwa klawisza w języku interfejsu. Spacja jest zapisana jako „Spacja” (tak jak w starszych
    /// ustawieniach), a pokazywana jako „Space” po angielsku.
    var displayKey: String {
        key == Self.spaceKey ? L10n.t("key.space") : key
    }

    /// Zapisywana nazwa spacji — nie tłumaczymy jej, bo jest częścią porównywanego skrótu.
    static let spaceKey = "Spacja"

    /// Ten sam skrót dla menu SwiftUI (tylko klawisze, które menu umie pokazać).
    var menuShortcut: KeyboardShortcut? {
        let equivalent: KeyEquivalent
        switch Int(keyCode) {
        case kVK_Space: equivalent = .space
        case kVK_Return: equivalent = .return
        case kVK_Tab: equivalent = .tab
        case kVK_LeftArrow: equivalent = .leftArrow
        case kVK_RightArrow: equivalent = .rightArrow
        case kVK_UpArrow: equivalent = .upArrow
        case kVK_DownArrow: equivalent = .downArrow
        default:
            guard key.count == 1, let character = key.lowercased().first else { return nil }
            equivalent = KeyEquivalent(character)
        }
        var flags: SwiftUI.EventModifiers = []
        if modifiers & UInt32(controlKey) != 0 { flags.insert(.control) }
        if modifiers & UInt32(optionKey) != 0 { flags.insert(.option) }
        if modifiers & UInt32(shiftKey) != 0 { flags.insert(.shift) }
        if modifiers & UInt32(cmdKey) != 0 { flags.insert(.command) }
        return KeyboardShortcut(equivalent, modifiers: flags)
    }

    // MARK: - Nagrywanie

    enum RecordingError: Error, Equatable {
        /// Sam klawisz albo tylko jeden modyfikator — taki skrót psułby pisanie (np. ⌥A to „ą”).
        case needsModifiers
        /// Klawisz modyfikatora bez zwykłego klawisza.
        case onlyModifier
    }

    /// Skrót z naciśnięcia klawisza w polu nagrywania.
    static func from(event: NSEvent) -> Result<Shortcut, RecordingError> {
        from(keyCode: event.keyCode, flags: event.modifierFlags,
             characters: event.charactersIgnoringModifiers)
    }

    static func from(keyCode: UInt16, flags: NSEvent.ModifierFlags, characters: String?) -> Result<Shortcut, RecordingError> {
        if modifierKeyCodes.contains(Int(keyCode)) { return .failure(.onlyModifier) }

        var modifiers: UInt32 = 0
        if flags.contains(.control) { modifiers |= UInt32(controlKey) }
        if flags.contains(.option) { modifiers |= UInt32(optionKey) }
        if flags.contains(.shift) { modifiers |= UInt32(shiftKey) }
        if flags.contains(.command) { modifiers |= UInt32(cmdKey) }

        let isFunctionKey = functionKeyNames[Int(keyCode)] != nil
        // Klawisze F mogą być same; inne potrzebują dwóch modyfikatorów, w tym ⌃, ⌥ lub ⌘
        // (⇧ + litera to po prostu wielka litera, a ⌥ + litera to polski znak).
        let strong = modifiers & UInt32(controlKey | optionKey | cmdKey)
        if !isFunctionKey && (strong == 0 || modifiers.nonzeroBitCount < 2) {
            return .failure(.needsModifiers)
        }

        let name = keyName(keyCode: Int(keyCode), characters: characters)
        return .success(Shortcut(keyCode: UInt32(keyCode), modifiers: modifiers, key: name))
    }

    private static let modifierKeyCodes: Set<Int> = [
        kVK_Command, kVK_RightCommand, kVK_Shift, kVK_RightShift, kVK_Option, kVK_RightOption,
        kVK_Control, kVK_RightControl, kVK_CapsLock, kVK_Function,
    ]

    private static let functionKeyNames: [Int: String] = [
        kVK_F1: "F1", kVK_F2: "F2", kVK_F3: "F3", kVK_F4: "F4", kVK_F5: "F5", kVK_F6: "F6",
        kVK_F7: "F7", kVK_F8: "F8", kVK_F9: "F9", kVK_F10: "F10", kVK_F11: "F11", kVK_F12: "F12",
        kVK_F13: "F13", kVK_F14: "F14", kVK_F15: "F15", kVK_F16: "F16", kVK_F17: "F17",
        kVK_F18: "F18", kVK_F19: "F19", kVK_F20: "F20",
    ]

    private static let specialKeyNames: [Int: String] = [
        kVK_Space: spaceKey, kVK_Return: "↩", kVK_Tab: "⇥", kVK_Delete: "⌫", kVK_ForwardDelete: "⌦",
        kVK_Escape: "⎋", kVK_LeftArrow: "←", kVK_RightArrow: "→", kVK_UpArrow: "↑", kVK_DownArrow: "↓",
        kVK_Home: "↖", kVK_End: "↘", kVK_PageUp: "⇞", kVK_PageDown: "⇟",
        // Cyfry po nazwie klawisza, a nie znaku (z ⇧ byłoby „!” zamiast „1”).
        kVK_ANSI_0: "0", kVK_ANSI_1: "1", kVK_ANSI_2: "2", kVK_ANSI_3: "3", kVK_ANSI_4: "4",
        kVK_ANSI_5: "5", kVK_ANSI_6: "6", kVK_ANSI_7: "7", kVK_ANSI_8: "8", kVK_ANSI_9: "9",
    ]

    private static func keyName(keyCode: Int, characters: String?) -> String {
        if let name = functionKeyNames[keyCode] ?? specialKeyNames[keyCode] { return name }
        if let characters, let first = characters.first, !first.isWhitespace, first.isLetter || first.isNumber || first.isPunctuation || first.isSymbol {
            return String(first).uppercased()
        }
        return "#\(keyCode)"
    }
}
