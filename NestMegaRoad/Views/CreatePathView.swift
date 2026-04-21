import SwiftUI

struct CreatePathView: View {
    @EnvironmentObject private var appViewModel: AppViewModel
    @State private var openStepIndex: Int?
    @State private var stepOffsets: [Int: CGFloat] = [:]

    private var canSave: Bool {
        let titleOk = !appViewModel.pathDraft.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        let stepsOk = appViewModel.pathDraft.steps.contains { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
        guard titleOk, stepsOk else { return false }
        if appViewModel.pathDraft.frequency == .scheduled {
            let days = appViewModel.pathDraft.scheduledWeekdays.filter { (1...7).contains($0) }
            return !days.isEmpty
        }
        return true
    }

    var body: some View {
        GeometryReader { proxy in
            let scale = NestLayoutMetrics.designScale(for: proxy)
            let headerHeight = proxy.safeAreaInsets.top + (118 * scale)

            ZStack(alignment: .top) {
                Color(hex: "EEEEEE").ignoresSafeArea()

                Color(hex: "2D2449")
                    .frame(height: headerHeight)
                    .frame(maxWidth: .infinity, alignment: .top)
                    .ignoresSafeArea(edges: .top)

                VStack(spacing: 0) {
                    header(scale: scale)

                    ScrollView(showsIndicators: false) {
                        VStack(alignment: .leading, spacing: 16 * scale) {
                            pathNameSection(scale: scale)
                            typeSection(scale: scale)
                            descriptionSection(scale: scale)
                            pathStepsSection(scale: scale)
                            frequencySection(scale: scale)
                            frequencyScheduleSection(scale: scale)
                            toggleSection(scale: scale)
                        }
                        .padding(.horizontal, 24 * scale)
                        .padding(.top, 16 * scale)
                        .padding(.bottom, 120 * scale)
                    }
                    .scrollDismissesKeyboard(.interactively)
                }
                .onChange(of: appViewModel.pathDraft.frequency) { newValue in
                    switch newValue {
                    case .weekly:
                        if appViewModel.pathDraft.weeklyWeekday == nil {
                            appViewModel.pathDraft.weeklyWeekday = Calendar.current.component(.weekday, from: .now)
                        }
                    case .scheduled:
                        if appViewModel.pathDraft.scheduledWeekdays.isEmpty {
                            appViewModel.pathDraft.scheduledWeekdays = [2, 3, 4, 5, 6]
                        }
                    case .daily:
                        break
                    }
                }
            }
            .ignoresSafeArea(.keyboard, edges: .bottom)
        }
    }

    private func header(scale: CGFloat) -> some View {
        ZStack {
            Text(appViewModel.pathDraft.editingPathID == nil ? "Create Path" : "Edit Path")
                .font(.system(size: 24 * scale, weight: .bold))
                .foregroundStyle(Color(hex: "FFD700"))

            HStack {
                Button("Cancel") {
                    appViewModel.closePathEditor()
                }
                .font(.system(size: 16 * scale, weight: .medium))
                .foregroundStyle(Color(hex: "FF1466"))
                .buttonStyle(NestPlainButtonStyle())

                Spacer()

                Button("Save") {
                    guard canSave else { return }
                    appViewModel.savePathDraft()
                }
                .font(.system(size: 16 * scale, weight: .medium))
                .foregroundStyle(canSave ? Color(hex: "FF1466") : Color(hex: "FF1466").opacity(0.4))
                .buttonStyle(NestPlainButtonStyle())
            }
        }
        .padding(.horizontal, 24 * scale)
        .frame(maxWidth: .infinity, minHeight: 118 * scale)
    }

    private func pathNameSection(scale: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 8 * scale) {
            title("Path Name *", scale: scale)

            RoundedRectangle(cornerRadius: 40 * scale, style: .continuous)
                .fill(.white)
                .shadow(color: Color(hex: "2D2449").opacity(0.25), radius: 4 * scale)
                .frame(height: 36 * scale)
                .overlay(
                    HStack {
                        TextField("Enter path name", text: $appViewModel.pathDraft.title)
                            .font(.system(size: 12 * scale, weight: .medium))
                            .textInputAutocapitalization(.words)
                            .submitLabel(.done)
                            .onSubmit { NestKeyboard.dismiss() }
                            .foregroundStyle(Color(hex: "2D2449"))

                        if !appViewModel.pathDraft.title.isEmpty {
                            Button {
                                appViewModel.pathDraft.title = ""
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .font(.system(size: 17 * scale))
                                    .foregroundStyle(Color(hex: "8E8E93"))
                            }
                            .buttonStyle(NestPlainButtonStyle())
                        }
                    }
                    .padding(.horizontal, 12 * scale)
                )

            Text("\(appViewModel.pathDraft.title.count)/40 Characters")
                .font(.system(size: 12 * scale))
                .foregroundStyle(Color(hex: "6B6B80"))
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
    }

    private func typeSection(scale: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 12 * scale) {
            title("Type", scale: scale)

            HStack(spacing: 9 * scale) {
                ForEach(PathType.allCases, id: \.self) { type in
                    typeCard(type, scale: scale)
                }
            }
            .frame(maxWidth: .infinity, alignment: .center)
        }
    }

