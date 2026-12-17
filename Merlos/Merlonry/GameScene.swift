import SpriteKit

/// The building site. Every stone is a slice of the fortress picture; the scene only shows what BuildSession decides.
final class GameScene: SKScene {
    private weak var session: BuildSession?
    private let fort: Fort
    private let board = SKNode()          // canvas coordinates, centred, scaled by `zoom`
    private var stones: [SKSpriteNode] = []
    private var counts: [SKLabelNode] = []
    private var guides = SKNode()
    private var ghost = SKSpriteNode()
    private var zoom: CGFloat = 1
    private var held: Int?
    private let knock = UIImpactFeedbackGenerator(style: .medium)
    private let warn = UINotificationFeedbackGenerator()

    init(size: CGSize, session: BuildSession) {
        self.session = session
        fort = session.fort
        super.init(size: size)
        scaleMode = .aspectFit
        backgroundColor = UIColor(hex: "1C2B4A")
    }

    required init?(coder: NSCoder) { fatalError("Create GameScene in code") }

    // MARK: Layout

    private var side: CGFloat { min(size.width - 20, size.height - 190) }
    private var spare: CGFloat { max(0, size.height - side - 190) } // tall phones get looser spacing
    private var pileY: CGFloat { size.height - side - 50 - min(spare * 0.3, 30) }
    private var scaffoldY: CGFloat { pileY - 92 - min(spare * 0.2, 14) }
    private var slot: CGSize { CGSize(width: (size.width - 20) / 4 - 8, height: 80) }
    private func pileX(_ i: Int) -> CGFloat { 10 + (CGFloat(i) + 0.5) * (size.width - 20) / 4 }

    private func boardPoint(_ stone: Int) -> CGPoint {
        guard let cell = session?.site.cells[stone] else { return .zero }
        return CGPoint(x: board.position.x + (cell.rect.midX - 180) * zoom,
                       y: board.position.y + (180 - cell.rect.midY) * zoom)
    }

    override func didMove(to view: SKView) {
        guard board.parent == nil, let session else { return }
        zoom = side / 360
        board.setScale(zoom)
        board.position = CGPoint(x: size.width / 2, y: size.height - side / 2)
        addChild(board)
        board.addChild(SKSpriteNode(texture: SKTexture(image: Painter.picture(fort, ["back"])), size: Painter.canvas))

        // The finished fortress shows faintly as a plan. The fine cut gives only its outline.
        ghost = SKSpriteNode(texture: SKTexture(image: Painter.picture(fort, ["fort"])), size: Painter.canvas)
        ghost.alpha = session.fine ? 0.13 : 0.24
        ghost.zPosition = 1
        if session.fine {
            ghost.color = UIColor(hex: "1C2B4A")
            ghost.colorBlendFactor = 1
        }
        board.addChild(ghost)
        guides.zPosition = 30
        board.addChild(guides)

        for i in 0..<4 {
            addPlate(CGPoint(x: pileX(i), y: pileY), color: "2A3D63")
            let count = text("", 14)
            count.position = CGPoint(x: pileX(i) + slot.width / 2 - 11, y: pileY - slot.height / 2 + 11)
            count.zPosition = 20
            addChild(count)
            counts.append(count)
        }
        let title = text("Scaffold", 17)
        title.position = CGPoint(x: pileX(0), y: scaffoldY)
        addChild(title)
        for i in 1..<4 { addPlate(CGPoint(x: pileX(i), y: scaffoldY), color: "6E4B2F") }

        for (i, cell) in session.site.cells.enumerated() {
            let node = SKSpriteNode(texture: SKTexture(image: Painter.stone(fort, cell.rect)), size: cell.rect.size)
            node.color = UIColor(hex: "1C2B4A")
            node.name = "\(i)"
            addChild(node)
            stones.append(node)
        }
        sync(animated: false)
    }

    private func addPlate(_ point: CGPoint, color: String) {
        let plate = SKShapeNode(rectOf: slot)
        plate.fillColor = UIColor(hex: color)
        plate.strokeColor = .clear
        plate.position = point
        addChild(plate)
    }

    private func text(_ string: String, _ points: CGFloat) -> SKLabelNode {
        let label = SKLabelNode(fontNamed: "Optima-Bold")
        label.text = string
        label.fontSize = points
        label.fontColor = UIColor(hex: "F4E7CC")
        label.verticalAlignmentMode = .center
        return label
    }

