import SwiftUI

/// Two things to try with your hands, then the mason's mark.
struct OnboardingView: View {
    @EnvironmentObject private var store: Store
    @State private var page = 0

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Spacer()
                Button("Skip") { store.introSeen = true }.buttonStyle(QuietButton())
            }
            ScrollView(showsIndicators: false) {
                Group {
                    switch page {
                    case 0: CourseStep()
                    case 1: ScaffoldStep()
                    default: MarkStep()
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .scrollDisabled(page == 2) // keeps the drawing pad still
            Button(page == 2 ? "Start building" : "Continue") {
                if page < 2 { withAnimation { page += 1 } } else { store.introSeen = true }
            }
            .buttonStyle(CrenelButton(color: .wax))
        }
        .foregroundColor(.lime)
        .padding(.horizontal, 22)
        .padding(.bottom, 14)
        .background(Color.dusk.ignoresSafeArea())
    }
}

private struct StepText: View {
    let title: String
    let text: String
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title).font(.carved(28))
            Text(text).font(.mason(20)).fixedSize(horizontal: false, vertical: true)
        }
        .padding(.bottom, 26)
    }
}

private struct PracticeStone: View {
    var laid = true
    var color = Color(hex: "E2CDA6")
    var body: some View {
        Rectangle()
            .fill(laid ? color : .clear)
            .overlay(Rectangle().strokeBorder(Color.lime, style: StrokeStyle(lineWidth: 2, dash: laid ? [] : [6, 5])))
            .frame(width: 84, height: 54)
    }
}

/// A small wall: a stone can only go in when the two beneath it are there.
private struct CourseStep: View {
    private let beneath: [Int: [Int]] = [3: [0, 1], 4: [1, 2], 5: [3, 4]]
    @State private var laid: Set<Int> = []
    @State private var note = "Tap the spaces to fill the wall."

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            StepText(title: "Walls grow from the ground", text: "A stone rests on the stones beneath it. It cannot go in before they do.")
            VStack(spacing: 4) {
                ForEach([[5], [3, 4], [0, 1, 2]], id: \.self) { course in
                    HStack(spacing: 4) { ForEach(course, id: \.self) { stone($0) } }
                }
            }
            .frame(maxWidth: .infinity)
            Text(note).font(.mason(19, bold: true)).padding(.top, 22)
        }
    }

    private func stone(_ i: Int) -> some View {
        Button {
            if (beneath[i] ?? []).allSatisfy({ laid.contains($0) }) {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) { _ = laid.insert(i) }
                Sound.shared.set(row: i / 2)
                note = laid.count == 6 ? "Solid. That is the whole rule." : "Good. Keep going."
            } else {
                note = "Not yet. It has nothing to rest on."
                Sound.shared.crack()
            }
        } label: {
            PracticeStone(laid: laid.contains(i))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Stone \(i + 1), \(laid.contains(i) ? "laid" : "empty")")
    }
}

/// The top stone of the pile comes too early, so it waits on the scaffold.
private struct ScaffoldStep: View {
    @State private var step = 0
    private let notes = ["The light stone belongs on top, but its base is missing. Tap it to park it.",
                         "Now the dark stone is free. Tap it to lay it.",
                         "The wall is ready. Tap the light stone to bring it back.",
                         "Done. You have three shelves, so plan ahead."]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            StepText(title: "Use the scaffold", text: "You can take only the top stone of each pile. If it does not fit yet, let it wait.")
            ZStack {
                VStack(spacing: 4) {
                    PracticeStone(laid: false)
                    HStack(spacing: 4) { PracticeStone(); PracticeStone(laid: false) }
                }
                .offset(x: -70, y: -40)
                Rectangle().fill(Color(hex: "6E4B2F")).frame(width: 96, height: 12).offset(x: 108, y: 102)
                PracticeStone(color: Color(hex: "B58B55"))
                    .offset(x: step >= 2 ? -26 : 108, y: step >= 2 ? -11 : -40)
                    .onTapGesture { advance(from: 1) }
                PracticeStone(color: Color(hex: "F6ECD2"))
                    .offset(x: step == 3 ? -70 : 108, y: step == 0 ? -54 : step < 3 ? 68 : -69)
                    .onTapGesture { advance(from: step == 0 ? 0 : 2) }
            }
            .frame(maxWidth: .infinity, minHeight: 230)
            .animation(.spring(response: 0.45, dampingFraction: 0.75), value: step)
            Text(notes[step]).font(.mason(19, bold: true)).fixedSize(horizontal: false, vertical: true).padding(.top, 14)
        }
    }

    private func advance(from expected: Int) {
        guard step == expected, step < 3 else { return }
        step += 1
        if step == 1 { Sound.shared.wood() } else { Sound.shared.set(row: step) }
    }
}

private struct MarkStep: View {
    @EnvironmentObject private var store: Store
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            StepText(title: "Draw your mark", text: "Medieval masons cut a personal sign into their stones. Yours will appear on every fortress you raise.")
            VStack(spacing: 10) {
                MarkPad(strokes: $store.mark, size: 220)
                Button("Clear") { store.mark = [] }.buttonStyle(QuietButton()).disabled(store.mark.isEmpty)
            }
            .frame(maxWidth: .infinity)
        }
    }
}
