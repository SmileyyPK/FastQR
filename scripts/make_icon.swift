// Rysuje ikonę aplikacji (PNG do Assets.xcassets) i jej wersję SVG (np. na stronę).
// Użycie: swift scripts/make_icon.swift <folder AppIcon.appiconset> <plik.svg>
import AppKit
import CoreGraphics

/// Kod QR w uproszczeniu, 13×13 pikseli: trzy „oczka” w rogach i trochę modułów.
let glyph = [
    "#####.#.#####",
    "#...#...#...#",
    "#.#.#.#.#.#.#",
    "#...#.#.#...#",
    "#####...#####",
    ".....#.#.....",
    "#.##.##.#.##.",
    ".....#.##.#.#",
    "#####.##.#.##",
    "#...#..##.#.#",
    "#.#.#.#.#.###",
    "#...#..##...#",
    "#####.#.##.#.",
]

// Siatka 512×512 jak na stronie: kafelek 412×412 z marginesem 50, zaokrąglenie 92.
let tile = CGRect(x: 50, y: 50, width: 412, height: 412)
let radius: CGFloat = 92
let cell: CGFloat = 22
let origin = (512 - cell * 13) / 2

func color(_ hex: UInt32, _ alpha: CGFloat = 1) -> CGColor {
    CGColor(srgbRed: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255, alpha: alpha)
}

func draw(size: Int) -> Data {
    let space = CGColorSpace(name: CGColorSpace.sRGB)!
    let ctx = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: 0,
                        space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    let s = CGFloat(size) / 512
    ctx.scaleBy(x: s, y: s)
    // Układ jak w SVG: y w dół.
    ctx.translateBy(x: 0, y: 512)
    ctx.scaleBy(x: 1, y: -1)

    let path = CGPath(roundedRect: tile, cornerWidth: radius, cornerHeight: radius, transform: nil)
    ctx.saveGState()
    ctx.addPath(path)
    ctx.clip()
    let bg = CGGradient(colorsSpace: space, colors: [color(0x1C1C1F), color(0x060607)] as CFArray, locations: [0, 1])!
    ctx.drawLinearGradient(bg, start: CGPoint(x: 0, y: tile.minY), end: CGPoint(x: 0, y: tile.maxY), options: [])
    let glow = CGGradient(colorsSpace: space, colors: [color(0xFF2A3D, 0.30), color(0xFF2A3D, 0)] as CFArray, locations: [0, 1])!
    let center = CGPoint(x: tile.midX, y: tile.minY + tile.height * 0.3)
    ctx.drawRadialGradient(glow, startCenter: center, startRadius: 0, endCenter: center,
                           endRadius: tile.width * 0.75, options: [])
    ctx.restoreGState()

    ctx.addPath(CGPath(roundedRect: tile.insetBy(dx: 1.5, dy: 1.5), cornerWidth: radius - 1.5,
                       cornerHeight: radius - 1.5, transform: nil))
    ctx.setStrokeColor(color(0xFF2A3D, 0.5))
    ctx.setLineWidth(3)
    ctx.strokePath()

    ctx.setFillColor(color(0xFF2A3D))
    for (y, row) in glyph.enumerated() {
        for (x, ch) in row.enumerated() where ch == "#" {
            ctx.fill(CGRect(x: origin + CGFloat(x) * cell, y: origin + CGFloat(y) * cell, width: cell, height: cell))
        }
    }
    let rep = NSBitmapImageRep(cgImage: ctx.makeImage()!)
    return rep.representation(using: .png, properties: [:])!
}

func svg() -> String {
    var lines = [
        ##"<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 512 512">"##,
        "<defs>",
        ##"<linearGradient id="bg" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#1c1c1f"/><stop offset="1" stop-color="#060607"/></linearGradient>"##,
        ##"<radialGradient id="glow" cx="0.5" cy="0.3" r="0.75"><stop offset="0" stop-color="#ff2a3d" stop-opacity=".30"/><stop offset="1" stop-color="#ff2a3d" stop-opacity="0"/></radialGradient>"##,
        "</defs>",
        ##"<rect x="50" y="50" width="412" height="412" rx="92" fill="url(#bg)"/>"##,
        ##"<rect x="50" y="50" width="412" height="412" rx="92" fill="url(#glow)"/>"##,
        ##"<rect x="51.5" y="51.5" width="409" height="409" rx="90.5" fill="none" stroke="#ff2a3d" stroke-opacity=".5" stroke-width="3"/>"##,
    ]
    for (y, row) in glyph.enumerated() {
        for (x, ch) in row.enumerated() where ch == "#" {
            let px = Int(origin + CGFloat(x) * cell), py = Int(origin + CGFloat(y) * cell)
            lines.append(##"<rect x="\##(px)" y="\##(py)" width="\##(Int(cell))" height="\##(Int(cell))" fill="#ff2a3d"/>"##)
        }
    }
    lines.append("</svg>")
    return lines.joined(separator: "\n") + "\n"
}

let args = CommandLine.arguments
guard args.count == 3 else {
    print("Użycie: swift scripts/make_icon.swift <AppIcon.appiconset> <plik.svg>")
    exit(1)
}
let folder = URL(fileURLWithPath: args[1], isDirectory: true)
try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)

var images: [String] = []
for base in [16, 32, 128, 256, 512] {
    for scale in [1, 2] {
        let name = scale == 1 ? "icon_\(base)x\(base).png" : "icon_\(base)x\(base)@2x.png"
        try draw(size: base * scale).write(to: folder.appendingPathComponent(name))
        images.append(#"    { "filename" : "\#(name)", "idiom" : "mac", "scale" : "\#(scale)x", "size" : "\#(base)x\#(base)" }"#)
    }
}
let contents = "{\n  \"images\" : [\n" + images.joined(separator: ",\n") + "\n  ],\n  \"info\" : { \"author\" : \"xcode\", \"version\" : 1 }\n}\n"
try contents.write(to: folder.appendingPathComponent("Contents.json"), atomically: true, encoding: .utf8)
try svg().write(toFile: args[2], atomically: true, encoding: .utf8)
print("Gotowe: \(folder.path), \(args[2])")
