import XCTest
@testable import QRwSekunde

final class QRGeneratorTests: XCTestCase {
    /// „Oczko” 7×7 w rogu: ciemna ramka, jasny pierścień, ciemny środek 3×3.
    private func hasFinder(_ m: QRMatrix, x0: Int, y0: Int) -> Bool {
        for y in 0..<7 {
            for x in 0..<7 {
                let ring = max(abs(x - 3), abs(y - 3))
                let expected = ring != 2
                if m[x0 + x, y0 + y] != expected { return false }
            }
        }
        return true
    }

    func testShortLinkGivesVersion1Or2WithFindersInRightCorners() throws {
        let m = try QRGenerator.matrix(for: "https://a.pl", correction: .medium)
        XCTAssertTrue([21, 25].contains(m.size), "rozmiar \(m.size)")
        XCTAssertEqual(m.modules.count, m.size * m.size)
        XCTAssertTrue(hasFinder(m, x0: 0, y0: 0), "lewy górny")
        XCTAssertTrue(hasFinder(m, x0: m.size - 7, y0: 0), "prawy górny")
        XCTAssertTrue(hasFinder(m, x0: 0, y0: m.size - 7), "lewy dolny")
        XCTAssertFalse(hasFinder(m, x0: m.size - 7, y0: m.size - 7), "prawy dolny nie ma oczka")
    }

    func testEmptyTextFails() {
        XCTAssertThrowsError(try QRGenerator.matrix(for: "", correction: .medium)) { error in
            XCTAssertEqual(error as? QRGenerator.Failure, .empty)
        }
    }

    func testLongestTextForEachCorrectionFitsAndOneMoreByteDoesNot() throws {
        for correction in QRCorrection.allCases {
            let fits = String(repeating: "a", count: correction.capacity)
            let m = try QRGenerator.matrix(for: fits, correction: correction)
            XCTAssertEqual(m.size, 177, "\(correction): największy kod to wersja 40")

            let tooLong = fits + "a"
            XCTAssertThrowsError(try QRGenerator.matrix(for: tooLong, correction: correction)) { error in
                XCTAssertEqual(error as? QRGenerator.Failure,
                               .tooLong(bytes: correction.capacity + 1, limit: correction.capacity))
            }
        }
    }

    func testPolishLettersCountAsUTF8Bytes() {
        let text = String(repeating: "ż", count: QRCorrection.high.capacity / 2 + 1)
        XCTAssertThrowsError(try QRGenerator.matrix(for: text, correction: .high)) { error in
            XCTAssertEqual(error as? QRGenerator.Failure,
                           .tooLong(bytes: text.utf8.count, limit: QRCorrection.high.capacity))
        }
    }

    func testImageHasQuietZoneAndSharpModules() throws {
        let m = try QRGenerator.matrix(for: "QR w sekundę", correction: .medium)
        let image = try XCTUnwrap(QRGenerator.image(for: m, pixelsPerModule: 10))
        XCTAssertEqual(image.width, (m.size + 8) * 10)
        XCTAssertEqual(image.height, image.width)

        let rep = NSBitmapImageRep(cgImage: image)
        func isDark(_ x: Int, _ y: Int) -> Bool {
            (rep.colorAt(x: x, y: y)?.usingColorSpace(.deviceGray)?.whiteComponent ?? 1) < 0.5
        }
        // Margines 4 modułów jest biały, pierwszy moduł kodu (róg oczka) — czarny w całości.
        XCTAssertFalse(isDark(39, 40))
        XCTAssertFalse(isDark(40, 39))
        XCTAssertTrue(isDark(40, 40))
        XCTAssertTrue(isDark(49, 49))
        XCTAssertNotNil(QRGenerator.pngData(image))
    }

    func testTargetSideUsesWholePixelsPerModule() throws {
        let m = try QRGenerator.matrix(for: "x", correction: .low)
        let image = try XCTUnwrap(QRGenerator.image(for: m))
        XCTAssertEqual(image.width % (m.size + 8), 0)
        XCTAssertLessThanOrEqual(image.width, 1024)
    }
}
