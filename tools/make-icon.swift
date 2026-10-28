// Generuje ikonę aplikacji Tempo (styl jak logo Kaizen: ciepła czerń, złoty punkt w pierścieniu, biały łuk).
// Użycie: swift tools/make-icon.swift Tempo/Tempo/Tempo/Assets.xcassets/AppIcon.appiconset

import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

let space = CGColorSpace(name: CGColorSpace.sRGB)!

func color(_ hex: UInt32, _ alpha: CGFloat = 1) -> CGColor {
    CGColor(
        colorSpace: space,
        components: [
            CGFloat((hex >> 16) & 0xFF) / 255, CGFloat((hex >> 8) & 0xFF) / 255, CGFloat(hex & 0xFF) / 255, alpha,
        ]
    )!
}

func gradient(_ top: UInt32, _ bottom: UInt32) -> CGGradient {
    CGGradient(colorsSpace: space, colors: [color(top), color(bottom)] as CFArray, locations: [0, 1])!
}

func render(size: Int) -> CGImage {
    let ctx = CGContext(
        data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: 0,
        space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    )!
    ctx.interpolationQuality = .high
    let k = CGFloat(size) / 1024
    ctx.scaleBy(x: k, y: k)

    // Kwadrat ikony 824 pt na płótnie 1024 pt, jak w szablonie macOS.
    let rect = CGRect(x: 100, y: 100, width: 824, height: 824)
    let squircle = CGPath(roundedRect: rect, cornerWidth: 186, cornerHeight: 186, transform: nil)

    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: -14), blur: 30, color: color(0x000000, 0.4))
    ctx.addPath(squircle)
    ctx.setFillColor(color(0x15140F))
    ctx.fillPath()
    ctx.restoreGState()

    ctx.saveGState()
    ctx.addPath(squircle)
    ctx.clip()
    ctx.drawLinearGradient(gradient(0x2A2720, 0x12110D), start: CGPoint(x: 0, y: rect.maxY), end: CGPoint(x: 0, y: rect.minY), options: [])
    ctx.restoreGState()

    ctx.saveGState()
    ctx.addPath(squircle)
    ctx.clip()
    ctx.addPath(squircle)
    ctx.setStrokeColor(color(0xFFFFFF, 0.08))
    ctx.setLineWidth(6)
    ctx.strokePath()
    ctx.restoreGState()

    // Grupa (pierścień plus łuk) jest wyśrodkowana, dlatego pierścień leży lekko na lewo od środka.
    let center = CGPoint(x: 466, y: 512)
    let gold = gradient(0xF2CE6B, 0xB88829)
    let white = gradient(0xFBF8EE, 0xE6E0CF)

    func strokeWithGradient(_ path: CGPath, width: CGFloat, cap: CGLineCap, _ g: CGGradient, from: CGFloat, to: CGFloat) {
        ctx.saveGState()
        ctx.addPath(path)
        ctx.setLineWidth(width)
        ctx.setLineCap(cap)
        ctx.replacePathWithStrokedPath()
        ctx.clip()
        ctx.drawLinearGradient(g, start: CGPoint(x: 0, y: from), end: CGPoint(x: 0, y: to), options: [])
        ctx.restoreGState()
    }

    // Złoty pierścień.
    let ring = CGPath(ellipseIn: CGRect(x: center.x - 188, y: center.y - 188, width: 376, height: 376), transform: nil)
    strokeWithGradient(ring, width: 56, cap: .butt, gold, from: center.y + 216, to: center.y - 216)

    // Złoty punkt w środku.
    ctx.saveGState()
    ctx.addEllipse(in: CGRect(x: center.x - 76, y: center.y - 76, width: 152, height: 152))
    ctx.clip()
    ctx.drawLinearGradient(gold, start: CGPoint(x: 0, y: center.y + 76), end: CGPoint(x: 0, y: center.y - 76), options: [])
    ctx.restoreGState()

    // Biały łuk po prawej: postęp odliczania.
    let arc = CGMutablePath()
    arc.addArc(center: center, radius: 274, startAngle: -.pi * 0.30, endAngle: .pi * 0.30, clockwise: false)
    strokeWithGradient(arc, width: 60, cap: .round, white, from: center.y + 274, to: center.y - 274)

    return ctx.makeImage()!
}

func writePNG(_ image: CGImage, to url: URL) {
    let destination = CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil)!
    CGImageDestinationAddImage(destination, image, nil)
    CGImageDestinationFinalize(destination)
}

let outDir = URL(fileURLWithPath: CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : ".")
try FileManager.default.createDirectory(at: outDir, withIntermediateDirectories: true)

struct Slot { let points: Int; let scale: Int }
let slots = [16, 32, 128, 256, 512].flatMap { [Slot(points: $0, scale: 1), Slot(points: $0, scale: 2)] }

var images: [[String: String]] = []
for slot in slots {
    let pixels = slot.points * slot.scale
    let name = "icon_\(slot.points)x\(slot.points)\(slot.scale == 2 ? "@2x" : "").png"
    writePNG(render(size: pixels), to: outDir.appendingPathComponent(name))
    images.append([
        "filename": name, "idiom": "mac", "scale": "\(slot.scale)x", "size": "\(slot.points)x\(slot.points)",
    ])
}

let contents: [String: Any] = ["images": images, "info": ["author": "xcode", "version": 1]]
let json = try JSONSerialization.data(withJSONObject: contents, options: [.prettyPrinted, .sortedKeys])
try json.write(to: outDir.appendingPathComponent("Contents.json"))
print("ok: \(slots.count) rozmiarów w \(outDir.path)")
