import XCTest
@testable import QRwSekunde

final class ClipboardTests: XCTestCase {
    private var pasteboard: NSPasteboard!

    override func setUp() {
        pasteboard = NSPasteboard(name: NSPasteboard.Name("QRwSekundeTests-\(UUID().uuidString)"))
    }

    override func tearDown() {
        pasteboard.releaseGlobally()
    }

    func testTrimsText() {
        Clipboard.copy("  https://a.pl/x \n", to: pasteboard)
        XCTAssertEqual(Clipboard.text(from: pasteboard), "https://a.pl/x")
    }

    func testWhitespaceOnlyIsNoText() {
        Clipboard.copy(" \n\t", to: pasteboard)
        XCTAssertNil(Clipboard.text(from: pasteboard))
    }

    func testURLWithoutStringIsUsedButFileIsNot() {
        pasteboard.clearContents()
        let file = NSPasteboardItem()
        file.setString("file:///tmp/plik.txt", forType: .fileURL)
        pasteboard.writeObjects([file])
        XCTAssertNil(Clipboard.text(from: pasteboard))

        pasteboard.clearContents()
        let item = NSPasteboardItem()
        item.setString("https://a.pl/", forType: .URL)
        pasteboard.writeObjects([item])
        XCTAssertEqual(Clipboard.text(from: pasteboard), "https://a.pl/")
    }

    func testEmptyPasteboard() {
        pasteboard.clearContents()
        XCTAssertNil(Clipboard.text(from: pasteboard))
    }

    func testCopyPNG() throws {
        let m = try QRGenerator.matrix(for: "a", correction: .low)
        let png = try XCTUnwrap(QRGenerator.image(for: m).flatMap(QRGenerator.pngData))
        Clipboard.copy(png: png, to: pasteboard)
        XCTAssertEqual(pasteboard.data(forType: .png), png)
        XCTAssertNotNil(pasteboard.data(forType: .tiff))
    }
}
