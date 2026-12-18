// Architecture: EventDrivenState
// Layer: Presentation

import SwiftUI

struct EZNTimeSlot: Hashable, Identifiable {
    let eznWeekday: Int
    let eznHour: Int
    let eznMinute: Int
    var id: String { "\(eznWeekday)-\(eznHour)-\(eznMinute)" }
    var eznText: String {
        let eznNames = ["周日", "周一", "周二", "周三", "周四", "周五", "周六"]
        return "\(eznNames[eznWeekday]) \(String(format: "%02d:%02d", eznHour, eznMinute))"
    }
}

struct EZNClassSelectionScreen: View {
    let eznCourseCode: String
    @EnvironmentObject private var eznStore: EZNWorkspaceStore
    @Environment(\.dismiss) private var eznDismiss

    @State private var eznFrequency = 2
    @State private var eznTimes: [EZNTimeSlot] = []
    @State private var eznWishSelection: Set<String> = []
    @State private var eznShowFrequency = false
    @State private var eznShowTimeFilter = false
    @State private var eznShowDatePicker = false
    @State private var eznDateClassroom: EZNRecord?
    @State private var eznSelectedStart: Date?
    @State private var eznNotice: String?
    @State private var eznSubmitting = false

    private var eznCourse: EZNRecord? { eznStore.eznRecord(.course, eznCourseCode) ?? eznStore.eznAll(.course).first }
    private var eznWishOptions: [(String, String, Int)] {
        [("WISH-A", "周二 18:30", 3), ("WISH-B", "周四 19:00", 5), ("WISH-C", "周六 10:00", 1), ("WISH-D", "周日 16:30", 0)]
    }
    private var eznExistingClasses: [EZNRecord] {
        eznStore.eznUpcomingClassrooms
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 14) {
                    eznCourseHeader
                    eznFilterSection
                    eznExistingSection
                    eznWishSection
                    NavigationLink(value: EZNAppRoute.eznWishClass(eznCourseCode)) {
                        HStack(spacing: 8) {
                            Image(systemName: "lightbulb.fill").foregroundStyle(EZNTheme.warning)
                            Text("没有合适排期？先记录偏好，后续优先匹配")
                                .font(.system(size: 12))
                                .foregroundStyle(EZNTheme.textPrimary)
                            Spacer()
                            Text("填写").font(.system(size: 12, weight: .semibold)).foregroundStyle(EZNTheme.primary)
                            Image(systemName: "chevron.right").font(.system(size: 10)).foregroundStyle(EZNTheme.textSecondary)
                        }
                        .padding(14)
                        .background(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
                .padding(16)
                .padding(.bottom, 96)
            }
            .background(EZNTheme.pageBackground.ignoresSafeArea())
            eznBottomBar
        }
        .navigationTitle("选班")
        .navigationBarTitleDisplayMode(.inline)
        .eznToast($eznNotice)
        .sheet(isPresented: $eznShowFrequency) {
            EZNFrequencySheet(eznFrequency: $eznFrequency)
                .presentationDetents([.height(340)])
        }
        .sheet(isPresented: $eznShowTimeFilter) {
            EZNTimeFilterSheet(eznTimes: $eznTimes, eznNotice: $eznNotice)
                .presentationDetents([.large])
        }
        .sheet(isPresented: $eznShowDatePicker) {
            if let eznDateClassroom {
                EZNStartDateSheet(eznClassroom: eznDateClassroom, eznSelected: $eznSelectedStart) {
                    eznShowDatePicker = false
                } eznOnConfirm: {
                    Task { await eznJoinClass(eznDateClassroom) }
                    eznShowDatePicker = false
                }
            }
        }
    }

