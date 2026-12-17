import SwiftUI

extension Color {
    init(hex: String) { self.init(uiColor: UIColor(hex: hex)) }
    static let dusk = Color(hex: "2F7F86")
    static let night = Color(hex: "1C2B4A")
    static let lime = Color(hex: "F4E7CC")
    static let wax = Color(hex: "B93424")
    static let ochre = Color(hex: "F2B632")
}

extension Font {
    /// Letters like a carved inscription, for names and titles.
    static func carved(_ size: CGFloat) -> Font { .custom("Copperplate-Bold", size: size, relativeTo: .title) }
    static func mason(_ size: CGFloat, bold: Bool = false) -> Font {
        .custom(bold ? "Optima-Bold" : "Optima-Regular", size: size, relativeTo: .body)
    }
}

/// A block with merlons along its top edge.
struct Battlement: Shape {
    var merlon: CGFloat = 13
    var rise: CGFloat = 7

    func path(in rect: CGRect) -> Path {
        var count = max(3, Int(rect.width / merlon))
        if count % 2 == 0 { count += 1 }
        let step = rect.width / CGFloat(count)
        var path = Path(CGRect(x: rect.minX, y: rect.minY + rise, width: rect.width, height: rect.height - rise))
        for i in stride(from: 0, to: count, by: 2) {
            path.addRect(CGRect(x: rect.minX + CGFloat(i) * step, y: rect.minY, width: step, height: rise + 0.5))
        }
        return path
    }
}

struct CrenelButton: ButtonStyle {
    var color: Color
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.mason(19, bold: true))
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .foregroundColor(.white)
            .padding(.top, 7)
            .padding(.horizontal, 12)
            .frame(maxWidth: .infinity, minHeight: 56)
            .background(Battlement().fill(color))
            .contentShape(Rectangle())
            .offset(y: configuration.isPressed ? 3 : 0)
    }
}

struct QuietButton: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled
    var color: Color
    init(color: Color = .lime) { self.color = color }
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.mason(17, bold: true))
            .foregroundColor(color)
            .padding(.horizontal, 8)
            .frame(minWidth: 44, minHeight: 44)
            .contentShape(Rectangle())
            .opacity(isEnabled ? (configuration.isPressed ? 0.6 : 1) : 0.4)
    }
}

/// Wax seals. A cracked seal is drawn as an empty ring, so it does not rely on colour.
struct SealRow: View {
    let count: Int
    let size: CGFloat
    var empty: Color = .gray
    var body: some View {
        HStack(spacing: size * 0.2) {
            ForEach(0..<3, id: \.self) { i in
                ZStack {
                    if i < count {
                        Circle().fill(Color.wax)
                        Image(systemName: "building.columns.fill").font(.system(size: size * 0.42)).foregroundColor(.lime)
                    } else {
                        Circle().strokeBorder(empty, lineWidth: 2)
                    }
                }
                .frame(width: size, height: size)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(count) of 3 seals")
    }
}

// MARK: - Mason's mark

/// Strokes run between the points of a 3 x 3 grid, numbered 0 to 8 from the top left.
struct MarkShape: Shape {
    let strokes: [[Int]]
    static func point(_ i: Int, in rect: CGRect) -> CGPoint {
        CGPoint(x: rect.minX + rect.width * (0.18 + 0.32 * CGFloat(i % 3)),
                y: rect.minY + rect.height * (0.18 + 0.32 * CGFloat(i / 3)))
    }
    func path(in rect: CGRect) -> Path {
        var path = Path()
        for stroke in strokes { path.addLines(stroke.map { Self.point($0, in: rect) }) }
        return path
    }
}

struct MarkView: View {
    let strokes: [[Int]]
    let size: CGFloat
    var body: some View {
        ZStack {
            Rectangle().fill(Color.lime)
            MarkShape(strokes: strokes.isEmpty ? [[6, 0, 4, 2, 8]] : strokes)
                .stroke(Color.night, style: StrokeStyle(lineWidth: size * 0.07, lineCap: .round, lineJoin: .round))
        }
        .frame(width: size, height: size)
    }
}

/// Draw by dragging from point to point.
struct MarkPad: View {
    @Binding var strokes: [[Int]]
    @State private var current: [Int] = []
    @State private var finger: CGPoint?
    let size: CGFloat

    init(strokes: Binding<[[Int]]>, size: CGFloat) {
        _strokes = strokes
        self.size = size
    }

    var body: some View {
        let rect = CGRect(x: 0, y: 0, width: size, height: size)
        ZStack {
            Rectangle().fill(Color.lime)
            MarkShape(strokes: strokes + [current])
                .stroke(Color.night, style: StrokeStyle(lineWidth: 9, lineCap: .round, lineJoin: .round))
            if let last = current.last, let finger {
                Path { path in
                    path.move(to: MarkShape.point(last, in: rect))
                    path.addLine(to: finger)
                }
                .stroke(Color.night.opacity(0.35), style: StrokeStyle(lineWidth: 9, lineCap: .round))
            }
            ForEach(0..<9, id: \.self) { i in
                Circle().fill(Color.wax).frame(width: 14, height: 14).position(MarkShape.point(i, in: rect))
            }
        }
        .frame(width: size, height: size)
        .contentShape(Rectangle())
        .gesture(DragGesture(minimumDistance: 0)
            .onChanged { drag in
                finger = drag.location
                for i in 0..<9 where i != current.last {
                    let point = MarkShape.point(i, in: rect)
                    if hypot(point.x - drag.location.x, point.y - drag.location.y) < size * 0.12 { current.append(i) }
                }
            }
            .onEnded { _ in
                if current.count > 1 { strokes = Array((strokes + [current]).suffix(4)) }
                current = []
                finger = nil
            })
        .accessibilityLabel("Drawing pad for your mason's mark")
    }
}
