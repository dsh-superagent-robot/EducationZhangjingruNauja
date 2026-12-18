// Architecture: EventDrivenState
// Layer: Presentation

import SwiftUI
import EventKit

struct EZNScheduleScreen: View {
    @EnvironmentObject private var eznStore: EZNWorkspaceStore
    @Environment(\.calendar) private var eznSystemCalendar
    @State private var eznSelectedDate = Date()
    @State private var eznMonthMode = false
    @State private var eznShowFinished = false
    @State private var eznShowCancelSheet = false
    @State private var eznShowTeacherSheet = false
    @State private var eznShowLeaveSheet = false
    @State private var eznActionClassroom: EZNRecord?
    @State private var eznCalendarMessage: String?
    @State private var eznSyncing = false

    private var eznCalendar: Calendar {
        var eznValue = Calendar(identifier: .gregorian)
        eznValue.firstWeekday = 1
        eznValue.timeZone = TimeZone(identifier: "Asia/Shanghai") ?? .current
        return eznValue
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                eznHeader
                eznCalendarCard
                eznTabs
                if eznShowFinished {
                    eznFinishedList
                } else {
                    eznUpcomingList
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 24)
        }
        .background(EZNTheme.pageBackground.ignoresSafeArea())
        .navigationBarHidden(true)
        .sheet(isPresented: $eznShowCancelSheet) {
            if let eznClassroom = eznActionClassroom {
                EZNCancelClassSheet(eznClassroom: eznClassroom) {
                    eznShowCancelSheet = false
                } eznOnConfirm: { eznReason in
                    Task { await eznCancel(eznClassroom, eznReason: eznReason) }
                    eznShowCancelSheet = false
                }
            }
        }
        .sheet(isPresented: $eznShowTeacherSheet) {
            if let eznClassroom = eznActionClassroom {
                EZNChangeTeacherSheet(eznClassroom: eznClassroom) {
                    eznShowTeacherSheet = false
                }
            }
        }
        .sheet(isPresented: $eznShowLeaveSheet) {
            if let eznClassroom = eznActionClassroom {
                EZNLeaveSheet(eznClassroom: eznClassroom) {
                    eznShowLeaveSheet = false
                }
            }
        }
        .eznToast($eznCalendarMessage)
        .task { await eznStore.eznReload() }
    }

    private var eznHeader: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 3) {
                Text("课表")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundStyle(EZNTheme.textPrimary)
                Text("已为 \(eznStore.eznSelectedStudentName) 安排 \(eznStore.eznUpcomingClassrooms.count) 节待上课堂")
                    .font(.system(size: 11))
                    .foregroundStyle(EZNTheme.textSecondary)
            }
            Spacer()
            Button {
                Task { await eznSyncCalendar() }
            } label: {
                Image(systemName: eznSyncing ? "arrow.triangle.2.circlepath" : "calendar.badge.plus")
                    .font(.system(size: 17))
                    .foregroundStyle(EZNTheme.primary)
                    .frame(width: 38, height: 38)
                    .background(.white)
                    .clipShape(Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("同步课表到日历")
        }
        .padding(.top, 6)
    }

    private var eznCalendarCard: some View {
        VStack(spacing: 12) {
            HStack {
                Text(eznSelectedDate.eznFormat("yyyy年M月"))
                    .font(.system(size: 16, weight: .semibold))
                if !eznCalendar.isDateInToday(eznSelectedDate) {
                    Button("回到今天") { eznSelectedDate = Date() }
                        .font(.system(size: 11))
                        .foregroundStyle(EZNTheme.primary)
                }
                Spacer()
                Button {
                    withAnimation { eznMonthMode.toggle() }
                } label: {
                    HStack(spacing: 4) {
                        Text(eznMonthMode ? "月" : "周").font(.system(size: 12, weight: .medium))
                        Image(systemName: eznMonthMode ? "chevron.up" : "chevron.down").font(.system(size: 9))
                    }
                    .foregroundStyle(EZNTheme.primary)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(EZNTheme.paleBlue)
                    .clipShape(Capsule())
                }
                .buttonStyle(.plain)
            }

            if eznMonthMode {
                eznMonthGrid
            } else {
                eznWeekStrip
            }
        }
        .padding(14)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private var eznWeekStrip: some View {
        let eznStart = eznCalendar.dateInterval(of: .weekOfYear, for: eznSelectedDate)?.start
            ?? eznCalendar.startOfDay(for: eznSelectedDate)
        return HStack(spacing: 0) {
            ForEach(0..<7, id: \.self) { eznIndex in
                let eznDate = eznCalendar.date(byAdding: .day, value: eznIndex, to: eznStart) ?? eznStart
                let eznSelected = eznCalendar.isDate(eznDate, inSameDayAs: eznSelectedDate)
                Button {
                    eznSelectedDate = eznDate
                } label: {
                    VStack(spacing: 6) {
                        Text(eznWeekdayName(eznDate))
                            .font(.system(size: 10))
                            .foregroundStyle(eznSelected ? .white.opacity(0.8) : EZNTheme.textSecondary)
                        Text(eznDate.eznFormat("d"))
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(eznSelected ? .white : EZNTheme.textPrimary)
                        Circle()
                            .fill(eznHasClass(eznDate) ? (eznSelected ? Color.white : EZNTheme.primary) : Color.clear)
                            .frame(width: 4, height: 4)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 9)
                    .background(eznSelected ? EZNTheme.primary : Color.clear)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var eznMonthGrid: some View {
        let eznMonthStart = eznCalendar.date(from: eznCalendar.dateComponents([.year, .month], from: eznSelectedDate)) ?? eznSelectedDate
        let eznFirstWeekday = eznCalendar.component(.weekday, from: eznMonthStart)
        let eznOffset = eznFirstWeekday - 1
        let eznGridStart = eznCalendar.date(byAdding: .day, value: -eznOffset, to: eznMonthStart) ?? eznMonthStart
        let eznWeekdayHeaders = ["日", "一", "二", "三", "四", "五", "六"]
        return VStack(spacing: 6) {
            HStack {
                ForEach(eznWeekdayHeaders, id: \.self) { eznHeader in
                    Text(eznHeader)
                        .font(.system(size: 10))
                        .foregroundStyle(EZNTheme.textSecondary)
                        .frame(maxWidth: .infinity)
                }
            }
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 2), count: 7), spacing: 4) {
                ForEach(0..<42, id: \.self) { eznIndex in
                    let eznDate = eznCalendar.date(byAdding: .day, value: eznIndex, to: eznGridStart) ?? eznGridStart
                    let eznInMonth = eznCalendar.isDate(eznDate, equalTo: eznSelectedDate, toGranularity: .month)
                    let eznSelected = eznCalendar.isDate(eznDate, inSameDayAs: eznSelectedDate)
                    Button {
                        eznSelectedDate = eznDate
                    } label: {
                        VStack(spacing: 2) {
                            Text(eznDate.eznFormat("d"))
                                .font(.system(size: 12, weight: eznSelected ? .semibold : .regular))
                                .foregroundStyle(eznSelected ? .white : (eznInMonth ? EZNTheme.textPrimary : EZNTheme.textSecondary.opacity(0.4)))
                            Circle()
                                .fill(eznHasClass(eznDate) ? (eznSelected ? .white : EZNTheme.primary) : .clear)
                                .frame(width: 3, height: 3)
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 32)
                        .background(eznSelected ? EZNTheme.primary : .clear)
                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var eznTabs: some View {
        HStack(spacing: 8) {
            Button {
                withAnimation { eznShowFinished = false }
            } label: {
                Text("待上课堂")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(eznShowFinished ? EZNTheme.textSecondary : .white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 9)
                    .background(eznShowFinished ? Color.white : EZNTheme.primary)
                    .clipShape(Capsule())
            }
            .buttonStyle(.plain)
            Button {
                withAnimation { eznShowFinished = true }
            } label: {
                Text("已上课堂")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(eznShowFinished ? .white : EZNTheme.textSecondary)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 9)
                    .background(eznShowFinished ? EZNTheme.primary : Color.white)
                    .clipShape(Capsule())
            }
            .buttonStyle(.plain)
            Spacer()
            NavigationLink(value: EZNAppRoute.eznCourses) {
                Text("我的系统课")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(EZNTheme.primary)
            }
            .buttonStyle(.plain)
        }
    }

    private var eznUpcomingList: some View {
        let eznSelectedClasses = eznStore.eznUpcomingClassrooms.filter {
            eznCalendar.isDate($0.date ?? Date(), inSameDayAs: eznSelectedDate)
        }
        let eznDisplay = eznSelectedClasses.isEmpty ? eznStore.eznUpcomingClassrooms : eznSelectedClasses
        return VStack(spacing: 12) {
            HStack {
                Text(eznSelectedClasses.isEmpty ? "最近待上课堂" : "\(eznSelectedDate.eznFormat("M月d日")) 的课堂")
                    .font(.system(size: 15, weight: .semibold))
                Spacer()
                if !eznStore.eznUpcomingClassrooms.isEmpty {
                    NavigationLink(value: EZNAppRoute.eznClassSelection(eznStore.eznAll(.course).first?.code ?? "")) {
                        Text("去选班")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 7)
                            .background(EZNTheme.primary)
                            .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }
            if eznDisplay.isEmpty {
                EZNEmptyState(eznIcon: "calendar", eznTitle: "暂无课堂", eznMessage: "选择合适的时间，为孩子约一节系统课吧")
                NavigationLink(value: EZNAppRoute.eznClassSelection(eznStore.eznAll(.course).first?.code ?? "")) {
                    Text("去选班")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(width: 180, height: 44)
                        .background(EZNTheme.primary)
                        .clipShape(Capsule())
                }
                .buttonStyle(.plain)
            } else {
                ForEach(eznDisplay) { eznClassroom in
                    eznUpcomingCard(eznClassroom)
                }
            }
        }
    }

    private func eznUpcomingCard(_ eznClassroom: EZNRecord) -> some View {
        VStack(spacing: 0) {
            NavigationLink(value: EZNAppRoute.eznLesson(eznClassroom.eznValue("lessonCode") ?? "")) {
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        VStack(alignment: .leading, spacing: 3) {
                            Text(eznClassroom.subtitle)
                                .font(.system(size: 11))
                                .foregroundStyle(EZNTheme.primary)
                            Text(eznClassroom.title)
                                .font(.system(size: 17, weight: .semibold))
                                .foregroundStyle(EZNTheme.textPrimary)
                        }
                        Spacer()
                        VStack(alignment: .trailing, spacing: 3) {
                            Text((eznClassroom.date ?? Date()).eznFormat("HH:mm"))
                                .font(.system(size: 20, weight: .bold))
                                .foregroundStyle(EZNTheme.primary)
                            Text("\(eznClassroom.date?.eznFormat("M月d日") ?? "") 周\(eznWeekdayName(eznClassroom.date ?? Date()))")
                                .font(.system(size: 9))
                                .foregroundStyle(EZNTheme.textSecondary)
                        }
                    }
                    HStack(spacing: 10) {
                        Label(eznClassroom.eznValue("teacher") ?? "Emma", systemImage: "person.crop.circle")
                        Label("25 分钟", systemImage: "clock")
                        Spacer()
                        Text("待上课")
                            .font(.system(size: 10, weight: .medium))
                            .foregroundStyle(EZNTheme.primary)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(EZNTheme.paleBlue)
                            .clipShape(Capsule())
                    }
                    .font(.system(size: 11))
                    .foregroundStyle(EZNTheme.textSecondary)
                }
                .padding(14)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            Divider()
            HStack(spacing: 0) {
                eznClassAction("取消", "xmark.circle") {
                    eznActionClassroom = eznClassroom
                    eznShowCancelSheet = true
                }
                NavigationLink(value: EZNAppRoute.eznClassSelection(eznClassroom.eznValue("courseCode") ?? "")) {
                    Text("改约").font(.system(size: 12)).foregroundStyle(EZNTheme.textSecondary).frame(maxWidth: .infinity)
                }
                .buttonStyle(.plain)
                eznClassAction("换老师", "person.2") {
                    eznActionClassroom = eznClassroom
                    eznShowTeacherSheet = true
                }
                eznClassAction("请假", "calendar.badge.minus") {
                    eznActionClassroom = eznClassroom
                    eznShowLeaveSheet = true
                }
                NavigationLink(value: EZNAppRoute.eznHomework(eznClassroom.code)) {
                    Text("作业").font(.system(size: 12)).foregroundStyle(EZNTheme.textSecondary).frame(maxWidth: .infinity)
                }
                .buttonStyle(.plain)
            }
            .padding(.vertical, 10)
        }
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private func eznClassAction(_ eznTitle: String, _ eznIcon: String, eznAction: @escaping () -> Void) -> some View {
        Button(action: eznAction) {
            VStack(spacing: 4) {
                Image(systemName: eznIcon).font(.system(size: 14))
                Text(eznTitle).font(.system(size: 10))
            }
            .foregroundStyle(EZNTheme.textSecondary)
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var eznFinishedList: some View {
        VStack(spacing: 12) {
            HStack {
                Text("已上课堂").font(.system(size: 15, weight: .semibold))
                Spacer()
                Text("共 \(eznStore.eznFinishedClassrooms.count) 节").font(.system(size: 11)).foregroundStyle(EZNTheme.textSecondary)
            }
            if eznStore.eznFinishedClassrooms.isEmpty {
                EZNEmptyState(eznIcon: "clock.arrow.circlepath", eznTitle: "暂无已上课堂")
            } else {
                ForEach(eznStore.eznFinishedClassrooms) { eznClassroom in
                    NavigationLink(value: EZNAppRoute.eznLesson(eznClassroom.eznValue("lessonCode") ?? "")) {
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(eznClassroom.subtitle).font(.system(size: 11)).foregroundStyle(EZNTheme.primary)
                                    Text(eznClassroom.title).font(.system(size: 16, weight: .semibold))
                                }
                                Spacer()
                                EZNTag(eznText: "已完成", eznForeground: EZNTheme.success, eznBackground: EZNTheme.lightSuccess)
                            }
                            HStack(spacing: 10) {
                                Label((eznClassroom.date ?? Date()).eznFormat("M月d日 HH:mm"), systemImage: "clock")
                                Label(eznClassroom.eznValue("teacher") ?? "Emma", systemImage: "person.crop.circle")
                                Spacer()
                                Text("查看回放")
                                    .font(.system(size: 11, weight: .medium))
                                    .foregroundStyle(EZNTheme.primary)
                            }
                            .font(.system(size: 10))
                            .foregroundStyle(EZNTheme.textSecondary)
                            if !eznStore.eznHomeworks(eznClassroomCode: eznClassroom.code).isEmpty {
                                HStack(spacing: 6) {
                                    Image(systemName: "doc.text.fill").foregroundStyle(EZNTheme.warning)
                                    Text("课堂作业").font(.system(size: 11, weight: .medium)).foregroundStyle(EZNTheme.warning)
                                    Spacer()
                                    Text("查看").font(.system(size: 10)).foregroundStyle(EZNTheme.textSecondary)
                                }
                                .padding(8)
                                .background(EZNTheme.lightWarning)
                                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                            }
                        }
                        .padding(14)
                        .background(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func eznWeekdayName(_ eznDate: Date) -> String {
        let eznNames = ["日", "一", "二", "三", "四", "五", "六"]
        let eznIndex = eznCalendar.component(.weekday, from: eznDate) - 1
        return eznNames[max(0, min(6, eznIndex))]
    }

    private func eznHasClass(_ eznDate: Date) -> Bool {
        eznStore.eznUpcomingClassrooms.contains { eznCalendar.isDate($0.date ?? Date(), inSameDayAs: eznDate) }
    }

    private func eznCancel(_ eznClassroom: EZNRecord, eznReason: String) async {
        let eznHours = (eznClassroom.date ?? Date()).timeIntervalSinceNow / 3600
        let eznUseMakeup = eznHours <= 24 && eznStore.eznMakeupBalance > 0
        var eznChanges: [EZNChange] = []
        var eznUpdated = eznClassroom
        eznUpdated.status = "cancelled"
        eznUpdated.metadata["cancelReason"] = eznReason
        eznChanges.append(.eznSave(eznUpdated))
        if eznUseMakeup {
            let eznLedger = eznStore.eznCreateLedgerEntry(
                eznKind: .makeupLedger,
                eznTitle: "取消课堂消耗",
                eznSubtitle: "补课机会",
                eznAmount: -1,
                eznStatus: "out"
            )
            eznChanges.append(.eznSave(eznLedger))
        }
        _ = await eznStore.eznApply(eznChanges, eznSuccessNotice: eznUseMakeup ? "取消成功，已消耗 1 次补课机会" : "取消成功")
    }

    private func eznSyncCalendar() async {
        guard !eznSyncing else { return }
        eznSyncing = true
        defer { eznSyncing = false }
        let eznStore = EKEventStore()
        do {
            let eznGranted = try await eznStore.requestAccess(to: .event)
            guard eznGranted else {
                eznCalendarMessage = "未获得日历权限，无法同步课表"
                return
            }
            guard let eznCalendar = eznStore.defaultCalendarForNewEvents else {
                eznCalendarMessage = "未找到可写入的日历"
                return
            }
            var eznCount = 0
            for eznClassroom in self.eznStore.eznUpcomingClassrooms {
                guard let eznStart = eznClassroom.date else { continue }
                let eznEvent = EKEvent(eventStore: eznStore)
                eznEvent.calendar = eznCalendar
                eznEvent.title = "单词卡 · \(eznClassroom.title)"
                eznEvent.notes = "\(eznClassroom.subtitle) · \(eznClassroom.eznValue("teacher") ?? "外教")"
                eznEvent.startDate = eznStart
                eznEvent.endDate = eznClassroom.endDate ?? eznStart.addingTimeInterval(25 * 60)
                eznEvent.addAlarm(EKAlarm(relativeOffset: -600))
                try eznStore.save(eznEvent, span: .thisEvent)
                eznCount += 1
            }
            eznCalendarMessage = "已同步 \(eznCount) 节课堂到日历"
        } catch {
            eznCalendarMessage = "同步日历失败：\(error.localizedDescription)"
        }
    }
}

struct EZNCancelClassSheet: View {
    let eznClassroom: EZNRecord
    let eznOnClose: () -> Void
    let eznOnConfirm: (String) -> Void
    @State private var eznReason = "时间冲突"

    private let eznReasons = ["时间冲突", "孩子身体不适", "临时有事", "想更换上课时间", "其他原因"]

    var body: some View {
        NavigationStack {
            List {
                Section("请选择取消原因") {
                    ForEach(eznReasons, id: \.self) { eznOption in
                        Button {
                            eznReason = eznOption
                        } label: {
                            HStack {
                                Text(eznOption)
                                Spacer()
                                if eznReason == eznOption {
                                    Image(systemName: "checkmark").foregroundStyle(EZNTheme.primary)
                                }
                            }
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                }
                Section {
                    Text("开课前 24 小时内取消将消耗 1 次补课机会；无补课机会时按正常取消处理。")
                        .font(.system(size: 11))
                        .foregroundStyle(EZNTheme.textSecondary)
                }
                Section {
                    Button("确认取消", role: .destructive) { eznOnConfirm(eznReason) }
                        .frame(maxWidth: .infinity)
                }
            }
            .navigationTitle("取消课堂")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("返回") { eznOnClose() }
                }
            }
        }
        .presentationDetents([.medium])
    }
}

struct EZNChangeTeacherSheet: View {
    let eznClassroom: EZNRecord
    let eznOnClose: () -> Void
    @EnvironmentObject private var eznStore: EZNWorkspaceStore

    var body: some View {
        NavigationStack {
            List(eznStore.eznAll(.teacher)) { eznTeacher in
                Button {
                    Task {
                        var eznUpdated = eznClassroom
                        eznUpdated.metadata["teacher"] = eznTeacher.title
                        _ = await eznStore.eznSave(eznUpdated, eznSuccessNotice: "老师更换成功")
                        eznOnClose()
                    }
                } label: {
                    HStack(spacing: 12) {
                        EZNAvatar(eznName: eznTeacher.title, eznSize: 40)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(eznTeacher.title).font(.system(size: 15, weight: .medium))
                            Text(eznTeacher.subtitle).font(.system(size: 11)).foregroundStyle(EZNTheme.textSecondary)
                        }
                        Spacer()
                        if eznClassroom.eznValue("teacher") == eznTeacher.title {
                            Text("当前老师").font(.system(size: 10)).foregroundStyle(EZNTheme.primary)
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            .navigationTitle("更换老师")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("再想想") { eznOnClose() }
                }
            }
        }
        .presentationDetents([.medium])
    }
}

struct EZNLeaveSheet: View {
    let eznClassroom: EZNRecord
    let eznOnClose: () -> Void
    @EnvironmentObject private var eznStore: EZNWorkspaceStore
    @State private var eznSubmitting = false

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "calendar.badge.minus")
                .font(.system(size: 36))
                .foregroundStyle(EZNTheme.warning)
                .frame(width: 76, height: 76)
                .background(EZNTheme.lightWarning)
                .clipShape(Circle())
            Text("确认请假").font(.system(size: 20, weight: .bold))
            Text("请假后本节课将不消耗课时，老师会为孩子安排后续学习建议。")
                .font(.system(size: 13))
                .foregroundStyle(EZNTheme.textSecondary)
                .multilineTextAlignment(.center)
            Button {
                guard !eznSubmitting else { return }
                eznSubmitting = true
                Task {
                    var eznUpdated = eznClassroom
                    eznUpdated.status = "leave"
                    _ = await eznStore.eznSave(eznUpdated, eznSuccessNotice: "请假成功")
                    eznSubmitting = false
                    eznOnClose()
                }
            } label: {
                if eznSubmitting { ProgressView().tint(.white) } else { Text("确认请假") }
            }
            .buttonStyle(EZNPrimaryButtonStyle())
            .disabled(eznSubmitting)
            Button("暂不请假") { eznOnClose() }
                .font(.system(size: 13)).foregroundStyle(EZNTheme.textSecondary)
        }
        .padding(24)
        .presentationDetents([.height(330)])
    }
}
