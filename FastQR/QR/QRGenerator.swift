import AppKit
import CoreImage
import CoreImage.CIFilterBuiltins

/// Poziom korekcji błędów kodu QR: im wyższy, tym więcej kodu może być zasłonięte lub zniszczone,
/// ale tym mniej tekstu się mieści.
enum QRCorrection: String, CaseIterable, Codable {
    case low = "L", medium = "M", quartile = "Q", high = "H"

    /// Etykieta do ustawień (procent kodu, który da się odtworzyć).
    var label: String {
        switch self {
        case .low: "L · 7%"
        case .medium: "M · 15%"
        case .quartile: "Q · 25%"
        case .high: "H · 30%"
        }
    }

    /// Ile najwięcej bajtów mieści największy kod QR (wersja 40, tryb bajtowy).
    var capacity: Int {
        switch self {
        case .low: 2953
        case .medium: 2331
        case .quartile: 1663
        case .high: 1273
        }
    }
}

/// Kod QR jako siatka modułów (kwadracików), bez marginesu.
struct QRMatrix: Equatable {
    /// Liczba modułów w boku (21 dla najmniejszego kodu, 177 dla największego).
    let size: Int
    /// `true` = moduł ciemny. Wiersz po wierszu, od góry.
    let modules: [Bool]

    subscript(x: Int, y: Int) -> Bool { modules[y * size + x] }
}

enum QRGenerator {
    enum Failure: Error, Equatable {
        case empty
        /// Tekst ma `bytes` bajtów w UTF-8, a przy wybranej korekcji mieści się `limit`.
        case tooLong(bytes: Int, limit: Int)
    }

    /// Margines wokół kodu w modułach. Standard wymaga 4, inaczej część czytników nie znajdzie kodu.
    static let quietZone = 4

    /// Zamienia tekst (UTF-8) na siatkę modułów.
    static func matrix(for text: String, correction: QRCorrection) throws -> QRMatrix {
        let data = Data(text.utf8)
        guard !data.isEmpty else { throw Failure.empty }
        guard data.count <= correction.capacity else {
            throw Failure.tooLong(bytes: data.count, limit: correction.capacity)
        }

        let filter = CIFilter.qrCodeGenerator()
        filter.message = data
        filter.correctionLevel = correction.rawValue
        guard let output = filter.outputImage,
              let bitmap = CIContext(options: [.useSoftwareRenderer: false])
                .createCGImage(output, from: output.extent) else {
            throw Failure.tooLong(bytes: data.count, limit: correction.capacity)
        }
        return try matrix(fromModuleImage: bitmap)
    }

    /// Odczytuje moduły z obrazka, w którym 1 piksel = 1 moduł. Filtr Core Image dokleja własny
    /// margines, więc kod wycinamy po ciemnych pikselach (rogi kodu to zawsze ciemne „oczka”).
    private static func matrix(fromModuleImage image: CGImage) throws -> QRMatrix {
        let width = image.width, height = image.height
        var gray = [UInt8](repeating: 255, count: width * height)
        let drawn = gray.withUnsafeMutableBytes { buffer -> Bool in
            guard let context = CGContext(data: buffer.baseAddress, width: width, height: height,
                                          bitsPerComponent: 8, bytesPerRow: width,
                                          space: CGColorSpaceCreateDeviceGray(),
                                          bitmapInfo: CGImageAlphaInfo.none.rawValue) else { return false }
            context.interpolationQuality = .none
            context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
            return true
        }
        guard drawn else { throw Failure.empty }

        // Bufor kontekstu ma pierwszy wiersz u góry obrazka.
        var minX = width, minY = height, maxX = -1, maxY = -1
        for y in 0..<height {
            for x in 0..<width where gray[y * width + x] < 128 {
                minX = min(minX, x); maxX = max(maxX, x)
                minY = min(minY, y); maxY = max(maxY, y)
            }
        }
        guard maxX >= minX, maxY >= minY, maxX - minX == maxY - minY else { throw Failure.empty }

        let size = maxX - minX + 1
        var modules = [Bool](repeating: false, count: size * size)
        for y in 0..<size {
            for x in 0..<size {
                modules[y * size + x] = gray[(minY + y) * width + (minX + x)] < 128
            }
        }
        return QRMatrix(size: size, modules: modules)
    }

    /// Rysuje kod: czarne moduły na białym tle, z marginesem `quietZone`, ostre krawędzie.
    /// `pixelsPerModule` to bok jednego modułu w pikselach.
    static func image(for matrix: QRMatrix, pixelsPerModule: Int) -> CGImage? {
        let scale = max(1, pixelsPerModule)
        let side = (matrix.size + 2 * quietZone) * scale
        guard let context = CGContext(data: nil, width: side, height: side, bitsPerComponent: 8,
                                      bytesPerRow: 0, space: CGColorSpaceCreateDeviceGray(),
                                      bitmapInfo: CGImageAlphaInfo.none.rawValue) else { return nil }
        context.setFillColor(gray: 1, alpha: 1)
        context.fill(CGRect(x: 0, y: 0, width: side, height: side))
        context.setFillColor(gray: 0, alpha: 1)
        for y in 0..<matrix.size {
            for x in 0..<matrix.size where matrix[x, y] {
                // Układ CGContext ma początek na dole, a siatka — u góry.
                let row = matrix.size - 1 - y
                context.fill(CGRect(x: (x + quietZone) * scale, y: (row + quietZone) * scale,
                                    width: scale, height: scale))
            }
        }
        return context.makeImage()
    }

    /// Obrazek ok. `targetSide` pikseli (całkowita liczba pikseli na moduł, żeby nic się nie rozmyło).
    static func image(for matrix: QRMatrix, targetSide: Int = 1024) -> CGImage? {
        let modules = matrix.size + 2 * quietZone
        return image(for: matrix, pixelsPerModule: max(4, targetSide / modules))
    }

    /// PNG gotowy do zapisu lub skopiowania.
    static func pngData(_ image: CGImage) -> Data? {
        NSBitmapImageRep(cgImage: image).representation(using: .png, properties: [:])
    }
}
