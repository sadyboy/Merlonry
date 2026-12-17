import SwiftUI

/// Home: one long ridge. Fortresses you have raised stand in colour, the rest are shadows.
struct RidgeView: View {
    @EnvironmentObject private var store: Store
    @State private var path: [Route] = []

    var body: some View {
        NavigationStack(path: $path) {
            GeometryReader { area in
                ZStack(alignment: .top) {
                    ridge(area.size)
                    header.padding(.horizontal, 18).padding(.top, 6)
                }
            }
            .background(
                ZStack(alignment: .bottom) {
                    Color.dusk
                    Color.night.frame(height: 120) // runs on below the home indicator
                }
                .ignoresSafeArea()
            )
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: Route.self) { route in
                switch route {
                case .build(let index, let fine): BuildView(index: index, fine: fine, path: $path).id(route)
                case .school: SchoolView()
                case .lesson(let index): LessonView(lesson: Lesson.all[index]).id(route)
                case .profile: ProfileView()
                }
            }
        }
        .tint(.lime)
    }

    private var header: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Merlonry").font(.carved(30)).lineLimit(1).minimumScaleFactor(0.7)
                Text("\(store.built) of \(Fort.all.count) raised").font(.mason(18))
            }
            Spacer()
            NavigationLink(value: Route.school) { Text("School").underline() }.buttonStyle(QuietButton())
            NavigationLink(value: Route.profile) { MarkView(strokes: store.mark, size: 46) }
                .accessibilityLabel("Profile")
        }
        .foregroundColor(.lime)
    }

    private func ridge(_ size: CGSize) -> some View {
        let width = min(size.width * 0.8, 340)
        return ScrollViewReader { reader in
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 0) {
                    ForEach(Array(Fort.all.enumerated()), id: \.element.id) { i, fort in
                        stop(i, fort, width: width, height: size.height).id(i)
                    }
                }
                .padding(.horizontal, (size.width - width) / 2)
                .background(alignment: .bottom) { Color.night.frame(height: size.height * 0.43) }
            }
            .onAppear { reader.scrollTo(min(store.built, Fort.all.count - 1), anchor: .center) }
            .onChange(of: store.built) { built in
                reader.scrollTo(min(built, Fort.all.count - 1), anchor: .center)
            }
        }
    }

    private func stop(_ i: Int, _ fort: Fort, width: CGFloat, height: CGFloat) -> some View {
        let open = store.isOpen(i), built = store.isBuilt(fort)
        let side = min(width, height * 0.46)
        let ground = height * 0.55
        // Forts end at different heights in their pictures, so each is lowered onto the ridge.
        let base = CGFloat(fort.cut[1] + fort.cut[3]) / 360 * side
        let picture = Image(uiImage: Painter.picture(fort, ["fort"]))
        return ZStack(alignment: .top) {
            Group {
                if built { picture.resizable() }
                else { picture.renderingMode(.template).resizable().foregroundColor(.night).opacity(open ? 0.6 : 0.28) }
            }
            .frame(width: side, height: side)
            .offset(y: ground - base + 6)
            .accessibilityHidden(true)

            Hill().fill(Color.night).frame(width: width + 1, height: height - ground + 14).offset(y: ground - 14)

            VStack(spacing: 6) {
                Text(open ? fort.name : "Not yet surveyed")
                    .font(.carved(20)).multilineTextAlignment(.center).lineLimit(2).minimumScaleFactor(0.8)
                Text(open ? fort.place : "Raise the one before it").font(.mason(17)).multilineTextAlignment(.center)
                if open {
                    Button(built ? "Rough cut" : "Raise it") { path = [.build(i, false)] }
                        .buttonStyle(CrenelButton(color: .wax))
                        .padding(.top, 6)
                    if built {
                        Button("Fine cut") { path = [.build(i, true)] }.buttonStyle(CrenelButton(color: .dusk))
                        HStack(spacing: 22) {
                            SealRow(count: store.seals(fort, fine: false), size: 20)
                            SealRow(count: store.seals(fort, fine: true), size: 20)
                        }
                        .padding(.top, 4)
                    }
                }
            }
            .foregroundColor(.lime)
            .padding(.horizontal, 26)
            .frame(width: width)
            .offset(y: ground + 26)
        }
        .frame(width: width, height: height, alignment: .top)
    }
}

/// Both ends sit at the same height, so neighbouring hills join into one ridge.
struct Hill: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY + 24))
        path.addQuadCurve(to: CGPoint(x: rect.midX, y: rect.minY + 14), control: CGPoint(x: rect.width * 0.25, y: rect.minY + 14))
        path.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.minY + 24), control: CGPoint(x: rect.width * 0.75, y: rect.minY + 14))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}