    private var eznCourseHeader: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(eznCourse?.title ?? "探索英语")
                .font(.system(size: 22, weight: .bold))
            Text(eznCourse?.detail ?? "选择适合孩子的上课频率与时间，系统会为你匹配合适的班级。")
                .font(.system(size: 12))
                .foregroundStyle(EZNTheme.textSecondary)
                .lineLimit(3)
            HStack(spacing: 6) {
                EZNTag(eznText: "系统课")
                EZNTag(eznText: "\(eznStore.eznSelectedStudentName)", eznForeground: EZNTheme.textSecondary, eznBackground: EZNTheme.pageBackground)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(LinearGradient(colors: [Color.white, Color.eznHex(0xEDF6FF)], startPoint: .topLeading, endPoint: .bottomTrailing))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private var eznFilterSection: some View {
        VStack(spacing: 0) {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text("上课频次").font(.system(size: 11)).foregroundStyle(EZNTheme.textSecondary)
                    Text("一周\(eznFrequency == 1 ? "一" : eznFrequency == 2 ? "两" : "三")次课")
                        .font(.system(size: 14, weight: .semibold))
                }
                Spacer()
                Button("编辑") { eznShowFrequency = true }
                    .font(.system(size: 12)).foregroundStyle(EZNTheme.primary)
            }
            .padding(14)
            Divider()
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("上课日期 / 时间").font(.system(size: 11)).foregroundStyle(EZNTheme.textSecondary)
                        if eznTimes.isEmpty {
                            Text("筛选时间").font(.system(size: 14)).foregroundStyle(EZNTheme.textSecondary)
                        }
                    }
                    Spacer()
                    Button("编辑") { eznShowTimeFilter = true }
                        .font(.system(size: 12)).foregroundStyle(EZNTheme.primary)
                }
                if !eznTimes.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            ForEach(eznTimes) { eznTime in
                                HStack(spacing: 5) {
                                    Text(eznTime.eznText).font(.system(size: 11))
                                    Button {
                                        eznTimes.removeAll { $0 == eznTime }
                                    } label: {
                                        Image(systemName: "xmark").font(.system(size: 8, weight: .bold))
                                    }
                                    .buttonStyle(.plain)
                                }
                                .foregroundStyle(EZNTheme.primary)
                                .padding(.horizontal, 9)
                                .padding(.vertical, 6)
                                .background(EZNTheme.paleBlue)
                                .clipShape(Capsule())
                            }
                        }
                    }
                }
            }
            .padding(14)
        }
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private var eznExistingSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("已有班级，可直接报名").font(.system(size: 15, weight: .semibold))
            if eznExistingClasses.isEmpty {
                EZNEmptyState(eznIcon: "calendar.badge.exclamationmark", eznTitle: "暂无筛选结果", eznMessage: "可以调整频次或时间后再试")
            } else {
                ForEach(eznExistingClasses.prefix(2)) { eznClassroom in
                    HStack(spacing: 10) {
                        Image(systemName: "clock.fill").foregroundStyle(EZNTheme.primary)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(eznClassroom.subtitle).font(.system(size: 12, weight: .medium))
                            Text("\(eznClassroom.date?.eznFormat("M月d日 EEE HH:mm") ?? "") · \(eznClassroom.eznValue("teacher") ?? "Emma")")
                                .font(.system(size: 10)).foregroundStyle(EZNTheme.textSecondary)
                        }
                        Spacer()
                        Button("选择日期") {
                            eznDateClassroom = eznClassroom
                            eznSelectedStart = nil
                            eznShowDatePicker = true
                        }
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(EZNTheme.primary)
                    }
                    .padding(12)
                    .background(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
            }
        }
    }

    private var eznWishSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("心愿单时间").font(.system(size: 15, weight: .semibold))
                Spacer()
                Text("已选 \(eznWishSelection.count)/2")
                    .font(.system(size: 11)).foregroundStyle(EZNTheme.textSecondary)
            }
            HStack(spacing: 6) {
                Image(systemName: "lightbulb.fill").foregroundStyle(EZNTheme.warning)
                Text("选 6 人可开班，满班 10 人").font(.system(size: 11)).foregroundStyle(EZNTheme.warning)
            }
            .padding(9)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(EZNTheme.lightWarning)
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            ForEach(eznWishOptions, id: \.0) { eznOption in
                let eznSelected = eznWishSelection.contains(eznOption.0)
                Button {
                    if eznSelected {
                        eznWishSelection.remove(eznOption.0)
                    } else if eznWishSelection.count >= 2 {
                        eznNotice = "最多选择2个心愿单"
                    } else {
                        eznWishSelection.insert(eznOption.0)
                    }
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: eznSelected ? "heart.fill" : "heart")
                            .foregroundStyle(eznSelected ? EZNTheme.danger : EZNTheme.textSecondary)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(eznOption.1).font(.system(size: 13, weight: .medium))
                            Text("已有 \(eznOption.2) 名学员").font(.system(size: 10)).foregroundStyle(EZNTheme.textSecondary)
                        }
                        Spacer()
                        Image(systemName: eznSelected ? "checkmark.circle.fill" : "circle")
                            .foregroundStyle(eznSelected ? EZNTheme.primary : EZNTheme.divider)
                    }
                    .padding(12)
                    .background(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var eznBottomBar: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text("心愿单").font(.system(size: 11)).foregroundStyle(EZNTheme.textSecondary)
                Text(eznWishSelection.isEmpty ? "请选择 2 个时间" : "已选 \(eznWishSelection.count) 个")
                    .font(.system(size: 13, weight: .semibold))
            }
            Spacer()
            Button {
                Task { await eznSubmitWish() }
            } label: {
                Text(eznSubmitting ? "提交中..." : "提交心愿单")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 22)
                    .frame(height: 44)
                    .background(eznWishSelection.count == 2 ? EZNTheme.primary : EZNTheme.textSecondary.opacity(0.4))
                    .clipShape(Capsule())
            }
            .buttonStyle(.plain)
            .disabled(eznSubmitting || eznWishSelection.count != 2)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(.white.shadow(.drop(color: .black.opacity(0.06), radius: 10, y: -3)))
    }

    private func eznJoinClass(_ eznClassroom: EZNRecord) async {
        guard let eznStart = eznSelectedStart else {
            eznNotice = "请选择开课日期"
            return
        }
        guard !eznSubmitting else { return }
        eznSubmitting = true
        defer { eznSubmitting = false }
        let eznStamp = Int(Date().timeIntervalSince1970)
        let eznLessonCode = "LES-B\(eznStamp)"
        let eznClassCode = "CLS-B\(eznStamp)"
        let eznLesson = EZNRecord(
            kind: .lesson,
            code: eznLessonCode,
            title: "新约课堂",
            subtitle: "Lesson",
            detail: "已报名的系统课课堂，请按时出席。",
            status: "upcoming",
            number: 99,
            metadata: ["courseCode": eznCourseCode, "unitCode": "UNIT-01", "classroomCode": eznClassCode, "teacher": eznClassroom.eznValue("teacher") ?? "Emma"]
        )
        let eznNewClassroom = EZNRecord(
            kind: .classroom,
            code: eznClassCode,
            title: "新约课堂",
            subtitle: "系统课 · 1 对 1",
            detail: "已成功报名，请提前 10 分钟进入教室。",
            status: "upcoming",
            date: eznStart,
            endDate: eznStart.addingTimeInterval(25 * 60),
            tags: ["待上课堂"],
            metadata: ["courseCode": eznCourseCode, "lessonCode": eznLessonCode, "teacher": eznClassroom.eznValue("teacher") ?? "Emma", "studentCode": eznStore.eznSelectedStudent?.code ?? "STU-001", "replay": "pending"]
        )
        _ = await eznStore.eznApply([.eznSave(eznLesson), .eznSave(eznNewClassroom)], eznSuccessNotice: "报名成功")
        eznDismiss()
    }

    private func eznSubmitWish() async {
        guard eznWishSelection.count == 2 else {
            eznNotice = "选满2个心愿单才可以提交哦~"
            return
        }
        guard !eznSubmitting else { return }
        eznSubmitting = true
        defer { eznSubmitting = false }
        let eznSelected = eznWishOptions.filter { eznWishSelection.contains($0.0) }.map(\.1)
        let eznWish = EZNRecord(
            kind: .classWish,
            code: "WISH-\(Int(Date().timeIntervalSince1970))",
            title: "心愿单 · \(eznCourse?.title ?? "系统课")",
            subtitle: eznSelected.joined(separator: " / "),
            detail: "已提交心愿时间，后续有合适排期会优先匹配。",
            status: "submitted",
            date: Date(),
            tags: eznSelected
        )
        _ = await eznStore.eznSave(eznWish, eznSuccessNotice: "心愿单提交成功")
        eznWishSelection.removeAll()
    }
}

