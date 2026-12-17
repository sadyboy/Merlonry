import SwiftUI

struct ProfileView: View {
    @EnvironmentObject private var store: Store
    @Environment(\.openURL) private var openURL
    @State private var editingMark = false
    @State private var confirmReset = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                HStack(alignment: .center, spacing: 16) {
                    Button { editingMark = true } label: { MarkView(strokes: store.mark, size: 96) }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Change your mark")
                    VStack(alignment: .leading, spacing: 4) {
                        TextField("", text: $store.name, prompt: Text("Your name").foregroundColor(.lime.opacity(0.75)))
                            .font(.carved(24))
                            .submitLabel(.done)
                            .accessibilityLabel("Your name, optional")
                        Text(store.rank).font(.mason(19))
                        Button("Change mark") { editingMark = true }.buttonStyle(LinkButton())
                    }
                }

                VStack(spacing: 0) {
                    stat("Fortresses raised", "\(store.built) of \(Fort.all.count)")
                    stat("Seals earned", "\(store.totalSeals) of \(Fort.all.count * 6)")
                    stat("Stones laid", "\(store.stones)")
                    stat("Builds with no mistakes", "\(store.perfect)")
                    stat("Lessons finished", "\(store.lessonsDone) of \(Lesson.all.count)")
                }

                Toggle("Sound", isOn: $store.sound).font(.mason(19)).tint(.wax)

                VStack(alignment: .leading, spacing: 4) {
                    Button("Replay the introduction") { store.introSeen = false }.buttonStyle(LinkButton())
                    if let privacy = Links.privacy { Button("Privacy policy") { openURL(privacy) }.buttonStyle(LinkButton()) }
                    if let support = Links.support { Button("Support") { openURL(support) }.buttonStyle(LinkButton()) }
                    Button("Reset progress") { confirmReset = true }.buttonStyle(LinkButton())
                }
            }
            .foregroundColor(.lime)
            .padding(20)
        }
        .background(Color.night.ignoresSafeArea())
        .navigationTitle("Profile")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $editingMark) { MarkSheet().environmentObject(store) }
        .alert("Reset progress?", isPresented: $confirmReset) {
            Button("Cancel", role: .cancel) {}
            Button("Reset", role: .destructive) { store.reset() }
        } message: {
            Text("This erases your fortresses, seals and lessons. It cannot be undone.")
        }
    }

    private func stat(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title).font(.mason(19))
            Spacer()
            Text(value).font(.mason(19, bold: true))
        }
        .padding(.vertical, 11)
        .overlay(alignment: .bottom) { Rectangle().fill(Color.lime.opacity(0.25)).frame(height: 1) }
        .accessibilityElement(children: .combine)
    }
}

struct LinkButton: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.mason(18, bold: true))
            .underline()
            .foregroundColor(.ochre)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
            .opacity(configuration.isPressed ? 0.6 : 1)
    }
}

private struct MarkSheet: View {
    @EnvironmentObject private var store: Store
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        VStack(spacing: 20) {
            Text("Your mark").font(.carved(26))
            MarkPad(strokes: $store.mark, size: 260)
            HStack(spacing: 12) {
                Button("Clear") { store.mark = [] }.buttonStyle(CrenelButton(color: .night))
                Button("Done") { dismiss() }.buttonStyle(CrenelButton(color: .wax))
            }
        }
        .foregroundColor(.lime)
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.dusk.ignoresSafeArea())
        .interactiveDismissDisabled() // a downward stroke must not close the sheet
    }
}
