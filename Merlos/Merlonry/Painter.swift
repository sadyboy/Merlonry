import UIKit

/// Turns the text recipes in Forts.swift into pictures and cuts them into stones.
enum Painter {
    static let canvas = CGSize(width: 360, height: 360)
    private static var images: [String: UIImage] = [:]

    static func lines(_ fort: Fort, _ section: String) -> [String] {
        var current = ""
        var result: [String] = []
        for line in fort.art.split(separator: "\n").map(String.init) {
            if ["back", "fort", "life"].contains(line) { current = line }
            else if current == section { result.append(line) }
        }
        return result
    }

    static func picture(_ fort: Fort, _ sections: [String]) -> UIImage {
        let key = fort.id + sections.joined()
        if let ready = images[key] { return ready }
        let image = UIGraphicsImageRenderer(size: canvas).image { context in
            for section in sections { draw(lines(fort, section), in: context.cgContext) }
        }
        images[key] = image
        return image
    }

    /// One stone: the fortress seen through a rectangle, with chiselled edges drawn only where there is masonry.
    static func stone(_ fort: Fort, _ rect: CGRect) -> UIImage {
        UIGraphicsImageRenderer(size: rect.size).image { context in
            let g = context.cgContext
            g.translateBy(x: -rect.minX, y: -rect.minY)
            draw(lines(fort, "fort"), in: g)
            g.setBlendMode(.sourceAtop)
            g.setStrokeColor(UIColor(white: 0, alpha: 0.38).cgColor)
            g.setLineWidth(2.4)
            g.stroke(rect)
            g.setFillColor(UIColor(white: 1, alpha: 0.35).cgColor)
            g.fill(CGRect(x: rect.minX + 1.2, y: rect.minY + 1.2, width: rect.width - 2.4, height: 1.6))
        }
    }

    /// Share of each rectangle that is covered by the fortress, 0 to 1.
    static func coverage(_ fort: Fort, _ rects: [CGRect]) -> [CGFloat] {
        let side = 360
        var pixels = [UInt8](repeating: 0, count: side * side * 4)
        pixels.withUnsafeMutableBytes { buffer in
            guard let g = CGContext(data: buffer.baseAddress, width: side, height: side, bitsPerComponent: 8,
                                    bytesPerRow: side * 4, space: CGColorSpaceCreateDeviceRGB(),
                                    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return }
            g.translateBy(x: 0, y: CGFloat(side))
            g.scaleBy(x: 1, y: -1)
            draw(lines(fort, "fort"), in: g)
        }
        return rects.map { rect in
            let xs = max(0, Int(rect.minX))..<min(side, Int(rect.maxX))
            let ys = max(0, Int(rect.minY))..<min(side, Int(rect.maxY))
            var filled = 0
            for y in ys { for x in xs where pixels[(y * side + x) * 4 + 3] > 127 { filled += 1 } }
            return CGFloat(filled) / CGFloat(max(1, xs.count * ys.count))
        }
    }

    // MARK: Drawing

    static func draw(_ lines: [String], in g: CGContext) {
        g.setLineCap(.round)
        g.setLineJoin(.round)
        for line in lines {
            let words = line.split(separator: " ").map(String.init)
            guard words.count > 2 else { continue }
            let rest = Array(words.dropFirst(2))
            switch words[0] {
            case "P":
                fill(path(rest), words[1], g)
            case "L":
                g.addPath(path(Array(rest.dropFirst())))
                g.setStrokeColor(UIColor(hex: words[1]).cgColor)
                g.setLineWidth(CGFloat(Double(rest[0]) ?? 1))
                g.strokePath()
            default:
                shape(words[0], words[1], rest.map { CGFloat(Double($0) ?? 0) }, g)
            }
        }
    }

    private static func fill(_ path: CGPath, _ hex: String, shade: CGFloat = 1, _ g: CGContext) {
        g.addPath(path)
        g.setFillColor(UIColor(hex: hex, shade: shade).cgColor)
        g.fillPath()
    }

    private static func box(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat) -> CGPath {
        CGPath(rect: CGRect(x: x, y: y, width: w, height: h), transform: nil)
    }

    private static func poly(_ points: [CGPoint]) -> CGPath {
        let path = CGMutablePath()
        path.addLines(between: points)
        path.closeSubpath()
        return path
    }

