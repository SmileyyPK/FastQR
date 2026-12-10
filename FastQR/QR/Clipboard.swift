import AppKit

/// Odczyt i zapis schowka.
enum Clipboard {
    /// Tekst albo link ze schowka, bez spacji i nowych linii na początku i końcu.
    /// `nil`, gdy w schowku nie ma tekstu (np. jest obrazek albo plik).
    static func text(from pasteboard: NSPasteboard = .general) -> String? {
        if let string = pasteboard.string(forType: .string) {
            let trimmed = string.trimmingCharacters(in: .whitespacesAndNewlines)
            return trimmed.isEmpty ? nil : trimmed
        }
        // Link skopiowany jako adres (bez wersji tekstowej). Pliki z dysku pomijamy:
        // kod QR ze ścieżką do pliku na tym Macu nic nikomu nie da.
        let urls = pasteboard.readObjects(forClasses: [NSURL.self], options: nil) as? [URL] ?? []
        if let url = urls.first(where: { !$0.isFileURL }) {
            return url.absoluteString
        }
        return nil
    }

    static func copy(_ text: String, to pasteboard: NSPasteboard = .general) {
        pasteboard.clearContents()
        pasteboard.setString(text, forType: .string)
    }

    /// Kopiuje obrazek jako PNG (i TIFF dla starszych aplikacji).
    static func copy(png: Data, to pasteboard: NSPasteboard = .general) {
        pasteboard.clearContents()
        let item = NSPasteboardItem()
        item.setData(png, forType: .png)
        if let tiff = NSImage(data: png)?.tiffRepresentation {
            item.setData(tiff, forType: .tiff)
        }
        pasteboard.writeObjects([item])
    }
}
