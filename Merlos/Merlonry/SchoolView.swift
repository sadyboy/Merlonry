import SwiftUI
import SpriteKit

/// Predict first, then watch it happen.
struct Lesson {
    let id, title, setup, question: String
    let answers: [String]
    let correct: Int
    let why: String

    static let all: [Lesson] = [
        Lesson(id: "bond", title: "Why joints are staggered",
               setup: "Two walls use the same stones. In the left one the joints line up. In the right one every stone overlaps two below.",
               question: "The ground sinks in the middle. Which wall splits?",
               answers: ["The left one", "The right one"], correct: 0,
               why: "A straight joint is a ready-made crack. Overlapping stones tie the wall together and spread the load."),
        Lesson(id: "batter", title: "The sloping foot",
               setup: "Many castle walls lean outward at the bottom. This slope is called a batter.",
               question: "A defender drops a stone straight down the wall. What happens?",
               answers: ["It stops at the foot", "It shoots outward"], correct: 1,
               why: "The slope throws falling stones toward the attackers. It also makes the base thicker and harder to undermine."),
        Lesson(id: "round", title: "Square or round?",
               setup: "Here are two towers seen from above. A stone ball flies at the edge of each one.",
               question: "Which tower loses a piece?",
               answers: ["The square tower", "The round tower"], correct: 0,
               why: "A corner sticks out and has little behind it. A curve has no corner to break, and balls tend to glance off."),
        Lesson(id: "loop", title: "The narrow window",
               setup: "This is an arrow loop from above. The outside is at the top. The gap is a slit outside and wide inside.",
               question: "What does the wide inner side give the archer?",
               answers: ["Only more daylight", "Room to aim left and right"], correct: 1,
               why: "The archer can step sideways and cover a wide field, while attackers see only a thin slit."),
        Lesson(id: "moat", title: "Water against miners",
               setup: "Attackers often dug under a wall to bring it down. This castle has a wet moat.",
               question: "What happens to the tunnel?",
               answers: ["It floods", "It passes under safely"], correct: 0,
               why: "Water and soaked ground make digging below a moat very dangerous. Moats did more than keep ladders away."),
        Lesson(id: "bastion", title: "No place to hide",
               setup: "Two outworks seen from above, with the enemy at the top. The left one is round, the right one is pointed.",
               question: "Guns on the walls fire along the front. Which shape leaves a safe spot for attackers?",
               answers: ["The round one", "The pointed one"], correct: 0,
               why: "Fire from the sides cannot reach the ground just in front of a curve. The straight faces of a bastion leave no such gap.")
    ]
}

struct SchoolView: View {
    @EnvironmentObject private var store: Store
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text("Predict, then watch what happens.").font(.mason(20)).padding(.bottom, 14)
                ForEach(Array(Lesson.all.enumerated()), id: \.element.id) { i, lesson in
                    NavigationLink(value: Route.lesson(i)) {
                        HStack {
                            Text(lesson.title).font(.mason(21, bold: true)).multilineTextAlignment(.leading)
                            Spacer()
                            Text(store.isDone(lesson) ? "Done" : "Start")
                                .font(.mason(17, bold: true))
                                .foregroundColor(store.isDone(lesson) ? .lime : .ochre)
                        }
                        .frame(minHeight: 62)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .overlay(alignment: .bottom) { Rectangle().fill(Color.lime.opacity(0.25)).frame(height: 1) }
                }
            }
            .foregroundColor(.lime)
            .padding(20)
        }
        .background(Color.night.ignoresSafeArea())
        .navigationTitle("Mason's school")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct LessonView: View {
    let lesson: Lesson
    @EnvironmentObject private var store: Store
    @Environment(\.dismiss) private var dismiss
    @State private var choice: Int?
    @State private var explained = false
    @State private var scene: DemoScene

    init(lesson: Lesson) {
        self.lesson = lesson
        _scene = State(initialValue: DemoScene(lesson.id))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                SpriteView(scene: scene)
                    .aspectRatio(DemoScene.area.width / DemoScene.area.height, contentMode: .fit)
                    .accessibilityLabel("Animated drawing: \(lesson.title)")
                if explained, let choice {
                    Text(choice == lesson.correct ? "You saw it coming" : "Not this time").font(.carved(22))
                    Text(lesson.why).font(.mason(20)).fixedSize(horizontal: false, vertical: true)
                    HStack(spacing: 12) {
                        Button("Watch again") { scene.play() }.buttonStyle(CrenelButton(color: .dusk))
                        Button("Done") { dismiss() }.buttonStyle(CrenelButton(color: .wax))
                    }
                    .padding(.top, 8)
                } else {
                    Text(lesson.setup).font(.mason(19)).fixedSize(horizontal: false, vertical: true)
                    Text(lesson.question).font(.mason(21, bold: true)).fixedSize(horizontal: false, vertical: true)
                    ForEach(lesson.answers.indices, id: \.self) { i in
                        Button(lesson.answers[i]) { choose(i) }
                            .buttonStyle(CrenelButton(color: choice == i ? .wax : .dusk))
                            .disabled(choice != nil)
                    }
                }
            }
            .foregroundColor(.lime)
            .padding(20)
        }
        .background(Color.night.ignoresSafeArea())
        .navigationTitle(lesson.title)
        .navigationBarTitleDisplayMode(.inline)
    }

    private func choose(_ i: Int) {
        choice = i
        scene.play()
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.8) {
            store.finish(lesson)
            withAnimation { explained = true }
        }
    }
}
