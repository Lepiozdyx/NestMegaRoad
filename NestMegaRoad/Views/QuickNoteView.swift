import SwiftUI

struct QuickNoteView: View {
    @EnvironmentObject private var appViewModel: AppViewModel

    private var canSave: Bool {
        !appViewModel.quickNoteDraft.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private var parsedTags: [String] {
        let tags = appViewModel.quickNoteDraft.tags
            .split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
            .map { String($0) }
        return Array(tags[..<Swift.min(tags.count, 5)])
    }

    private var tagInputPlaceholder: String {
        parsedTags.isEmpty ? "Ideas, Feelings, Thoughts..." : "Add tag..."
    }

    var body: some View {
        GeometryReader { proxy in
            let scale = NestLayoutMetrics.designScale(for: proxy)
            let headerHeight = proxy.safeAreaInsets.top + (118 * scale)

            ZStack(alignment: .top) {
                Color.white.ignoresSafeArea()

                Color(hex: "2D2449")
                    .frame(height: headerHeight)
                    .frame(maxWidth: .infinity, alignment: .top)
                    .ignoresSafeArea(edges: .top)

                VStack(spacing: 0) {
                    header(scale: scale)

                    ScrollView(showsIndicators: false) {
                        VStack(alignment: .leading, spacing: 16 * scale) {
                            noteSection(scale: scale)
                            attachSection(scale: scale)
                            tagsSection(scale: scale)
                        }
                        .padding(.horizontal, 24 * scale)
                        .padding(.top, 16 * scale)
                        .padding(.bottom, 120 * scale)
                    }
                    .scrollDismissesKeyboard(.interactively)
                }
            }
            .ignoresSafeArea(.keyboard, edges: .bottom)
        }
    }

    private func header(scale: CGFloat) -> some View {
        ZStack {
            Text("Quick Note")
                .font(.system(size: 24 * scale, weight: .bold))
                .foregroundStyle(Color(hex: "FFD700"))

            HStack {
                Button("Cancel") {
                    appViewModel.closeQuickNote()
                }
                    .font(.system(size: 16 * scale, weight: .medium))
                    .foregroundStyle(Color(hex: "FF1466"))
                    .buttonStyle(NestPlainButtonStyle())

                Spacer()

                Button("Save") {
                    guard canSave else { return }
                    appViewModel.saveQuickNote()
                }
                .font(.system(size: 16 * scale, weight: .medium))
                .foregroundStyle(canSave ? Color(hex: "FF1466") : Color(hex: "6B6B80").opacity(0.4))
                .buttonStyle(NestPlainButtonStyle())
            }
        }
        .padding(.horizontal, 24 * scale)
        .frame(maxWidth: .infinity, minHeight: 118 * scale)
    }

    private func noteSection(scale: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 8 * scale) {
            sectionTitle("Note", scale: scale)

            RoundedRectangle(cornerRadius: 10 * scale, style: .continuous)
                .fill(.white)
                .shadow(color: Color(hex: "2D2449").opacity(0.25), radius: 4 * scale)
                .frame(height: 64 * scale)
                .overlay(
                    TextField("What's On Your Mind", text: $appViewModel.quickNoteDraft.text)
                        .font(.system(size: 12 * scale, weight: .regular))
                        .foregroundStyle(Color(hex: "2D2449"))
                        .submitLabel(.done)
                        .onSubmit { NestKeyboard.dismiss() }
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                        .padding(.horizontal, 12 * scale)
                        .padding(.top, 12 * scale)
                )

            Text("\(appViewModel.quickNoteDraft.text.count)/240 Characters")
                .font(.system(size: 12 * scale))
                .foregroundStyle(Color(hex: "6B6B80"))
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
    }

    private func attachSection(scale: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 12 * scale) {
            sectionTitle("Attach To Path", scale: scale)

            HStack(spacing: 12 * scale) {
                pathChip(.none, width: 76, scale: scale)
                pathChip(.current, width: 100, scale: scale)
                pathChip(.last, width: 83, scale: scale)
            }
        }
    }