    /// Moves every stone to the place the rules say it has.
    func sync(animated: Bool) {
        guard let site = session?.site, stones.count == site.cells.count else { return }
        for (i, node) in stones.enumerated() where i != held {
            var point = CGPoint.zero, scale = zoom, depth: CGFloat = 2, tint: CGFloat = 0
            var hidden = false
            let rect = site.cells[i].rect
            let trayScale = min((slot.width - 10) / rect.width, 62 / rect.height, zoom)
            if site.laid.contains(i) {
                point = boardPoint(i)
            } else if let place = site.scaffold.firstIndex(of: i) {
                point = CGPoint(x: pileX(place + 1), y: scaffoldY)
                scale = trayScale
                depth = 10
            } else if let pile = site.piles.firstIndex(where: { $0.contains(i) }), let order = site.piles[pile].firstIndex(of: i) {
                // The next stone peeks out from behind the top one.
                point = CGPoint(x: pileX(pile) + (order == 0 ? -3 : 7), y: pileY + (order == 0 ? -5 : 8))
                scale = trayScale * (order == 0 ? 1 : 0.94)
                depth = order == 0 ? 12 : 11
                tint = order == 0 ? 0 : 0.5
                hidden = order > 1
            }
            node.isHidden = hidden
            node.zPosition = depth
            node.colorBlendFactor = tint
            node.removeAllActions()
            if animated {
                let move = SKAction.group([.move(to: point, duration: 0.2), .scale(to: scale, duration: 0.2)])
                move.timingMode = .easeOut
                node.run(move)
            } else {
                node.position = point
                node.setScale(scale)
            }
        }
        for (i, label) in counts.enumerated() { label.text = site.piles[i].isEmpty ? "" : "\(site.piles[i].count)" }
    }