    private func typeCard(_ type: PathType, scale: CGFloat) -> some View {
        let selected = appViewModel.pathDraft.type == type
        let assetName: String
        switch type {
        case .walk:
            assetName = "Capa_1_1"
        case .ritual:
            assetName = "Frame"
        case .habit:
            assetName = type.assetName
        }

        return Button {
            appViewModel.pathDraft.type = type
        } label: {
            VStack(spacing: 8 * scale) {
                Image(assetName)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 32 * scale, height: 32 * scale)

                Text(type.rawValue)
                    .font(.system(size: 13 * scale, weight: .medium))
                    .foregroundStyle(Color(hex: "2D2449"))
            }
            .frame(width: 108 * scale, height: 88 * scale)
            .background(
                RoundedRectangle(cornerRadius: 16 * scale, style: .continuous)
                    .fill(selected ? Color(hex: "FFD700").opacity(0.2) : Color(hex: "F0F0F4"))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16 * scale, style: .continuous)
                            .stroke(selected ? Color(hex: "FF1466") : .clear, lineWidth: 0.5 * scale)
                    )
            )
        }
        .buttonStyle(NestPlainButtonStyle())
    }

    private func descriptionSection(scale: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 8 * scale) {
            title("Description", scale: scale)

            RoundedRectangle(cornerRadius: 10 * scale, style: .continuous)
                .fill(.white)
                .shadow(color: Color(hex: "2D2449").opacity(0.25), radius: 4 * scale)
                .frame(height: 64 * scale)
                .overlay(
                    TextField("Brief Description Of This Path", text: $appViewModel.pathDraft.description)
                        .font(.system(size: 12 * scale))
                        .foregroundStyle(Color(hex: "2D2449"))
                        .submitLabel(.done)
                        .onSubmit { NestKeyboard.dismiss() }
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                        .padding(12 * scale)
                )

            Text("\(appViewModel.pathDraft.description.count)/120 Characters")
                .font(.system(size: 12 * scale))
                .foregroundStyle(Color(hex: "6B6B80"))
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
    }

    private func pathStepsSection(scale: CGFloat) -> some View {
        GeometryReader { proxy in
            let panelWidth = proxy.size.width

            VStack(alignment: .leading, spacing: 12 * scale) {
                title("Path Steps", scale: scale)

                ForEach(Array(appViewModel.pathDraft.steps.indices), id: \.self) { index in
                    swipeableStep(index: index, scale: scale, panelWidth: panelWidth)
                }

                Button {
                    guard appViewModel.pathDraft.steps.count < 7 else { return }
                    appViewModel.pathDraft.steps.append("")
                } label: {
                    RoundedRectangle(cornerRadius: 12 * scale, style: .continuous)
                        .fill(.white)
                        .shadow(color: Color(hex: "2D2449").opacity(0.25), radius: 4 * scale)
                        .frame(width: panelWidth, height: 56 * scale)
                        .overlay(
                            Text("+ Add Step (\(appViewModel.pathDraft.steps.count)/7)")
                                .font(.system(size: 15 * scale, weight: .medium))
                                .foregroundStyle(Color(hex: "FF1466"))
                        )
                }
                .buttonStyle(NestPlainButtonStyle())
            }
        }
        .frame(height: 24 * scale + CGFloat(appViewModel.pathDraft.steps.count) * (56 * scale + 12 * scale) + 56 * scale)
    }

    private func stepField(index: Int, width: CGFloat, scale: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: 12 * scale, style: .continuous)
            .fill(.white)
            .shadow(color: Color(hex: "2D2449").opacity(0.25), radius: 4 * scale)
            .frame(width: width, height: 56 * scale)
            .overlay(
                HStack(spacing: 8 * scale) {
                    Circle()
                        .fill(Color(hex: "FFD700"))
                        .frame(width: 28 * scale, height: 28 * scale)
                        .overlay(
                            Text("\(index + 1)")
                                .font(.system(size: 12 * scale, weight: .semibold))
                                .foregroundStyle(Color(hex: "2D2449"))
                        )

                    TextField("Enter Step Details", text: stepBinding(for: index))
                    .font(.system(size: 15 * scale))
                    .submitLabel(.done)
                    .onSubmit { NestKeyboard.dismiss() }
                    .foregroundStyle(Color(hex: "6B6B80"))

                    Spacer()
                }
                .padding(.horizontal, 12 * scale)
            )
    }

    private func swipeableStep(index: Int, scale: CGFloat, panelWidth: CGFloat) -> some View {
        let deleteWidth = 56 * scale
        let gap = 12 * scale
        let collapseDistance = max(deleteWidth + gap, 1)
        let offset = stepOffsets[index] ?? 0
        let progress = min(1, max(0, -offset / collapseDistance))
        let safePanel = max(panelWidth, 1)
        let rawStepWidth = safePanel - (collapseDistance * progress)
        let currentWidth = min(safePanel, max(1, rawStepWidth))

        return HStack(spacing: gap) {
            stepField(index: index, width: currentWidth, scale: scale)
                .frame(width: currentWidth, height: 56 * scale)
                .clipped()
                .gesture(
                    DragGesture(minimumDistance: 8)
                        .onChanged { value in
                            if openStepIndex != index {
                                closeAllSteps(except: index)
                            }

                            let base = openStepIndex == index ? -collapseDistance : 0
                            let proposed = base + value.translation.width
                            stepOffsets[index] = min(0, max(-collapseDistance, proposed))
                        }
                        .onEnded { value in
                            let base = openStepIndex == index ? -collapseDistance : 0
                            let final = base + value.translation.width
                            let shouldOpen = final < -(collapseDistance * 0.45)

                            withAnimation(.spring(response: 0.25, dampingFraction: 0.9)) {
                                openStepIndex = shouldOpen ? index : nil
                                stepOffsets[index] = shouldOpen ? -collapseDistance : 0
                            }
                        }
                )

            Button {
                guard appViewModel.pathDraft.steps.indices.contains(index) else { return }
                appViewModel.pathDraft.steps.remove(at: index)
                reindexStepOffsets(afterRemoving: index)
            } label: {
                RoundedRectangle(cornerRadius: 12 * scale, style: .continuous)
                    .fill(.white)
                    .shadow(color: Color(hex: "2D2449").opacity(0.25), radius: 4 * scale)
                    .frame(width: deleteWidth, height: 56 * scale)
                    .overlay(
                        Image(systemName: "xmark")
                            .font(.system(size: 16 * scale, weight: .medium))
                            .foregroundStyle(Color(hex: "FF3B5C"))
                    )
            }
            .buttonStyle(NestPlainButtonStyle())
            .opacity(progress)
            .allowsHitTesting(progress > 0.95 && appViewModel.pathDraft.steps.count > 1)
        }
        .frame(width: panelWidth, height: 56 * scale, alignment: .leading)
        .animation(.spring(response: 0.25, dampingFraction: 0.9), value: offset)
    }

    private func frequencySection(scale: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 12 * scale) {
            title("Frequency", scale: scale)

            HStack(spacing: 12 * scale) {
                ForEach(Frequency.allCases, id: \.self) { frequency in
                    frequencyChip(frequency, width: chipWidth(for: frequency), scale: scale)
                }
            }
        }
    }

    private func chipWidth(for frequency: Frequency) -> CGFloat {
        switch frequency {
        case .daily: return 59
        case .weekly: return 72
        case .scheduled: return 91
        }
    }

    private func frequencyChip(_ value: Frequency, width: CGFloat, scale: CGFloat) -> some View {
        let selected = appViewModel.pathDraft.frequency == value

        return Button {
            appViewModel.pathDraft.frequency = value
        } label: {
            Text(value.rawValue)
                .font(.system(size: 13 * scale))
                .foregroundStyle(selected ? .white : Color(hex: "6B6B80"))
                .frame(width: width * scale, height: 32 * scale)
                .background(
                    Capsule().fill(selected ? Color(hex: "FF1466") : Color(hex: "F0F0F4"))
                )
        }
        .buttonStyle(NestPlainButtonStyle())
    }

    @ViewBuilder
    private func frequencyScheduleSection(scale: CGFloat) -> some View {
        switch appViewModel.pathDraft.frequency {
        case .weekly:
            weekdaySchedulePicker(isMultiSelect: false, scale: scale)
        case .scheduled:
            weekdaySchedulePicker(isMultiSelect: true, scale: scale)
        case .daily:
            EmptyView()
        }
    }

    private func weekdaySchedulePicker(isMultiSelect: Bool, scale: CGFloat) -> some View {
        let calendar = Calendar.current
        let symbols = calendar.shortWeekdaySymbols

        return VStack(alignment: .leading, spacing: 10 * scale) {
            Text(isMultiSelect ? "Repeat on" : "Day of week")
                .font(.system(size: 14 * scale, weight: .semibold))
                .foregroundStyle(Color(hex: "6B6B80"))

            HStack(spacing: 6 * scale) {
                ForEach(1...7, id: \.self) { weekday in
                    let label = (weekday - 1 < symbols.count) ? symbols[weekday - 1] : "?"
                    let selected = isMultiSelect
                        ? appViewModel.pathDraft.scheduledWeekdays.contains(weekday)
                        : (appViewModel.pathDraft.weeklyWeekday ?? calendar.component(.weekday, from: .now)) == weekday

                    Button {
                        if isMultiSelect {
                            var days = appViewModel.pathDraft.scheduledWeekdays
                            if let index = days.firstIndex(of: weekday) {
                                days.remove(at: index)
                            } else {
                                days.append(weekday)
                                days.sort()
                            }
                            appViewModel.pathDraft.scheduledWeekdays = days
                        } else {
                            appViewModel.pathDraft.weeklyWeekday = weekday
                        }
                    } label: {
                        Text(label)
                            .font(.system(size: 11 * scale, weight: .semibold))
                            .foregroundStyle(selected ? .white : Color(hex: "2D2449"))
                            .frame(width: 40 * scale, height: 36 * scale)
                            .background(
                                RoundedRectangle(cornerRadius: 10 * scale, style: .continuous)
                                    .fill(selected ? Color(hex: "FF1466") : Color(hex: "F0F0F4"))
                            )
                    }
                    .buttonStyle(NestPlainButtonStyle())
                }
            }
        }
    }

    private func toggleSection(scale: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: 12 * scale, style: .continuous)
            .fill(.white)
            .shadow(color: Color(hex: "2D2449").opacity(0.25), radius: 4 * scale)
            .frame(height: 68 * scale)
            .overlay(
                HStack {
                    VStack(alignment: .leading, spacing: 2 * scale) {
                        Text("Show On Today Screen")
                            .font(.system(size: 15 * scale, weight: .medium))
                            .foregroundStyle(Color(hex: "2D2449"))
                        Text("Display This Path As Your Active Journey")
                            .font(.system(size: 12 * scale))
                            .foregroundStyle(Color(hex: "6B6B80"))
                    }

                    Spacer()

                    Toggle(
                        "",
                        isOn: Binding(
                            get: { appViewModel.pathDraft.showOnToday },
                            set: { newValue in
                                NestButtonSound.playTap()
                                appViewModel.pathDraft.showOnToday = newValue
                            }
                        )
                    )
                    .labelsHidden()
                    .tint(Color(hex: "FFD700"))
                }
                .padding(.horizontal, 12 * scale)
            )
    }

    private func title(_ text: String, scale: CGFloat) -> some View {
        Text(text)
            .font(.system(size: 20 * scale, weight: .semibold))
            .foregroundStyle(Color(hex: "2D2449"))
    }

    private func closeAllSteps(except index: Int? = nil) {
        for key in stepOffsets.keys where key != index {
            stepOffsets[key] = 0
        }
        if openStepIndex != index {
            openStepIndex = index == nil ? nil : openStepIndex
        }
    }

    private func reindexStepOffsets(afterRemoving removedIndex: Int) {
        var newOffsets: [Int: CGFloat] = [:]

        for (key, value) in stepOffsets {
            if key < removedIndex {
                newOffsets[key] = value
            } else if key > removedIndex {
                newOffsets[key - 1] = value
            }
        }

        stepOffsets = newOffsets

        if openStepIndex == removedIndex {
            openStepIndex = nil
        } else if let openStepIndex, openStepIndex > removedIndex {
            self.openStepIndex = openStepIndex - 1
        }
    }

    private func stepBinding(for index: Int) -> Binding<String> {
        Binding(
            get: {
                guard appViewModel.pathDraft.steps.indices.contains(index) else { return "" }
                return appViewModel.pathDraft.steps[index]
            },
            set: { newValue in
                guard appViewModel.pathDraft.steps.indices.contains(index) else { return }
                appViewModel.pathDraft.steps[index] = newValue
            }
        )
    }
}
