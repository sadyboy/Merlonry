import SpriteKit

/// The six small experiments of the mason's school.
final class DemoScene: SKScene {
    static let area = CGSize(width: 340, height: 230)
    private let topic: String
    private var actors: [String: SKNode] = [:]
    private let stone = UIColor(hex: "E2CDA6"), dark = UIColor(hex: "B58B55"), ink = UIColor(hex: "1C2B4A")
    private let red = UIColor(hex: "C8342B"), water = UIColor(hex: "2D6EA6"), earth = UIColor(hex: "8A6240")

    init(_ topic: String) {
        self.topic = topic
        super.init(size: Self.area)
        scaleMode = .aspectFit
        build()
    }

    required init?(coder: NSCoder) { fatalError("Create DemoScene in code") }

    // MARK: Tools

    @discardableResult
    private func box(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ color: UIColor, _ name: String? = nil,
                     in parent: SKNode? = nil) -> SKSpriteNode {
        let node = SKSpriteNode(color: color, size: CGSize(width: w, height: h))
        node.position = CGPoint(x: x + w / 2, y: y + h / 2)
        (parent ?? self).addChild(node)
        if let name { actors[name] = node }
        return node
    }

    @discardableResult
    private func poly(_ points: [(CGFloat, CGFloat)], _ color: UIColor, _ name: String? = nil, z: CGFloat = 0) -> SKShapeNode {
        let path = CGMutablePath()
        path.addLines(between: points.map { CGPoint(x: $0.0, y: $0.1) })
        path.closeSubpath()
        let node = SKShapeNode(path: path)
        node.fillColor = color
        node.strokeColor = .clear
        node.zPosition = z
        addChild(node)
        if let name { actors[name] = node }
        return node
    }

    @discardableResult
    private func ball(_ x: CGFloat, _ y: CGFloat, _ radius: CGFloat, _ color: UIColor, _ name: String? = nil, z: CGFloat = 5) -> SKShapeNode {
        let node = SKShapeNode(circleOfRadius: radius)
        node.fillColor = color
        node.strokeColor = .clear
        node.position = CGPoint(x: x, y: y)
        node.zPosition = z
        addChild(node)
        if let name { actors[name] = node }
        return node
    }

    private func fly(_ name: String, _ points: [(CGFloat, CGFloat)], _ times: [Double], then: SKAction = .wait(forDuration: 0)) {
        let moves = zip(points, times).map { SKAction.move(to: CGPoint(x: $0.0, y: $0.1), duration: $1) }
        actors[name]?.run(.sequence(moves + [then]))
    }

    func play() {
        removeAllChildren()
        actors = [:]
        build()
        perform()
    }

    // MARK: Drawings

