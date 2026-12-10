import XCTest
@testable import QRwSekunde

/// Kod zrobiony przez generator musi dać się odczytać skanerem — także po polsku i na dużym „ekranie”.
final class QRDetectorTests: XCTestCase {
    private func code(_ text: String, pixelsPerModule: Int, correction: QRCorrection = .medium) throws -> CGImage {
        let matrix = try QRGenerator.matrix(for: text, correction: correction)
        return try XCTUnwrap(QRGenerator.image(for: matrix, pixelsPerModule: pixelsPerModule))
    }

    /// Udawany zrzut ekranu: szare tło z kodami w podanych miejscach (współrzędne od lewego górnego rogu).
    private func screen(width: Int, height: Int, codes: [(CGImage, CGPoint)]) throws -> CGImage {
        let context = try XCTUnwrap(CGContext(data: nil, width: width, height: height, bitsPerComponent: 8,
                                              bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(),
                                              bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue))
        context.setFillColor(CGColor(red: 0.85, green: 0.86, blue: 0.88, alpha: 1))
        context.fill(CGRect(x: 0, y: 0, width: width, height: height))
        context.interpolationQuality = .none
        for (image, topLeft) in codes {
            let rect = CGRect(x: topLeft.x, y: CGFloat(height) - topLeft.y - CGFloat(image.height),
                              width: CGFloat(image.width), height: CGFloat(image.height))
            context.draw(image, in: rect)
        }
        return try XCTUnwrap(context.makeImage())
    }

    func testRoundTripLinkAndPolishText() throws {
        for text in ["https://github.com/SmileyyPK", "Zażółć gęślą jaźń 🙂", "WIFI:S:Dom;T:WPA;P:tajne;;"] {
            let image = try code(text, pixelsPerModule: 8)
            XCTAssertEqual(try QRDetector.detect(in: image), [text])
        }
    }

    func testRoundTripLongTextWithHighCorrection() throws {
        let text = String(repeating: "Kod QR w sekundę. ", count: 20)
        let image = try code(text, pixelsPerModule: 6, correction: .high)
        XCTAssertEqual(try QRDetector.detect(in: image), [text])
    }

    func testFindsSmallCodeOnLargeScreen() throws {
        let small = try code("https://a.pl/maly", pixelsPerModule: 4)
        let image = try screen(width: 5120, height: 2880, codes: [(small, CGPoint(x: 4300, y: 2400))])
        XCTAssertEqual(try QRDetector.detect(in: image), ["https://a.pl/maly"])
    }

    func testFindsSeveralCodesTopFirstWithoutDuplicates() throws {
        let top = try code("góra", pixelsPerModule: 8)
        let bottom = try code("dół", pixelsPerModule: 8)
        let image = try screen(width: 1600, height: 1000, codes: [
            (bottom, CGPoint(x: 900, y: 600)),
            (top, CGPoint(x: 100, y: 80)),
            (top, CGPoint(x: 600, y: 120)),
        ])
        XCTAssertEqual(try QRDetector.detect(in: image), ["góra", "dół"])
    }

    func testEmptyScreenHasNoCodes() throws {
        let image = try screen(width: 2000, height: 1200, codes: [])
        XCTAssertEqual(try QRDetector.detect(in: image), [])
    }
}