    private static func shape(_ kind: String, _ hex: String, _ n: [CGFloat], _ g: CGContext) {
        guard n.count >= 3 else { return }
        let x = n[0], y = n[1]
        if kind == "S" {
            fill(box(x - 1.5, y, 3, n[2]), hex, g)
            fill(box(x - 4, y + n[2] / 2 - 1.5, 8, 3), hex, g)
            return
        }
        guard n.count >= 4 else { return }
        let w = n[2], h = n[3]
        let extra = n.count > 4 ? n[4] : 0
        func at(_ px: CGFloat, _ py: CGFloat) -> CGPoint { CGPoint(x: px, y: py) }
        switch kind {
        case "R":
            fill(box(x, y, w, h), hex, g)
        case "E":
            fill(CGPath(ellipseIn: CGRect(x: x - w, y: y - h, width: w * 2, height: h * 2), transform: nil), hex, g)
        case "K", "W":
            fill(box(x, y, w, h), hex, g)
            fill(box(x + w * 0.72, y, w * 0.28, h), hex, shade: 0.84, g)
            if kind == "W" { shape("C", hex, [x, y - 10, w, 11, extra], g) }
        case "C":
            let count = max(1, Int(extra))
            let unit = w / CGFloat(2 * count - 1)
            for i in 0..<count { fill(box(x + CGFloat(2 * i) * unit, y, unit, h), hex, g) }
        case "V":
            fill(poly([at(x, y), at(x + w, y), at(x + w + extra, y + h), at(x - extra, y + h)]), hex, g)
            fill(poly([at(x + w * 0.72, y), at(x + w, y), at(x + w + extra, y + h), at(x + w * 0.72 + extra / 2, y + h)]),
                 hex, shade: 0.84, g)
        case "T":
            fill(poly([at(x + w / 2, y), at(x + w, y + h), at(x, y + h)]), hex, g)
            fill(poly([at(x + w / 2, y), at(x + w, y + h), at(x + w * 0.62, y + h)]), hex, shade: 0.84, g)
        case "J":
            let roof = CGMutablePath()
            roof.move(to: at(x, y + h))
            roof.addQuadCurve(to: at(x + w * 0.2, y), control: at(x + w * 0.13, y + h * 0.8))
            roof.addLine(to: at(x + w * 0.8, y))
            roof.addQuadCurve(to: at(x + w, y + h), control: at(x + w * 0.87, y + h * 0.8))
            roof.addQuadCurve(to: at(x, y + h), control: at(x + w / 2, y + h * 0.84))
            fill(roof, hex, g)
        case "A":
            let arch = CGMutablePath()
            arch.move(to: at(x, y + h))
            arch.addLine(to: at(x, y + w / 2))
            arch.addQuadCurve(to: at(x + w / 2, y), control: at(x, y))
            arch.addQuadCurve(to: at(x + w, y + w / 2), control: at(x + w, y))
            arch.addLine(to: at(x + w, y + h))
            arch.closeSubpath()
            fill(arch, hex, g)
        case "D": // fixed pseudo-random dashes, the same on every launch
            var v = Int(x * 31 + y * 17) % 997
            for _ in 0..<Int(extra) {
                v = (v * 137 + 59) % 997
                let dx = CGFloat(v) / 997 * (w - 9)
                v = (v * 137 + 59) % 997
                let row = (CGFloat(v) / 997 * (h / 8)).rounded(.down)
                fill(box(x + dx, y + row * 8, 9, 2.5), hex, g)
            }
        default:
            break
        }
    }

    private static func path(_ words: [String]) -> CGPath {
        let path = CGMutablePath()
        var command: Character = "M"
        var n: [CGFloat] = []
        func finish() {
            if command == "M", n.count == 2 { path.move(to: CGPoint(x: n[0], y: n[1])) }
            if command == "L", n.count == 2 { path.addLine(to: CGPoint(x: n[0], y: n[1])) }
            if command == "Q", n.count == 4 {
                path.addQuadCurve(to: CGPoint(x: n[2], y: n[3]), control: CGPoint(x: n[0], y: n[1]))
            }
            if command == "Z" { path.closeSubpath() }
            n.removeAll()
        }
        for word in words {
            var number = word
            if let first = word.first, first.isLetter {
                finish()
                command = first
                number = String(word.dropFirst())
            }
            if let value = Double(number) { n.append(CGFloat(value)) }
        }
        finish()
        return path
    }
}

extension UIColor {
    convenience init(hex: String, shade: CGFloat = 1) {
        let v = UInt32(hex, radix: 16) ?? 0
        self.init(red: CGFloat((v >> 16) & 255) / 255 * shade, green: CGFloat((v >> 8) & 255) / 255 * shade,
                  blue: CGFloat(v & 255) / 255 * shade, alpha: 1)
    }
}