    // MARK: Touches

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard held == nil, let session, !session.finished, let point = touches.first?.location(in: self) else { return }
        let reach = CGSize(width: slot.width + 8, height: slot.height + 8)
        func touched(_ x: CGFloat, _ y: CGFloat) -> Bool { abs(point.x - x) < reach.width / 2 && abs(point.y - y) < reach.height / 2 }
        var found: Int?
        for i in 0..<4 where touched(pileX(i), pileY) { found = session.site.piles[i].first }
        for (i, shelved) in session.site.scaffold.enumerated() where touched(pileX(i + 1), scaffoldY) { found = shelved }
        guard let stone = found else { return }
        held = stone
        let node = stones[stone]
        node.removeAllActions()
        node.zPosition = 100
        node.colorBlendFactor = 0
        node.run(.scale(to: zoom, duration: 0.1))
        node.position = lifted(point)
        showGuides(session.site)
    }

    /// Keeps the stone above the fingertip so it stays visible.
    private func lifted(_ point: CGPoint) -> CGPoint { CGPoint(x: point.x, y: point.y + 44) }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let held, let point = touches.first?.location(in: self) else { return }
        stones[held].position = lifted(point)
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let stone = held, let session, let finger = touches.first?.location(in: self) else { return }
        held = nil
        guides.removeAllChildren()
        let spot = canvasPoint(stones[stone].position)
        let cells = session.site.cells
        if cells[stone].rect.insetBy(dx: -10, dy: -10).contains(spot) {
            if session.lay(stone) {
                knock.impactOccurred()
                Sound.shared.set(row: cells[stone].row)
                dust(at: boardPoint(stone))
            }
        } else if let other = cells.indices.first(where: { cells[$0].rect.contains(spot) }), session.site.isOpen(other) {
            session.misplace()
            warn.notificationOccurred(.warning)
            Sound.shared.crack()
        } else if finger.y < scaffoldY + slot.height / 2 + 4 {
            if session.shelve(stone) { Sound.shared.wood() }
        }
        sync(animated: true)
        if session.finished { celebrate() }
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        held = nil
        guides.removeAllChildren()
        sync(animated: true)
    }

    private func canvasPoint(_ point: CGPoint) -> CGPoint {
        CGPoint(x: (point.x - board.position.x) / zoom + 180, y: 180 - (point.y - board.position.y) / zoom)
    }

    /// Dashed outlines show where the wall is ready for a stone, not which stone goes there.
    private func showGuides(_ site: Site) {
        guides.removeAllChildren()
        for i in site.cells.indices where site.isOpen(i) {
            let r = site.cells[i].rect.insetBy(dx: 2, dy: 2)
            let frame = CGPath(rect: CGRect(x: r.minX - 180, y: 180 - r.maxY, width: r.width, height: r.height), transform: nil)
            let outline = SKShapeNode(path: frame.copy(dashingWithPhase: 0, lengths: [7, 5]))
            outline.strokeColor = .white
            outline.lineWidth = 2.5
            guides.addChild(outline)
        }
    }

    private func dust(at point: CGPoint) {
        guard !UIAccessibility.isReduceMotionEnabled else { return }
        for _ in 0..<9 {
            let grain = SKSpriteNode(color: UIColor(hex: "F4E7CC"), size: CGSize(width: 5, height: 5))
            grain.position = CGPoint(x: point.x + .random(in: -30...30), y: point.y - 14)
            grain.zPosition = 50
            addChild(grain)
            let fly = SKAction.group([.moveBy(x: .random(in: -26...26), y: .random(in: 8...34), duration: 0.45),
                                      .fadeOut(withDuration: 0.45), .rotate(byAngle: 2, duration: 0.45)])
            fly.timingMode = .easeOut
            grain.run(.sequence([fly, .removeFromParent()]))
        }
    }

    // MARK: The fortress wakes up

    private func celebrate() {
        ghost.colorBlendFactor = 0
        ghost.zPosition = 40
        ghost.alpha = 0
        ghost.run(.sequence([.wait(forDuration: 0.35), .fadeIn(withDuration: 0.5)]))
        for node in stones { node.run(.sequence([.wait(forDuration: 0.9), .hide()])) }
        carveMark()
        let life = Life.node(fort)
        life.zPosition = 45
        life.alpha = 0
        board.addChild(life)
        life.run(.sequence([.wait(forDuration: 0.9), .fadeIn(withDuration: 0.5)]))
        run(.sequence([.wait(forDuration: 0.6), .run { Sound.shared.horn() }]))
    }

    /// The player's own mason's mark is cut into a stone near the ground.
    private func carveMark() {
        guard let cells = session?.site.cells, let home = cells.first(where: { $0.coverage > 0.9 }) ?? cells.first else { return }
        let path = CGMutablePath()
        for stroke in Store.shared.mark {
            let points = stroke.map { CGPoint(x: CGFloat($0 % 3 - 1) * 9, y: CGFloat(1 - $0 / 3) * 9) }
            path.addLines(between: points)
        }
        let mark = SKShapeNode(path: path)
        mark.strokeColor = UIColor(hex: "1C2B4A").withAlphaComponent(0.75)
        mark.lineWidth = 2.5
        mark.lineCap = .round
        mark.position = CGPoint(x: home.rect.minX + 22 - 180, y: 180 - home.rect.midY)
        mark.zPosition = 42
        mark.alpha = 0
        board.addChild(mark)
        mark.run(.sequence([.wait(forDuration: 1.4), .fadeIn(withDuration: 0.6)]))
    }
}

/// Small moving details listed in each fortress recipe under "life".
enum Life {
    static func node(_ fort: Fort) -> SKNode {
        let root = SKNode()
        for (i, line) in Painter.lines(fort, "life").enumerated() {
            let words = line.split(separator: " ").map(String.init)
            guard words.count > 3 else { continue }
            let color = UIColor(hex: words[1])
            let n = words.dropFirst(2).map { CGFloat(Double($0) ?? 0) }
            let point = CGPoint(x: n[0] - 180, y: 180 - n[1])
            let node: SKNode
            switch words[0] {
            case "flag": node = flag(color)
            case "wave": node = wave(color, width: n.count > 2 ? n[2] : 40)
            case "bird": node = bird(color, delay: Double(i) * 0.4)
            case "smoke": node = smoke(color)
            case "glow":
                guard n.count > 3 else { continue }
                node = glow(color, CGSize(width: n[2], height: n[3]), delay: 0.6 + Double(i) * 0.35)
            default: continue
            }
            node.position = point
            root.addChild(node)
        }
        return root
    }

