import CoreGraphics

/// One stone's place in the wall.
struct Cell {
    let row: Int
    let rect: CGRect
    let coverage: CGFloat
    var beneath: [Int] = []
}

/// The rules of the game. A value type, so a saved copy is all that Undo needs.
struct Site {
    static let shelves = 3
    private(set) var cells: [Cell]
    private(set) var piles: [[Int]]      // the first stone of each pile is the one you can take
    private(set) var scaffold: [Int] = []
    private(set) var laid: Set<Int> = []

    var isFinished: Bool { laid.count == cells.count }

    func canLay(_ stone: Int) -> Bool { cells[stone].beneath.allSatisfy { laid.contains($0) } }
    func isOpen(_ cell: Int) -> Bool { !laid.contains(cell) && canLay(cell) }
    func canTake(_ stone: Int) -> Bool { scaffold.contains(stone) || piles.contains { $0.first == stone } }
    func canShelve(_ stone: Int) -> Bool { scaffold.count < Self.shelves && piles.contains { $0.first == stone } }

    mutating func lay(_ stone: Int) {
        remove(stone)
        laid.insert(stone)
    }
    mutating func shelve(_ stone: Int) {
        remove(stone)
        scaffold.append(stone)
    }
    private mutating func remove(_ stone: Int) {
        scaffold.removeAll { $0 == stone }
        for i in piles.indices where piles[i].first == stone { piles[i].removeFirst() }
    }

    /// Laying a stone that fits never hurts, so only the choice of which stone to shelve needs searching.
    func shelvesNeeded() -> Int? {
        var seen = Set<[Int]>()
        var wave = [self]
        var steps = 0
        while !wave.isEmpty {
            var next: [Site] = []
            for var site in wave {
                site.layEverythingThatFits()
                if site.isFinished { return steps }
                guard site.scaffold.count < Self.shelves, seen.insert(site.piles.map(\.count)).inserted else { continue }
                for pile in site.piles {
                    guard let top = pile.first else { continue }
                    var copy = site
                    copy.shelve(top)
                    next.append(copy)
                }
            }
            wave = next
            steps += 1
        }
        return nil
    }

    private mutating func layEverythingThatFits() {
        var moved = true
        while moved {
            moved = false
            for stone in piles.compactMap(\.first) + scaffold where canLay(stone) {
                lay(stone)
                moved = true
            }
        }
    }

    // MARK: Cutting and dealing

    static func make(fort: Fort, level: Int, fine: Bool) -> Site {
        let finer = fine ? 1 : 0
        let rows = 4 + (level >= 3 ? 1 : 0) + (level >= 7 ? 1 : 0) + finer
        let columns = 3 + (level >= 2 ? 1 : 0) + (level >= 6 ? 1 : 0) + finer
        let cells = cutStones(fort, rows: rows, columns: columns)
        let swaps = 2 + level / 2 + finer * 4
        var plain = Site(cells: cells, piles: [])
        for attempt in 0..<40 {
            let site = Site(cells: cells, piles: deal(cells, swaps: attempt < 39 ? swaps : 0))
            plain = site
            if let needed = site.shelvesNeeded(), needed > 0 { return site }
        }
        return plain // dealt in building order, always solvable
    }

    private static func cutStones(_ fort: Fort, rows: Int, columns: Int) -> [Cell] {
        let x = CGFloat(fort.cut[0]), y = CGFloat(fort.cut[1]), w = CGFloat(fort.cut[2]), h = CGFloat(fort.cut[3])
        let height = h / CGFloat(rows), width = w / CGFloat(columns)
        var places: [(row: Int, rect: CGRect)] = []
        for row in 0..<rows {
            var edges = (0...columns).map { x + CGFloat($0) * width }
            if row % 2 == 1 { // every second course is shifted by half a stone
                edges = [x] + (0..<columns).map { x + (CGFloat($0) + 0.5) * width } + [x + w]
            }
            for (left, right) in zip(edges, edges.dropFirst()) {
                places.append((row, CGRect(x: left, y: y + h - CGFloat(row + 1) * height, width: right - left, height: height)))
            }
        }
        let coverage = Painter.coverage(fort, places.map(\.rect))
        var cells: [Cell] = []
        for (place, share) in zip(places, coverage) where share >= 0.06 { // open sky is not a stone
            cells.append(Cell(row: place.row, rect: place.rect, coverage: share))
        }
        for i in cells.indices {
            cells[i].beneath = cells.indices.filter { j in
                cells[j].row == cells[i].row - 1
                    && min(cells[j].rect.maxX, cells[i].rect.maxX) - max(cells[j].rect.minX, cells[i].rect.minX) > 1
            }
        }
        return cells
    }

    private static func deal(_ cells: [Cell], swaps: Int) -> [[Int]] {
        var piles: [[Int]] = [[], [], [], []]
        var done = Set<Int>()
        while done.count < cells.count {
            let ready = cells.indices.filter { !done.contains($0) && cells[$0].beneath.allSatisfy { done.contains($0) } }
            guard let stone = ready.randomElement() else { break }
            piles[done.count % 4].append(stone)
            done.insert(stone)
        }
        for _ in 0..<swaps {
            let p = Int.random(in: 0..<4)
            guard piles[p].count > 1 else { continue }
            let i = Int.random(in: 0..<(piles[p].count - 1))
            piles[p].swapAt(i, i + 1)
        }
        return piles
    }

    private init(cells: [Cell], piles: [[Int]]) {
        self.cells = cells
        self.piles = piles
    }
}