    private func pathChip(_ option: QuickNotePathOption, width: CGFloat, scale: CGFloat) -> some View {
        let selected = appViewModel.quickNoteDraft.context == option

        return Button {
            appViewModel.quickNoteDraft.context = option
        } label: {
            Text(option.rawValue)
                .font(.system(size: 13 * scale, weight: .regular))
                .foregroundStyle(selected ? .white : Color(hex: "6B6B80"))
                .frame(width: width * scale, height: 32 * scale)
                .background(
                    Capsule(style: .continuous)
                        .fill(selected ? Color(hex: "FF1466") : Color(hex: "F0F0F4"))
                )
        }
        .buttonStyle(NestPlainButtonStyle())
    }

    private func tagsSection(scale: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 8 * scale) {
            sectionTitle("Tags", scale: scale)

            RoundedRectangle(cornerRadius: 40 * scale, style: .continuous)
                .fill(.white)
                .shadow(color: Color(hex: "2D2449").opacity(0.25), radius: 4 * scale)
                .frame(minHeight: 36 * scale)
                .overlay(
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6 * scale) {
                            ForEach(parsedTags, id: \.self) { tag in
                                tagChip(tag, scale: scale) {
                                    removeTag(tag)
                                }
                            }

                            if parsedTags.count < 5 {
                                TextField(tagInputPlaceholder, text: $appViewModel.quickNoteDraft.tags)
                                    .font(.system(size: 12 * scale, weight: .regular))
                                    .foregroundStyle(Color(hex: "6B6B80"))
                                    .submitLabel(.done)
                                    .onSubmit { NestKeyboard.dismiss() }
                                    .frame(minWidth: 150 * scale, minHeight: 18 * scale)
                            } else {
                                Text("5/5 tags")
                                    .font(.system(size: 12 * scale, weight: .regular))
                                    .foregroundStyle(Color(hex: "6B6B80"))
                                    .frame(minHeight: 18 * scale)
                            }
                        }
                        .padding(.horizontal, 12 * scale)
                        .padding(.vertical, 9 * scale)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                )

            Text("Comma Separated, Up To 5 Tags")
                .font(.system(size: 12 * scale))
                .foregroundStyle(Color(hex: "6B6B80"))
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
    }

    private func removeTag(_ tag: String) {
        let updatedTags = parsedTags.filter { $0 != tag }
        appViewModel.quickNoteDraft.tags = updatedTags.joined(separator: ", ")
    }

    private func tagChip(_ text: String, scale: CGFloat, onRemove: @escaping () -> Void) -> some View {
        Button(action: onRemove) {
            ZStack(alignment: .topTrailing) {
                Text(text)
                    .font(.system(size: 8 * scale, weight: .regular))
                    .foregroundStyle(Color(hex: "6B6B80"))
                    .padding(.horizontal, 8 * scale)
                    .frame(height: 18 * scale)
                    .background(
                        Capsule(style: .continuous)
                            .fill(Color(hex: "F0F0F4"))
                    )

                Circle()
                    .fill(Color(hex: "FF1466"))
                    .frame(width: 7 * scale, height: 7 * scale)
                    .overlay(
                        Image(systemName: "xmark")
                            .font(.system(size: 3.5 * scale, weight: .bold))
                            .foregroundStyle(.white)
                    )
                    .offset(x: 2 * scale, y: -3 * scale)
            }
        }
        .buttonStyle(NestPlainButtonStyle())
    }

    private func sectionTitle(_ text: String, scale: CGFloat) -> some View {
        Text(text)
            .font(.system(size: 20 * scale, weight: .semibold))
            .foregroundStyle(Color(hex: "2D2449"))
    }
}

#Preview {
    QuickNoteView()
        .environmentObject(AppViewModel())
}