    private static func flag(_ color: UIColor) -> SKNode {
        let root = SKNode()
        let pole = SKSpriteNode(color: UIColor(hex: "1C2B4A"), size: CGSize(width: 2.5, height: 30))
        pole.anchorPoint = CGPoint(x: 0.5, y: 0)
        root.addChild(pole)
        let cloth = SKShapeNode()
        cloth.fillColor = color
        cloth.strokeColor = .clear
        cloth.position = CGPoint(x: 1, y: 16)
        root.addChild(cloth)
        cloth.run(.repeatForever(.customAction(withDuration: 1.2) { node, time in
            let path = CGMutablePath()
            let phase = time / 1.2 * 2 * CGFloat.pi
            func lift(_ x: CGFloat) -> CGFloat { sin(x * 0.3 - phase) * x * 0.11 }
            path.move(to: .zero)
            for x in stride(from: CGFloat(0), through: 24, by: 4) { path.addLine(to: CGPoint(x: x, y: 13 + lift(x))) }
            for x in stride(from: CGFloat(24), through: 0, by: -4) { path.addLine(to: CGPoint(x: x, y: lift(x))) }
            path.closeSubpath()
            (node as? SKShapeNode)?.path = path
        }))
        return root
    }

    private static func wave(_ color: UIColor, width: CGFloat) -> SKNode {
        let path = CGMutablePath()
        path.move(to: .zero)
        path.addQuadCurve(to: CGPoint(x: width, y: 0), control: CGPoint(x: width / 2, y: 9))
        let line = SKShapeNode(path: path)
        line.strokeColor = color
        line.lineWidth = 3
        line.lineCap = .round
        let drift = SKAction.moveBy(x: 14, y: 0, duration: 1.8)
        drift.timingMode = .easeInEaseOut
        line.run(.repeatForever(.sequence([drift, drift.reversed()])))
        return line
    }

    private static func bird(_ color: UIColor, delay: Double) -> SKNode {
        let root = SKNode()
        let wings = SKShapeNode()
        wings.strokeColor = color
        wings.lineWidth = 3
        wings.lineCap = .round
        root.addChild(wings)
        wings.run(.repeatForever(.customAction(withDuration: 0.7) { node, time in
            let phase = time / 0.7 * 2 * CGFloat.pi
            let tip = 2 + sin(phase) * 6
            let path = CGMutablePath()
            path.move(to: CGPoint(x: -10, y: tip))
            path.addQuadCurve(to: .zero, control: CGPoint(x: -5, y: 6))
            path.addQuadCurve(to: CGPoint(x: 10, y: tip), control: CGPoint(x: 5, y: 6))
            (node as? SKShapeNode)?.path = path
        }))
        let glide = SKAction.moveBy(x: 34, y: 12, duration: 2.6)
        glide.timingMode = .easeInEaseOut
        wings.run(.sequence([.wait(forDuration: delay), .repeatForever(.sequence([glide, glide.reversed()]))]))
        return root
    }

    private static func smoke(_ color: UIColor) -> SKNode {
        let root = SKNode()
        for i in 0..<3 {
            let puff = SKShapeNode(circleOfRadius: 6)
            puff.fillColor = color
            puff.strokeColor = .clear
            puff.alpha = 0
            root.addChild(puff)
            let rise = SKAction.group([.moveBy(x: 12, y: 46, duration: 2.4), .scale(to: 2, duration: 2.4),
                                       .sequence([.fadeAlpha(to: 0.7, duration: 0.5), .fadeOut(withDuration: 1.9)])])
            let again = SKAction.sequence([rise, .group([.moveBy(x: -12, y: -46, duration: 0), .scale(to: 1, duration: 0)])])
            puff.run(.sequence([.wait(forDuration: Double(i) * 0.8), .repeatForever(again)]))
        }
        return root
    }

    private static func glow(_ color: UIColor, _ size: CGSize, delay: Double) -> SKNode {
        // The recipe gives the top left corner of the window.
        let root = SKNode()
        let lit = SKShapeNode(rect: CGRect(x: 1.5, y: -size.height + 1, width: size.width - 3, height: size.height - 3),
                              cornerRadius: min(4, size.width / 2 - 2))
        lit.fillColor = color
        lit.strokeColor = .clear
        lit.alpha = 0
        root.addChild(lit)
        let flicker = SKAction.sequence([.fadeAlpha(to: 0.75, duration: 0.5), .fadeAlpha(to: 1, duration: 0.4), .wait(forDuration: 0.9, withRange: 0.8)])
        lit.run(.sequence([.wait(forDuration: delay), .fadeIn(withDuration: 0.3), .repeatForever(flicker)]))
        return root
    }
}
