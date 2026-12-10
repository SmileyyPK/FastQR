import CoreGraphics
import Vision

/// Szuka kodów QR na obrazku (Vision, bez internetu).
enum QRDetector {
    /// Teksty znalezionych kodów, bez powtórzeń, od góry ekranu.
    static func detect(in image: CGImage) throws -> [String] {
        var found = try detectOnce(in: image)
        if found.isEmpty {
            // Na dużym ekranie Vision zmniejsza obrazek i mały kod może zniknąć.
            // Wtedy szukamy jeszcze w czterech zachodzących na siebie ćwiartkach.
            for tile in tiles(of: image) {
                found += try detectOnce(in: tile)
            }
        }
        var seen = Set<String>()
        return found.filter { seen.insert($0).inserted }
    }

    private static func detectOnce(in image: CGImage) throws -> [String] {
        let request = VNDetectBarcodesRequest()
        request.symbologies = [.qr, .microQR]
        try VNImageRequestHandler(cgImage: image, options: [:]).perform([request])
        let results = (request.results ?? [])
            // Vision liczy od dołu, więc wyższe kody mają większe Y.
            .sorted { $0.boundingBox.midY > $1.boundingBox.midY }
        return results.compactMap { observation in
            guard let text = observation.payloadStringValue, !text.isEmpty else { return nil }
            return text
        }
    }

    private static func tiles(of image: CGImage) -> [CGImage] {
        let width = image.width, height = image.height
        guard width >= 800, height >= 800 else { return [] }
        // Każda „ćwiartka” ma 5/8 boku, więc sąsiednie zachodzą na siebie o 1/4 ekranu
        // i kod leżący na granicy mieści się cały w jednej z nich.
        let tileW = width * 5 / 8, tileH = height * 5 / 8
        let origins = [(0, 0), (width - tileW, 0), (0, height - tileH), (width - tileW, height - tileH)]
        return origins.compactMap { x, y in
            image.cropping(to: CGRect(x: x, y: y, width: tileW, height: tileH))
        }
    }
}
