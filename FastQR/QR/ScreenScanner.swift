import AppKit
import ScreenCaptureKit

/// Zrzut ekranu (tylko w pamięci, nigdzie nie zapisywany) i szukanie na nim kodów QR.
enum ScreenScanner {
    enum Failure: Error {
        /// Brak zgody na nagrywanie ekranu albo system jeszcze jej nie widzi (trzeba uruchomić ponownie).
        case noPermission
        case capture(Error)
    }

    /// Czy aplikacja ma zgodę na nagrywanie ekranu (bez pytania użytkownika).
    static var hasPermission: Bool { CGPreflightScreenCaptureAccess() }

    /// Przy pierwszym razie pokazuje systemowe pytanie o zgodę. Zwraca, czy zgoda już jest.
    @discardableResult
    static func requestPermission() -> Bool { CGRequestScreenCaptureAccess() }

    /// Robi zrzut każdego ekranu (najpierw tego z kursorem) i zwraca teksty znalezionych kodów.
    static func scan() async throws -> [String] {
        let images = try await captureScreens()
        return try await Task.detached(priority: .userInitiated) {
            var seen = Set<String>()
            var codes: [String] = []
            for image in images {
                for code in try QRDetector.detect(in: image) where seen.insert(code).inserted {
                    codes.append(code)
                }
            }
            return codes
        }.value
    }

    private static func captureScreens() async throws -> [CGImage] {
        let content: SCShareableContent
        do {
            content = try await SCShareableContent.excludingDesktopWindows(false, onScreenWindowsOnly: true)
        } catch {
            throw hasPermission ? Failure.capture(error) : Failure.noPermission
        }

        // Własne okna (np. panel z poprzednim wynikiem) pomijamy.
        let pid = ProcessInfo.processInfo.processIdentifier
        let ownApps = content.applications.filter { $0.processID == pid }
        let mouseDisplay = await displayUnderMouse()
        let displays = content.displays.filter { $0.displayID == mouseDisplay }
            + content.displays.filter { $0.displayID != mouseDisplay }

        var images: [CGImage] = []
        for display in displays {
            let filter = SCContentFilter(display: display, excludingApplications: ownApps, exceptingWindows: [])
            let config = SCStreamConfiguration()
            let scale = CGFloat(filter.pointPixelScale)
            config.width = Int((filter.contentRect.width * scale).rounded())
            config.height = Int((filter.contentRect.height * scale).rounded())
            config.showsCursor = false
            config.scalesToFit = false
            do {
                images.append(try await SCScreenshotManager.captureImage(contentFilter: filter, configuration: config))
            } catch {
                throw hasPermission ? Failure.capture(error) : Failure.noPermission
            }
        }
        return images
    }

    @MainActor
    private static func displayUnderMouse() -> CGDirectDisplayID? {
        let mouse = NSEvent.mouseLocation
        let screen = NSScreen.screens.first { NSMouseInRect(mouse, $0.frame, false) }
        return (screen?.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? NSNumber)?.uint32Value
    }
}