struct EZNFrequencySheet: View {
    @Binding var eznFrequency: Int
    @Environment(\.dismiss) private var eznDismiss

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 14) {
                Text("选择每周上课频次").font(.system(size: 18, weight: .bold))
                ForEach(1...7, id: \.self) { eznValue in
                    Button {
                        eznFrequency = eznValue
                        eznDismiss()
                    } label: {
                        HStack {
                            Text("一周\(eznFrequencyText(eznValue))次课").font(.system(size: 15))
                            Spacer()
                            if eznFrequency == eznValue {
                                Image(systemName: "checkmark.circle.fill").foregroundStyle(EZNTheme.primary)
                            }
                        }
                        .padding(.vertical, 10)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    Divider()
                }
                Spacer()
            }
            .padding(20)
            .navigationTitle("上课频次")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("取消") { eznDismiss() } }
            }
        }
    }

    private func eznFrequencyText(_ eznValue: Int) -> String {
        ["", "一", "两", "三", "四", "五", "六", "七"][eznValue]
    }
}

struct EZNTimeFilterSheet: View {
    @Binding var eznTimes: [EZNTimeSlot]
    @Binding var eznNotice: String?
    @Environment(\.dismiss) private var eznDismiss
    @State private var eznWeekday = 1
    @State private var eznHour = 18
    @State private var eznMinute = 30