    private func build() {
        switch topic {
        case "bond":
            backgroundColor = UIColor(hex: "8CC5B8")
            box(0, 0, 340, 36, earth)
            for side in 0..<2 {
                let wall = SKNode()
                addChild(wall)
                for row in 0..<5 {
                    let shift: CGFloat = side == 1 && row % 2 == 1 ? 16 : 0
                    for i in 0..<4 {
                        let start = CGFloat(side) * 170 + 21
                        var x = start + CGFloat(i) * 32 + shift, w: CGFloat = 30
                        if shift > 0, i == 3 { w = 14 } // closes the course at the right edge
                        if shift > 0, i == 0 { box(start, 36 + CGFloat(row) * 26, 14, 24, stone, in: wall) }
                        x = min(x, start + 112)
                        let left = side == 0 && i < 2
                        box(x, 36 + CGFloat(row) * 26, w, 24, (row + i) % 2 == 0 ? stone : UIColor(hex: "D3BB8F"),
                            "s\(side)-\(row)-\(i)-\(left ? "L" : "R")", in: wall)
                    }
                }
            }
        case "batter":
            backgroundColor = UIColor(hex: "F7CF6B")
            box(0, 0, 340, 36, earth)
            poly([(0, 36), (150, 36), (92, 96), (92, 206), (0, 206)], stone)
            for i in 0..<3 { box(CGFloat(i) * 36, 206, 20, 12, stone) }
            poly([(92, 96), (150, 36), (92, 36)], dark)
            ball(104, 204, 9, ink, "rock")
            for i in 0..<3 {
                let figure = SKNode()
                figure.position = CGPoint(x: 236 + CGFloat(i) * 32, y: 36)
                addChild(figure)
                box(-6, 0, 12, 24, red, in: figure)
                let head = SKShapeNode(circleOfRadius: 7)
                head.fillColor = UIColor(hex: "F4E7CC")
                head.strokeColor = .clear
                head.position.y = 31
                figure.addChild(head)
                actors["man\(i)"] = figure
            }
        case "round":
            backgroundColor = UIColor(hex: "9FBF7A")
            poly([(40, 30), (130, 30), (130, 98), (108, 120), (40, 120)], stone)
            poly([(130, 98), (130, 120), (108, 120)], stone, "corner")
            box(62, 52, 46, 46, dark).zPosition = 1
            ball(255, 75, 46, stone, z: 0)
            ball(255, 75, 24, dark, z: 1)
            ball(156, 214, 8, ink, "left")
            ball(322, 214, 8, ink, "right")
        case "loop":
            backgroundColor = UIColor(hex: "9FBF7A")
            box(0, 0, 340, 60, UIColor(hex: "B59A72"))
            poly([(0, 60), (124, 60), (166, 130), (0, 130)], stone)
            poly([(340, 60), (216, 60), (174, 130), (340, 130)], stone)
            ball(170, 46, 11, red, "archer")
        case "moat":
            backgroundColor = UIColor(hex: "8CC5E0")
            box(0, 0, 340, 120, earth)
            box(236, 120, 70, 80, stone).zPosition = 1
            for i in 0..<3 { box(236 + CGFloat(i) * 27, 200, 16, 12, stone).zPosition = 1 }
            poly([(130, 120), (222, 120), (206, 62), (146, 62)], water, z: 2)
            box(0, 34, 1, 28, ink, "tunnel").anchorPoint = CGPoint(x: 0, y: 0.5)
            actors["tunnel"]?.position = CGPoint(x: 0, y: 48)
            ball(8, 46, 8, red, "miner")
        default: // bastion
            backgroundColor = UIColor(hex: "9FBF7A")
            for x in [CGFloat(0), 180] { box(x, 0, 160, 60, stone) }
            ball(80, 60, 40, stone, z: 0)
            poly([(228, 60), (222, 78), (260, 128), (298, 78), (292, 60)], stone)
            for (i, x) in [CGFloat(28), 132, 205, 315].enumerated() { ball(x, 60, 7, ink, "gun\(i)") }
        }
    }

    // MARK: Experiments

