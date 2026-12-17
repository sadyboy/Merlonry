import SwiftUI

@main
struct MerlonryApp: App {
    var body: some Scene {
        WindowGroup { 
            RootView()
                .environmentObject(Store.shared)
                .preferredColorScheme(.dark)
                .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        }
    }
}

enum Route: Hashable {
    case build(Int, Bool)
    case school
    case lesson(Int)
    case profile
}

struct RootView: View {
    @EnvironmentObject private var store: Store
    @State private var splash = true

    var body: some View {
        ZStack {
            if splash {
                SplashView { withAnimation(.easeInOut(duration: 0.4)) { splash = false } }
            } else if !store.introSeen {
                OnboardingView()
            } else {
                RidgeView()
            }
        }
        .animation(.easeInOut(duration: 0.4), value: store.introSeen)
    }
}

/// Stones drop into a wall, course by course.
struct SplashView: View {
    let done: () -> Void
    @Environment(\.accessibilityReduceMotion) private var still
    @State private var fallen = false
    @State private var left = false

    init(done: @escaping () -> Void) { self.done = done }

    var body: some View {
        GeometryReader { area in
            ZStack(alignment: .bottom) {
                Color.dusk
                VStack(spacing: 10) {
                    Text("Merlonry").font(.carved(50)).lineLimit(1).minimumScaleFactor(0.6)
                    Text("Raise it stone by stone").font(.mason(20))
                }
                .foregroundColor(.lime)
                .padding(.horizontal, 20)
                .frame(maxHeight: .infinity)
                .offset(y: -area.size.height * 0.18)
                .opacity(fallen ? 1 : 0)
                .animation(.easeOut(duration: 0.5).delay(still ? 0 : 0.8), value: fallen)

                VStack(spacing: 2) {
                    ForEach(0..<6, id: \.self) { row in
                        HStack(spacing: row == 0 ? 26 : 2) {
                            ForEach(0..<6, id: \.self) { i in block(row, i, area.size) }
                        }
                        .offset(x: row % 2 == 0 ? 0 : area.size.width / 10)
                        .frame(width: area.size.width)
                    }
                }
            }
            .clipped()
        }
        .ignoresSafeArea()
        .contentShape(Rectangle())
        .onTapGesture { leave() }
        .onAppear {
            fallen = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.3) { leave() }
        }
        .accessibilityElement(children: .combine)
    }

    /// Row 0 is the battlement, so it falls last.
    private func block(_ row: Int, _ i: Int, _ size: CGSize) -> some View {
        let width = row == 0 ? size.width / 6 - 20 : size.width / 5
        let wait = Double(5 - row) * 0.13 + Double((i * 5) % 6) * 0.03
        return Rectangle()
            .fill(shade(row, i))
            .frame(width: width, height: 46)
            .offset(y: fallen || still ? 0 : -size.height)
            .animation(.easeIn(duration: 0.35).delay(wait), value: fallen)
    }

    private func shade(_ row: Int, _ i: Int) -> Color {
        [Color(hex: "E2CDA6"), Color(hex: "D3BB8F"), Color(hex: "EAD9B6")][(row * 2 + i) % 3]
    }

    private func leave() {
        guard !left else { return }
        left = true
        done()
    }
}