    var body: some View {
        NavigationStack {
            VStack(spacing: 14) {
                Text("已选 \(eznTimes.count)/2").font(.system(size: 13, weight: .medium))
                if !eznTimes.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack {
                            ForEach(eznTimes) { eznTime in
                                HStack(spacing: 4) {
                                    Text(eznTime.eznText).font(.system(size: 11))
                                    Button {
                                        eznTimes.removeAll { $0 == eznTime }
                                    } label: {
                                        Image(systemName: "xmark").font(.system(size: 8))
                                    }
                                    .buttonStyle(.plain)
                                }
                                .padding(.horizontal, 9).padding(.vertical, 6)
                                .background(EZNTheme.paleBlue)
                                .clipShape(Capsule())
                            }
                        }
                    }
                }
                HStack(spacing: 0) {
                    Picker("星期", selection: $eznWeekday) {
                        ForEach(0..<7, id: \.self) { eznValue in
                            Text(["周日", "周一", "周二", "周三", "周四", "周五", "周六"][eznValue])
                                .tag(eznValue)
                        }
                    }
                    .pickerStyle(.wheel)
                    Picker("小时", selection: $eznHour) {
                        ForEach(8..<22, id: \.self) { eznValue in
                            Text(String(format: "%02d", eznValue)).tag(eznValue)
                        }
                    }
                    .pickerStyle(.wheel)
                    Picker("分钟", selection: $eznMinute) {
                        ForEach(Array(stride(from: 0, through: 55, by: 5)), id: \.self) { eznValue in
                            Text(String(format: "%02d", eznValue)).tag(eznValue)
                        }
                    }
                    .pickerStyle(.wheel)
                }
                .frame(height: 180)
                Button {
                    let eznSlot = EZNTimeSlot(eznWeekday: eznWeekday, eznHour: eznHour, eznMinute: eznMinute)
                    if eznTimes.contains(eznSlot) {
                        eznNotice = "该时间已选择"
                    } else if eznTimes.count >= 2 {
                        eznNotice = "最多选择2个时间"
                    } else {
                        eznTimes.append(eznSlot)
                    }
                } label: {
                    Text("添加时间")
                }
                .buttonStyle(EZNOutlineButtonStyle())
                Spacer()
            }
            .padding(20)
            .navigationTitle("筛选时间")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("重置") { eznTimes.removeAll() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("确认") { eznDismiss() }
                }
            }
            .eznToast($eznNotice)
        }
    }
}