    private func perform() {
        switch topic {
        case "bond":
            for (name, node) in actors {
                let side = name.hasPrefix("s0") ? 0 : 1
                let row = CGFloat(Int(String(name.split(separator: "-")[1])) ?? 0)
                if side == 0 { // the straight joint opens, widest at the top
                    let way: CGFloat = name.hasSuffix("L") ? -1 : 1
                    let lean = SKAction.group([.moveBy(x: way * (2 + row * 4), y: -row, duration: 0.9), .rotate(byAngle: -way * 0.06, duration: 0.9)])
                    lean.timingMode = .easeIn
                    node.run(.sequence([.wait(forDuration: 0.5), lean]))
                } else {
                    node.run(.sequence([.wait(forDuration: 0.5), .moveBy(x: 0, y: -3, duration: 0.25), .moveBy(x: 0, y: 1, duration: 0.15)]))
                }
            }
        case "batter":
            let drop = SKAction.move(to: CGPoint(x: 104, y: 98), duration: 0.55)
            drop.timingMode = .easeIn
            actors["rock"]?.run(.sequence([.wait(forDuration: 0.4), drop, .move(to: CGPoint(x: 160, y: 50), duration: 0.16),
                                           .move(to: CGPoint(x: 350, y: 56), duration: 0.55)]))
            for i in 0..<3 {
                let tumble = SKAction.group([.rotate(byAngle: -1.5, duration: 0.3), .moveBy(x: 12, y: 2, duration: 0.3)])
                actors["man\(i)"]?.run(.sequence([.wait(forDuration: 1.3 + Double(i) * 0.1), tumble]))
            }
        case "round":
            fly("left", [(156, 214), (124, 118), (112, 190)], [0.4, 0.55, 0.9], then: .fadeOut(withDuration: 0.3))
            actors["corner"]?.run(.sequence([.wait(forDuration: 0.95), .group([.moveBy(x: 34, y: 22, duration: 0.7), .fadeOut(withDuration: 1.2)])]))
            // The ball only brushes the curve and keeps going.
            fly("right", [(322, 214), (300, 104), (330, -20)], [0.4, 0.55, 0.75])
        case "loop":
            actors["archer"]?.run(.sequence([.move(to: CGPoint(x: 144, y: 40), duration: 0.4), .move(to: CGPoint(x: 196, y: 40), duration: 1.4),
                                             .move(to: CGPoint(x: 170, y: 46), duration: 0.5)]))
            for i in 0..<7 {
                let start = CGPoint(x: 144 + CGFloat(i) * 52 / 6, y: 40)
                let slope = (170 - start.x) / 90
                let path = CGMutablePath()
                path.move(to: start)
                path.addLine(to: CGPoint(x: start.x + slope * 190, y: 230))
                let line = SKShapeNode(path: path)
                line.strokeColor = red
                line.lineWidth = 2.5
                line.alpha = 0
                line.zPosition = 3
                addChild(line)
                line.run(.sequence([.wait(forDuration: 0.4 + Double(i) * 0.23), .fadeIn(withDuration: 0.1)]))
            }
        case "moat":
            actors["tunnel"]?.run(.resize(toWidth: 172, duration: 1.4))
            actors["miner"]?.run(.sequence([.moveTo(x: 164, duration: 1.4), .moveTo(x: 20, duration: 0.7)]))
            let flood = box(0, 34, 1, 28, water)
            flood.anchorPoint = CGPoint(x: 1, y: 0.5)
            flood.position = CGPoint(x: 172, y: 48)
            flood.zPosition = 3
            flood.isHidden = true
            flood.run(.sequence([.wait(forDuration: 1.4), .unhide(), .resize(toWidth: 172, duration: 0.9)]))
        default:
            // Round: shots graze the curve and cross above it, leaving a sheltered triangle.
            let shelter = poly([(49, 86), (80, 122), (111, 86), (96, 97), (80, 100), (64, 97)], red, z: 1)
            shelter.alpha = 0
            shelter.run(.sequence([.wait(forDuration: 1.3), .fadeAlpha(to: 0.9, duration: 0.3), .fadeAlpha(to: 0.4, duration: 0.3), .fadeAlpha(to: 0.9, duration: 0.3)]))
            let shots: [((CGFloat, CGFloat), (CGFloat, CGFloat))] = [
                ((28, 60), (119, 170)), ((132, 60), (41, 170)), ((205, 60), (289, 170)), ((315, 60), (231, 170))]
            for (i, shot) in shots.enumerated() {
                let path = CGMutablePath()
                path.move(to: CGPoint(x: shot.0.0, y: shot.0.1))
                path.addLine(to: CGPoint(x: shot.1.0, y: shot.1.1))
                let line = SKShapeNode(path: path)
                line.strokeColor = ink
                line.lineWidth = 2.5
                line.alpha = 0
                line.zPosition = 3
                addChild(line)
                line.run(.sequence([.wait(forDuration: 0.4 + Double(i % 2) * 0.4), .fadeIn(withDuration: 0.15)]))
            }
        }
    }
}
