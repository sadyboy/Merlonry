import SwiftUI
import SpriteKit

/// State of one build. The scene asks it to act, SwiftUI shows the result.
final class BuildSession: ObservableObject {
    let index: Int
    let fine: Bool
    let fort: Fort
    @Published private(set) var site: Site
    @Published private(set) var seals = 3
    @Published private(set) var message: String
    @Published private(set) var finished = false
    private var history: [Site] = []
    private var scene: GameScene?

    init(index: Int, fine: Bool) {
        self.index = index
        self.fine = fine
        fort = Fort.all[index]
        site = Site.make(fort: Fort.all[index], level: index, fine: fine)
        switch (index, fine) {
        case (0, false): message = "Drag a stone to its place in the wall. Start at the ground."
        case (1, false): message = "Nothing fits? Park a stone on the scaffold and use the one behind it."
        case (_, true): message = "Fine cut: smaller stones, and only an outline to follow."
        default: message = "Build from the ground up."
        }
    }

    func stage(size: CGSize) -> GameScene {
        if let scene { return scene }
        let new = GameScene(size: size, session: self)
        scene = new
        return new
    }

    var canUndo: Bool { !history.isEmpty && !finished }

    func lay(_ stone: Int) -> Bool {
        guard site.canLay(stone) else {
            message = "Right place, but too early. Lay the stones beneath it first."
            return false
        }
        history.append(site)
        site.lay(stone)
        if site.isFinished {
            finished = true
            Store.shared.finishBuild(fort, fine: fine, seals: seals, stones: site.cells.count)
        } else {
            checkForDeadEnd()
        }
        return true
    }

    func shelve(_ stone: Int) -> Bool {
        guard site.canShelve(stone) else {
            if !site.scaffold.contains(stone) { message = "The scaffold is full." }
            return false
        }
        history.append(site)
        site.shelve(stone)
        checkForDeadEnd()
        return true
    }

    func misplace() {
        if seals > 1 {
            seals -= 1
            message = "That stone belongs somewhere else. One seal cracked."
        } else {
            message = "That stone belongs somewhere else. Look at the plan behind the wall."
        }
    }

    func undo() {
        guard canUndo, let last = history.popLast() else { return }
        site = last
        message = "One step back."
        scene?.sync(animated: true)
    }

    func restart() {
        guard canUndo else { return }
        site = history[0]
        history.removeAll()
        message = "Cleared. The stones are in the same order."
        scene?.sync(animated: true)
    }

    private func checkForDeadEnd() {
        let left = site.cells.count - site.laid.count
        message = site.shelvesNeeded() == nil ? "No way up from here. Undo a step or two."
            : left == 1 ? "One stone left." : "\(left) stones left."
    }
}

struct BuildView: View {
    @StateObject private var session: BuildSession
    @Binding var path: [Route]

    init(index: Int, fine: Bool, path: Binding<[Route]>) {
        _session = StateObject(wrappedValue: BuildSession(index: index, fine: fine))
        _path = path
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 6) {
                Button("Map") { path.removeAll() }
                Spacer()
                SealRow(count: session.seals, size: 24)
                    .accessibilityLabel("\(session.seals) of 3 seals left")
                Spacer()
                Button("Undo") { session.undo() }.disabled(!session.canUndo)
                Button("Restart") { session.restart() }.disabled(!session.canUndo)
            }
            .buttonStyle(QuietButton())
            .padding(.horizontal, 12)

            Text(session.message)
                .font(.mason(16))
                .foregroundColor(.lime)
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.75)
                .frame(maxWidth: .infinity, minHeight: 46, maxHeight: 46)
                .padding(.horizontal, 16)

            GeometryReader { area in
                if area.size.height > 100 {
                    SpriteView(scene: session.stage(size: area.size), options: [.ignoresSiblingOrder])
                        .accessibilityLabel("Building site of \(session.fort.name)")
                }
            }
        }
        .background(Color.night.ignoresSafeArea())
        .overlay(alignment: .bottom) {
            if session.finished { result.transition(.move(edge: .bottom)) }
        }
        .animation(.spring(response: 0.6, dampingFraction: 0.85).delay(1.6), value: session.finished)
        .toolbar(.hidden, for: .navigationBar)
    }

    private var result: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(session.fort.name).font(.carved(23))
                    Text(session.fort.place).font(.mason(16))
                    Text(session.fort.date).font(.mason(16))
                }
                Spacer()
                SealRow(count: session.seals, size: 28)
            }
            Text(session.fort.fact).font(.mason(17)).fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 12) {
                Button("Map") { path.removeAll() }.buttonStyle(CrenelButton(color: .night))
                if !session.fine, session.index + 1 < Fort.all.count {
                    Button("Next") { path = [.build(session.index + 1, false)] }.buttonStyle(CrenelButton(color: .wax))
                } else if !session.fine {
                    Button("Fine cut") { path = [.build(session.index, true)] }.buttonStyle(CrenelButton(color: .wax))
                }
            }
            .padding(.top, 8)
        }
        .foregroundColor(.night)
        .padding(18)
        .background(Color.lime.ignoresSafeArea(edges: .bottom))
    }
}