struct EZNStartDateSheet: View {
    let eznClassroom: EZNRecord
    @Binding var eznSelected: Date?
    let eznOnClose: () -> Void
    let eznOnConfirm: () -> Void
    @Environment(\.dismiss) private var eznDismiss

    private var eznDates: [Date] {
        let eznBase = eznClassroom.date ?? Date()
        return (0..<6).compactMap { Calendar.current.date(byAdding: .day, value: $0 * 7, to: eznBase) }
    }

    var body: some View {
        NavigationStack {
            List {
                Section("选择开课日期") {
                    ForEach(eznDates, id: \.self) { eznDate in
                        Button {
                            eznSelected = eznDate
                        } label: {
                            HStack {
                                Text(eznDate.eznFormat("yyyy-MM-dd EEE HH:mm"))
                                Spacer()
                                if let eznSelected, Calendar.current.isDate(eznSelected, inSameDayAs: eznDate) {
                                    Image(systemName: "checkmark").foregroundStyle(EZNTheme.primary)
                                }
                            }
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                }
                Section {
                    Button("确认报名") { eznOnConfirm() }
                        .frame(maxWidth: .infinity)
                        .disabled(eznSelected == nil)
                }
            }
            .navigationTitle("开课日期")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("返回") { eznOnClose() } }
            }
        }
    }
}

struct EZNWishClassScreen: View {
    let eznCourseCode: String
    @EnvironmentObject private var eznStore: EZNWorkspaceStore
    @Environment(\.dismiss) private var eznDismiss
    @State private var eznTimes: [EZNTimeSlot] = []
    @State private var eznShowFilter = false
    @State private var eznNotice: String?

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    Text("先记录您的排期偏好，后续有合适排期会优先匹配")
                        .font(.system(size: 13))
                        .foregroundStyle(EZNTheme.textSecondary)
                        .padding(14)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text("请选择您希望的排期").font(.system(size: 15, weight: .semibold))
                            Spacer()
                            Button("编辑") { eznShowFilter = true }
                                .font(.system(size: 12)).foregroundStyle(EZNTheme.primary)
                        }
                        if eznTimes.isEmpty {
                            Button("点击选择排期时间") { eznShowFilter = true }
                                .font(.system(size: 13))
                                .foregroundStyle(EZNTheme.primary)
                                .padding(.vertical, 6)
                        } else {
                            ForEach(eznTimes) { eznTime in
                                HStack {
                                    Text(eznTime.eznText).font(.system(size: 13))
                                    Spacer()
                                    Button {
                                        eznTimes.removeAll { $0 == eznTime }
                                    } label: {
                                        Image(systemName: "xmark").foregroundStyle(EZNTheme.textSecondary)
                                    }
                                    .buttonStyle(.plain)
                                }
                                .padding(10)
                                .background(EZNTheme.pageBackground)
                                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                            }
                        }
                    }
                    .padding(14)
                    .background(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                .padding(16)
            }
            Button {
                guard !eznTimes.isEmpty else {
                    eznNotice = "请选择期望排期时间"
                    return
                }
                let eznWish = EZNRecord(
                    kind: .classWish,
                    code: "WISH-\(Int(Date().timeIntervalSince1970))",
                    title: "自定义心愿 · \(eznStore.eznRecord(.course, eznCourseCode)?.title ?? "系统课")",
                    subtitle: eznTimes.map(\.eznText).joined(separator: " / "),
                    status: "submitted",
                    date: Date(),
                    tags: eznTimes.map(\.eznText)
                )
                Task {
                    _ = await eznStore.eznSave(eznWish, eznSuccessNotice: "心愿单提交成功")
                    eznDismiss()
                }
            } label: {
                Text("提交")
            }
            .buttonStyle(EZNPrimaryButtonStyle())
            .padding(16)
            .background(.white)
        }
        .background(EZNTheme.pageBackground.ignoresSafeArea())
        .navigationTitle("心愿单")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $eznShowFilter) {
            EZNTimeFilterSheet(eznTimes: $eznTimes, eznNotice: $eznNotice)
                .presentationDetents([.large])
        }
        .eznToast($eznNotice)
    }
}
