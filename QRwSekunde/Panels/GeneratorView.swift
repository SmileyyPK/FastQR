import AppKit
import SwiftUI
import UniformTypeIdentifiers

/// Stan panelu z kodem: tekst (można go poprawić w panelu) i gotowy obrazek.
@MainActor @Observable
final class GeneratorState {
    var text: String { didSet { if text != oldValue { regenerate() } } }
    let correction: QRCorrection
    /// Podpowiedź nad polem, np. gdy w schowku nie było tekstu.
    let note: String?
    private(set) var image: CGImage?
    private(set) var failure: QRGenerator.Failure?

    init(text: String, correction: QRCorrection, note: String? = nil) {
        self.text = text
        self.correction = correction
        self.note = note
        regenerate()
    }

    var pngData: Data? { image.flatMap(QRGenerator.pngData) }

    private func regenerate() {
        do {
            let matrix = try QRGenerator.matrix(for: text, correction: correction)
            image = QRGenerator.image(for: matrix)
            failure = image == nil ? .empty : nil
        } catch let error as QRGenerator.Failure {
            image = nil
            failure = error
        } catch {
            image = nil
            failure = .empty
        }
    }
}

/// Panel „Kod QR ze schowka”: podgląd kodu, pole z tekstem i przyciski.
struct GeneratorView: View {
    @Bindable var state: GeneratorState
    let save: (Data) -> Void
    let close: () -> Void

    @State private var copied = false
    @FocusState private var fieldFocused: Bool

    var body: some View {
        PanelChrome {
            PanelHeader(title: "Kod QR", close: close)

            codeTile
                .frame(maxWidth: .infinity)

            VStack(alignment: .leading, spacing: 6) {
                if let note = state.note {
                    Text(note)
                        .font(Theme.sans(12))
                        .foregroundStyle(Theme.muted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                TextField("Tekst lub link", text: $state.text, prompt: Text("Wpisz tekst lub link…"), axis: .vertical)
                    .textFieldStyle(.plain)
                    .labelsHidden()
                    .lineLimit(1...4)
                    .font(Theme.sans(13.5))
                    .foregroundStyle(Theme.text)
                    .focused($fieldFocused)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 9)
                    .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Theme.panel2))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .stroke(fieldFocused ? Theme.red : Theme.line2, lineWidth: 1)
                    )
                status
            }

            HStack(spacing: 10) {
                Button(copied ? "Skopiowano ✓" : "Kopiuj obraz") { copyImage() }
                    .buttonStyle(.primary)
                    .disabled(state.image == nil)
                Button("Zapisz PNG…") {
                    if let png = state.pngData { save(png) }
                }
                .buttonStyle(.ghost)
                .disabled(state.image == nil)
                Spacer(minLength: 0)
            }
        }
        .onAppear {
            if state.text.isEmpty { fieldFocused = true }
        }
    }

    // MARK: - Części

    private var codeTile: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(state.image == nil ? Theme.panel : Color.white)
                .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Theme.line, lineWidth: 1))
            if let image = state.image {
                Image(decorative: image, scale: 1)
                    .resizable()
                    .interpolation(.none)
                    .aspectRatio(1, contentMode: .fit)
                    .padding(6)
                    .onDrag { dragProvider() }
                    .help("Przeciągnij kod do innej aplikacji albo do Findera")
                    .accessibilityLabel("Kod QR")
            } else {
                Image(systemName: "qrcode")
                    .font(.system(size: 64, weight: .light))
                    .foregroundStyle(Theme.dim)
            }
        }
        .frame(width: 236, height: 236)
    }

    private var status: some View {
        Group {
            switch state.failure {
            case .tooLong(let bytes, let limit):
                Text("Za długi tekst: \(bytes) z \(limit) bajtów. Skróć go albo wybierz niższą korekcję w Ustawieniach.")
                    .foregroundStyle(Theme.errorText)
            case .empty:
                Text("Wpisz tekst albo link, a kod pojawi się od razu.")
                    .foregroundStyle(Theme.dim)
            case nil:
                Text("\(Payload.classify(state.text).label) · \(characterCount) · korekcja \(state.correction.rawValue)")
                    .foregroundStyle(Theme.dim)
            }
        }
        .font(Theme.mono(11))
        .fixedSize(horizontal: false, vertical: true)
    }

    private var characterCount: String {
        let count = state.text.count
        let word: String
        if count == 1 {
            word = "znak"
        } else if (2...4).contains(count % 10) && !(12...14).contains(count % 100) {
            word = "znaki"
        } else {
            word = "znaków"
        }
        return "\(count) \(word)"
    }

    // MARK: - Akcje

    private func copyImage() {
        guard let png = state.pngData else { return }
        Clipboard.copy(png: png)
        copied = true
        Task {
            try? await Task.sleep(for: .seconds(1.5))
            copied = false
        }
    }

    /// Przeciąganie: kod jako plik PNG (Finder, Wiadomości, Mail…).
    private func dragProvider() -> NSItemProvider {
        guard let png = state.pngData else { return NSItemProvider() }
        let folder = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString, isDirectory: true)
        let file = folder.appendingPathComponent("kod-qr.png")
        do {
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            try png.write(to: file)
        } catch {
            return NSItemProvider()
        }
        return NSItemProvider(contentsOf: file) ?? NSItemProvider()
    }
}
