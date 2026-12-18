// Architecture: EventDrivenState
// Layer: Presentation

import SwiftUI
import AVFoundation

struct EZNCoursesScreen: View {
    @EnvironmentObject private var eznStore: EZNWorkspaceStore

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                ForEach(eznStore.eznAll(.course)) { eznCourse in
                    NavigationLink(value: EZNAppRoute.eznCourse(eznCourse.code)) {
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .fill(LinearGradient(colors: [EZNTheme.primary, EZNTheme.secondaryBlue], startPoint: .topLeading, endPoint: .bottomTrailing))
                                    .frame(width: 82, height: 60)
                                    .overlay(Image(systemName: "book.closed.fill").font(.system(size: 24)).foregroundStyle(.white))
                                VStack(alignment: .leading, spacing: 5) {
                                    Text(eznCourse.title).font(.system(size: 16, weight: .semibold))
                                    Text(eznCourse.subtitle).font(.system(size: 11)).foregroundStyle(EZNTheme.textSecondary)
                                    HStack(spacing: 6) {
                                        EZNTag(eznText: "系统课")
                                        Text("G2").font(.system(size: 10)).foregroundStyle(EZNTheme.textSecondary)
                                    }
                                }
                                Spacer()
                                Image(systemName: "chevron.right").font(.system(size: 12)).foregroundStyle(EZNTheme.textSecondary)
                            }
                            HStack(spacing: 16) {
                                Label("\(eznStore.eznUpcomingClassrooms.count) 节待上", systemImage: "calendar")
                                Label("\(eznStore.eznFinishedClassrooms.count) 节已完成", systemImage: "checkmark.circle")
                            }
                            .font(.system(size: 11))
                            .foregroundStyle(EZNTheme.textSecondary)
                        }
                        .padding(14)
                        .background(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
                NavigationLink(value: EZNAppRoute.eznTeachers) {
                    eznLinkRow(eznIcon: "person.2.fill", eznTitle: "查看外教老师", eznSubtitle: "浏览老师介绍与可约时段")
                }
                .buttonStyle(.plain)
            }
            .padding(16)
        }
        .background(EZNTheme.pageBackground.ignoresSafeArea())
        .navigationTitle("我的系统课")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func eznLinkRow(eznIcon: String, eznTitle: String, eznSubtitle: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: eznIcon)
                .font(.system(size: 17))
                .foregroundStyle(EZNTheme.primary)
                .frame(width: 38, height: 38)
                .background(EZNTheme.paleBlue)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            VStack(alignment: .leading, spacing: 3) {
                Text(eznTitle).font(.system(size: 14, weight: .semibold))
                Text(eznSubtitle).font(.system(size: 10)).foregroundStyle(EZNTheme.textSecondary)
            }
            Spacer()
            Image(systemName: "chevron.right").font(.system(size: 12)).foregroundStyle(EZNTheme.textSecondary)
        }
        .padding(14)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .contentShape(Rectangle())
    }
}

struct EZNCourseDetailScreen: View {
    let eznCourseCode: String
    @EnvironmentObject private var eznStore: EZNWorkspaceStore
    @State private var eznExpandedUnits: Set<String> = []
    @State private var eznShowFullDescription = false

    private var eznCourse: EZNRecord? { eznStore.eznRecord(.course, eznCourseCode) }
    private var eznUnits: [EZNRecord] {
        eznStore.eznAll(.unit).filter { $0.eznValue("courseCode") == eznCourseCode }.sorted { $0.number < $1.number }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                if let eznCourse {
                    eznCourseHeader(eznCourse)
                    ForEach(eznUnits) { eznUnit in
                        eznUnitSection(eznUnit)
                    }
                } else {
                    EZNEmptyState(eznIcon: "book.closed", eznTitle: "暂无课程")
                }
            }
            .padding(16)
        }
        .background(EZNTheme.pageBackground.ignoresSafeArea())
        .navigationTitle("课程详情")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func eznCourseHeader(_ eznCourse: EZNRecord) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 5) {
                    HStack(spacing: 6) {
                        EZNTag(eznText: eznCourse.eznValue("level") ?? "G2")
                        Text("2026.09 - 2027.01").font(.system(size: 11)).foregroundStyle(EZNTheme.textSecondary)
                    }
                    Text(eznCourse.title).font(.system(size: 22, weight: .bold))
                }
                Spacer()
                Image(systemName: "graduationcap.fill")
                    .font(.system(size: 36))
                    .foregroundStyle(EZNTheme.primary.opacity(0.2))
            }
            HStack(spacing: 6) {
                Image(systemName: "person.crop.circle")
                Text("学员：\(eznStore.eznSelectedStudentName)")
            }
            .font(.system(size: 12))
            .foregroundStyle(EZNTheme.textSecondary)
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(LinearGradient(colors: [EZNTheme.paleBlue, Color.eznHex(0xD7EBFF)], startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(height: 110)
                .overlay(alignment: .leading) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("课程介绍").font(.system(size: 13, weight: .semibold))
                        Text(eznCourse.detail)
                            .font(.system(size: 11))
                            .foregroundStyle(EZNTheme.textSecondary)
                            .lineLimit(eznShowFullDescription ? nil : 3)
                        Button(eznShowFullDescription ? "收起" : "展开") {
                            withAnimation { eznShowFullDescription.toggle() }
                        }
                        .font(.system(size: 10, weight: .medium))
                        .foregroundStyle(EZNTheme.primary)
                    }
                    .padding(14)
                }
        }
        .padding(16)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private func eznUnitSection(_ eznUnit: EZNRecord) -> some View {
        let eznExpanded = eznExpandedUnits.contains(eznUnit.code)
        let eznLessons = eznStore.eznAll(.lesson)
            .filter { $0.eznValue("unitCode") == eznUnit.code }
            .sorted { $0.number < $1.number }
        return VStack(spacing: 0) {
            Button {
                withAnimation(.easeInOut(duration: 0.25)) {
                    if eznExpanded { eznExpandedUnits.remove(eznUnit.code) }
                    else { eznExpandedUnits.insert(eznUnit.code) }
                }
            } label: {
                HStack(spacing: 10) {
                    Text(eznUnit.subtitle)
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(width: 52, height: 30)
                        .background(EZNTheme.primary)
                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    VStack(alignment: .leading, spacing: 2) {
                        Text(eznUnit.title).font(.system(size: 14, weight: .semibold))
                        Text("\(eznLessons.count) 个课次").font(.system(size: 10)).foregroundStyle(EZNTheme.textSecondary)
                    }
                    Spacer()
                    Image(systemName: eznExpanded ? "chevron.up" : "chevron.down")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(EZNTheme.textSecondary)
                }
                .padding(14)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            NavigationLink(value: EZNAppRoute.eznUnit(eznUnit.code)) {
                HStack {
                    Image(systemName: "square.stack.3d.up.fill").foregroundStyle(EZNTheme.primary)
                    Text("查看单元介绍与资源").font(.system(size: 12))
                    Spacer()
                    Image(systemName: "chevron.right").font(.system(size: 10)).foregroundStyle(EZNTheme.textSecondary)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(EZNTheme.paleBlue.opacity(0.55))
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            if eznExpanded {
                ForEach(eznLessons) { eznLesson in
                    let eznClassroomCode = eznLesson.eznValue("classroomCode") ?? ""
                    NavigationLink(value: EZNAppRoute.eznLesson(eznLesson.code)) {
                        HStack(spacing: 10) {
                            Image(systemName: "circle.fill")
                                .font(.system(size: 8))
                                .foregroundStyle(eznLesson.status == "finished" ? EZNTheme.success : EZNTheme.textSecondary.opacity(0.4))
                            VStack(alignment: .leading, spacing: 3) {
                                Text("\(eznLesson.subtitle) - \(eznLesson.title)")
                                    .font(.system(size: 12, weight: .medium))
                                    .foregroundStyle(eznClassroomCode.isEmpty ? EZNTheme.textSecondary : EZNTheme.textPrimary)
                                Text(eznLessonClassTime(eznLesson))
                                    .font(.system(size: 9))
                                    .foregroundStyle(EZNTheme.textSecondary)
                            }
                            Spacer()
                            if eznClassroomCode.isEmpty {
                                Text("未排课").font(.system(size: 9)).foregroundStyle(EZNTheme.textSecondary)
                            }
                            Image(systemName: "chevron.right").font(.system(size: 9)).foregroundStyle(EZNTheme.textSecondary)
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    if eznLesson.id != eznLessons.last?.id { Divider().padding(.leading, 32) }
                }
            }
        }
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private func eznLessonClassTime(_ eznLesson: EZNRecord) -> String {
        guard let eznClassroom = eznStore.eznRecord(.classroom, eznLesson.eznValue("classroomCode") ?? ""),
              let eznDate = eznClassroom.date else { return "尚未安排上课时间" }
        return eznDate.eznFormat("yyyy-MM-dd EEE HH:mm")
    }
}

struct EZNUnitDetailScreen: View {
    let eznUnitCode: String
    @EnvironmentObject private var eznStore: EZNWorkspaceStore
    @State private var eznShowReport = false
    @State private var eznNotice: String?

    private var eznUnit: EZNRecord? { eznStore.eznRecord(.unit, eznUnitCode) }
    private var eznCourse: EZNRecord? {
        guard let eznUnit else { return nil }
        return eznStore.eznRecord(.course, eznUnit.eznValue("courseCode") ?? "")
    }
    private var eznLessons: [EZNRecord] {
        eznStore.eznAll(.lesson).filter { $0.eznValue("unitCode") == eznUnitCode }.sorted { $0.number < $1.number }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                if let eznUnit {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(eznCourse?.title ?? "课程").font(.system(size: 12)).foregroundStyle(EZNTheme.textSecondary)
                        Text(eznUnit.title).font(.system(size: 22, weight: .bold))
                        Text("学员：\(eznStore.eznSelectedStudentName)").font(.system(size: 12)).foregroundStyle(EZNTheme.textSecondary)
                        Text(eznUnit.detail).font(.system(size: 13)).foregroundStyle(EZNTheme.textSecondary).lineSpacing(4)
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

                    eznResourceBlock(eznTitle: "单元预览", eznIcon: "rectangle.stack.fill") {
                        HStack(spacing: 8) {
                            ForEach(0..<3) { eznIndex in
                                RoundedRectangle(cornerRadius: 8, style: .continuous)
                                    .fill(LinearGradient(
                                        colors: [Color.eznHex(0xB8D9FF), Color.eznHex(0xEAF4FF)],
                                        startPoint: .top, endPoint: .bottom
                                    ))
                                    .frame(height: 110)
                                    .overlay(
                                        VStack(spacing: 5) {
                                            Image(systemName: "book.pages").foregroundStyle(EZNTheme.primary)
                                            Text("预览 \(eznIndex + 1)").font(.system(size: 9)).foregroundStyle(EZNTheme.textSecondary)
                                        }
                                    )
                            }
                        }
                    }

                    eznResourceBlock(eznTitle: "Workbook", eznIcon: "doc.text.fill") {
                        ForEach(eznLessons.prefix(2)) { eznLesson in
                            HStack(spacing: 8) {
                                Image(systemName: "doc.richtext").foregroundStyle(EZNTheme.primary)
                                Text("\(eznLesson.title) 练习页").font(.system(size: 12))
                                Spacer()
                                Image(systemName: "arrow.down.circle").foregroundStyle(EZNTheme.primary)
                            }
                            .padding(.vertical, 6)
                        }
                    }

                    eznResourceBlock(eznTitle: "单元作业", eznIcon: "checklist") {
                        let eznFinished = eznLessons.allSatisfy { $0.status == "finished" }
                        HStack {
                            Image(systemName: eznFinished ? "checkmark.circle.fill" : "clock")
                                .foregroundStyle(eznFinished ? EZNTheme.success : EZNTheme.warning)
                            Text(eznFinished ? "已完成" : "未完成")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundStyle(eznFinished ? EZNTheme.success : EZNTheme.warning)
                            Spacer()
                            Text(eznFinished ? "继续保持，棒极了！" : "完成课次作业后即可解锁单元报告")
                                .font(.system(size: 10))
                                .foregroundStyle(EZNTheme.textSecondary)
                        }
                    }

                    eznResourceBlock(eznTitle: "单元系列 · Talk Show", eznIcon: "play.rectangle.fill") {
                        HStack(spacing: 10) {
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .fill(EZNTheme.primary.opacity(0.85))
                                .frame(width: 96, height: 58)
                                .overlay(Image(systemName: "play.fill").foregroundStyle(.white))
                            VStack(alignment: .leading, spacing: 3) {
                                Text("Let's talk about \(eznUnit.title.components(separatedBy: "·").last ?? "our world")")
                                    .font(.system(size: 12, weight: .medium))
                                Text("和外教一起回顾本单元重点").font(.system(size: 10)).foregroundStyle(EZNTheme.textSecondary)
                            }
                            Spacer()
                        }
                    }

                    Button {
                        let eznAllFinished = eznLessons.allSatisfy { $0.status == "finished" }
                        if eznAllFinished {
                            eznShowReport = true
                        } else {
                            eznNotice = "将在完成本单元最后一节课后解锁，请耐心等待"
                        }
                    } label: {
                        Text("查看单元报告")
                    }
                    .buttonStyle(EZNPrimaryButtonStyle())
                } else {
                    EZNEmptyState(eznIcon: "book.closed", eznTitle: "单元不存在")
                }
            }
            .padding(16)
        }
        .background(EZNTheme.pageBackground.ignoresSafeArea())
        .navigationTitle("单元详情")
        .navigationBarTitleDisplayMode(.inline)
        .eznToast($eznNotice)
        .sheet(isPresented: $eznShowReport) {
            EZNUnitReportSheet(eznUnit: eznUnit, eznLessons: eznLessons)
        }
    }

    private func eznResourceBlock<Content: View>(eznTitle: String, eznIcon: String, @ViewBuilder eznContent: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 6) {
                Image(systemName: eznIcon).foregroundStyle(EZNTheme.primary)
                Text(eznTitle).font(.system(size: 14, weight: .semibold))
            }
            eznContent()
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}

struct EZNUnitReportSheet: View {
    let eznUnit: EZNRecord?
    let eznLessons: [EZNRecord]
    @Environment(\.dismiss) private var eznDismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    Text(eznUnit?.title ?? "单元报告")
                        .font(.system(size: 18, weight: .bold))
                    HStack(spacing: 12) {
                        eznStat("课次", "\(eznLessons.count)", EZNTheme.primary)
                        eznStat("课堂", "\(eznLessons.filter { $0.status == "finished" }.count)", EZNTheme.success)
                        eznStat("掌握度", "88%", EZNTheme.warning)
                    }
                    VStack(alignment: .leading, spacing: 8) {
                        Text("学习建议").font(.system(size: 14, weight: .semibold))
                        Text("孩子在本单元能主动使用核心句型表达，建议在家继续用 This is my ... 介绍家人，并复习 father、mother 的发音。")
                            .font(.system(size: 12))
                            .foregroundStyle(EZNTheme.textSecondary)
                            .lineSpacing(4)
                    }
                    .padding(14)
                    .background(EZNTheme.pageBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
                .padding(16)
            }
            .navigationTitle("单元报告")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("完成") { eznDismiss() } }
            }
        }
    }

    private func eznStat(_ eznTitle: String, _ eznValue: String, _ eznColor: Color) -> some View {
        VStack(spacing: 4) {
            Text(eznValue).font(.system(size: 22, weight: .bold)).foregroundStyle(eznColor)
            Text(eznTitle).font(.system(size: 10)).foregroundStyle(EZNTheme.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(12)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

struct EZNLessonDetailScreen: View {
    let eznLessonCode: String
    @EnvironmentObject private var eznStore: EZNWorkspaceStore
    @EnvironmentObject private var eznMembership: EZNMembershipStore
    @State private var eznShowReplay = false
    @State private var eznNotice: String?

    private var eznLesson: EZNRecord? { eznStore.eznRecord(.lesson, eznLessonCode) }
    private var eznClassroom: EZNRecord? {
        guard let eznLesson else { return nil }
        return eznStore.eznRecord(.classroom, eznLesson.eznValue("classroomCode") ?? "")
    }
    private var eznHomeworks: [EZNRecord] {
        guard let eznClassroom else { return [] }
        return eznStore.eznHomeworks(eznClassroomCode: eznClassroom.code)
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 14) {
                    if let eznLesson, let eznClassroom {
                        eznHeader(eznLesson, eznClassroom)
                        eznInfoBlock(eznTitle: "课次介绍", eznText: eznLesson.detail)
                        eznWordsBlock(eznLesson)
                        eznInfoBlock(eznTitle: "学习目标", eznText: "能够理解并运用本课核心词汇，在情境中完成简单对话；敢于开口表达，建立学习自信。")
                        eznInfoBlock(eznTitle: "语法重点", eznText: eznLesson.eznValue("grammar") ?? "This is my ...")
                        eznResourceBlock
                        if eznClassroom.status == "finished" {
                            eznHomeworkEntry
                        }
                    } else {
                        EZNEmptyState(eznIcon: "book", eznTitle: "课次不存在")
                    }
                }
                .padding(16)
                .padding(.bottom, 90)
            }
            .background(EZNTheme.pageBackground.ignoresSafeArea())
            if let eznClassroom, eznClassroom.status == "finished" {
                eznActionBar(eznClassroom)
            }
        }
        .navigationTitle("课次详情")
        .navigationBarTitleDisplayMode(.inline)
        .eznToast($eznNotice)
        .sheet(isPresented: $eznShowReplay) {
            NavigationStack {
                EZNReplayScreen(eznClassroomCode: eznClassroom?.code ?? "", eznShowsCloseButton: true)
            }
        }
    }

    private func eznHeader(_ eznLesson: EZNRecord, _ eznClassroom: EZNRecord) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(eznClassroom.subtitle).font(.system(size: 11)).foregroundStyle(EZNTheme.primary)
                    Text(eznLesson.title).font(.system(size: 22, weight: .bold))
                    Text("课次 \(Int(eznLesson.number)) · \(eznClassroom.eznValue("teacher") ?? "Emma") 老师")
                        .font(.system(size: 11)).foregroundStyle(EZNTheme.textSecondary)
                }
                Spacer()
                EZNAvatar(eznName: eznClassroom.eznValue("teacher") ?? "Emma", eznSize: 44)
            }
            HStack(spacing: 12) {
                Label((eznClassroom.date ?? Date()).eznFormat("M月d日 EEE HH:mm"), systemImage: "clock")
                Label(eznClassroom.status == "finished" ? "已完成" : "待上课", systemImage: "checkmark.seal")
                Spacer()
                Label(eznStore.eznSelectedStudentName, systemImage: "person")
            }
            .font(.system(size: 11))
            .foregroundStyle(EZNTheme.textSecondary)
        }
        .padding(16)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private func eznInfoBlock(eznTitle: String, eznText: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(eznTitle).font(.system(size: 14, weight: .semibold))
            Text(eznText).font(.system(size: 12)).foregroundStyle(EZNTheme.textSecondary).lineSpacing(4)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private func eznWordsBlock(_ eznLesson: EZNRecord) -> some View {
        let eznWords = (eznLesson.eznValue("words") ?? "").components(separatedBy: ",")
        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("核心词").font(.system(size: 14, weight: .semibold))
                Spacer()
                Text("\(eznWords.count) 个").font(.system(size: 10)).foregroundStyle(EZNTheme.textSecondary)
            }
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 84), spacing: 8)], alignment: .leading, spacing: 8) {
                ForEach(eznWords, id: \.self) { eznWord in
                    Text(eznWord)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(EZNTheme.primary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 9)
                        .background(EZNTheme.paleBlue)
                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                }
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private var eznResourceBlock: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("课次资料").font(.system(size: 14, weight: .semibold))
            ForEach(["课堂讲义.pdf", "核心词闪卡.pdf"], id: \.self) { eznName in
                HStack {
                    Image(systemName: "doc.fill").foregroundStyle(EZNTheme.primary)
                    Text(eznName).font(.system(size: 12))
                    Spacer()
                    Image(systemName: "arrow.down.circle").foregroundStyle(EZNTheme.textSecondary)
                }
                .padding(.vertical, 4)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private var eznHomeworkEntry: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("课堂作业").font(.system(size: 14, weight: .semibold))
            if eznHomeworks.isEmpty {
                Text("本节课暂无作业").font(.system(size: 12)).foregroundStyle(EZNTheme.textSecondary)
            } else {
                ForEach(eznHomeworks) { eznHomework in
                    NavigationLink(value: EZNAppRoute.eznHomework(eznClassroom?.code ?? "")) {
                        HStack {
                            Image(systemName: eznHomework.status == "unfinished" ? "square.and.arrow.up" : "doc.text.magnifyingglass")
                                .foregroundStyle(EZNTheme.primary)
                            Text(eznHomework.title).font(.system(size: 12))
                            Spacer()
                            Text(eznHomework.status == "unfinished" ? "去上传" : "查看")
                                .font(.system(size: 11)).foregroundStyle(EZNTheme.primary)
                        }
                        .padding(.vertical, 5)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private func eznActionBar(_ eznClassroom: EZNRecord) -> some View {
        HStack(spacing: 8) {
            NavigationLink(value: EZNAppRoute.eznHomework(eznClassroom.code)) {
                Text(eznHomeworks.first(where: { $0.status == "unfinished" }) == nil ? "查看作业" : "上传作业")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(EZNTheme.primary)
                    .frame(maxWidth: .infinity).frame(height: 40)
                    .background(EZNTheme.paleBlue)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            }
            .buttonStyle(.plain)
            Button("课后报告") { eznNotice = "课后报告已生成，可在学习中心查看" }
                .font(.system(size: 12, weight: .medium)).foregroundStyle(EZNTheme.primary)
                .frame(maxWidth: .infinity).frame(height: 40)
                .background(EZNTheme.paleBlue)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            Button {
                eznMembership.eznRequestPremium {
                    eznShowReplay = true
                }
            } label: {
                HStack(spacing: 4) {
                    Text("课堂回放")
                    if !eznMembership.eznIsEntitled {
                        Image(systemName: "crown.fill").font(.system(size: 9))
                    }
                }
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity).frame(height: 40)
                .background(EZNTheme.primary)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 16)
        .padding(.top, 10)
        .padding(.bottom, 8)
        .background(.white.shadow(.drop(color: .black.opacity(0.06), radius: 8, y: -3)))
    }
}

struct EZNReplayScreen: View {
    let eznClassroomCode: String
    var eznShowsCloseButton: Bool = false
    @EnvironmentObject private var eznStore: EZNWorkspaceStore
    @EnvironmentObject private var eznMembership: EZNMembershipStore
    @Environment(\.dismiss) private var eznDismiss
    @State private var eznPlaying = false
    @State private var eznProgress: Double = 0
    @State private var eznSynthesizer = AVSpeechSynthesizer()
    @State private var eznTimer: Timer?
    @State private var eznNotice: String?
    @State private var eznUnlocked = false

    private var eznClassroom: EZNRecord? { eznStore.eznRecord(.classroom, eznClassroomCode) }
    private var eznAvailable: Bool {
        let eznReplay = eznClassroom?.eznValue("replay") ?? "pending"
        if eznReplay == "expired" { return false }
        if let eznValue = Double(eznReplay), eznValue > 0 {
            return eznValue > Date().timeIntervalSince1970
        }
        return eznReplay == "available" || eznReplay == "pending"
    }

    var body: some View {
        VStack(spacing: 0) {
            if !eznMembership.eznIsEntitled && !eznUnlocked {
                VStack(spacing: 14) {
                    Image(systemName: "crown.fill").font(.system(size: 40)).foregroundStyle(EZNTheme.gold)
                    Text("课堂回放为会员专属").font(.system(size: 19, weight: .semibold))
                    Text("开通会员后可无限次回看课堂内容").font(.system(size: 12)).foregroundStyle(EZNTheme.textSecondary)
                    Button("开通会员") {
                        eznMembership.eznRequestPremium { eznUnlocked = true }
                    }
                    .buttonStyle(EZNPrimaryButtonStyle())
                    .padding(.horizontal, 40)
                }
                .frame(maxHeight: .infinity)
            } else if eznClassroom?.eznValue("replay") == "expired" {
                EZNEmptyState(eznIcon: "clock.badge.exclamationmark", eznTitle: "回放已过期", eznMessage: "回放有效期已结束，无法继续观看")
            } else if !eznAvailable {
                EZNEmptyState(eznIcon: "hourglass", eznTitle: "回放生成中", eznMessage: "课堂回放将在课后 24 小时内生成，请稍后查看")
            } else {
                ZStack {
                    LinearGradient(colors: [Color.eznHex(0x062A4E), Color.eznHex(0x0A4D8C)], startPoint: .top, endPoint: .bottom)
                    VStack(spacing: 18) {
                        Image(systemName: eznPlaying ? "waveform" : "play.circle.fill")
                            .font(.system(size: 70))
                            .foregroundStyle(.white.opacity(0.9))
                            .scaleEffect(eznPlaying ? 1.06 : 1)
                            .animation(.easeInOut(duration: 0.7).repeatForever(autoreverses: true), value: eznPlaying)
                        Text(eznClassroom?.title ?? "课堂回放")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundStyle(.white)
                        Text(eznClassroom?.subtitle ?? "")
                            .font(.system(size: 12))
                            .foregroundStyle(.white.opacity(0.65))
                        Capsule()
                            .fill(.white.opacity(0.2))
                            .frame(height: 5)
                            .overlay(alignment: .leading) {
                                Capsule().fill(EZNTheme.secondaryBlue)
                                    .frame(width: max(4, 300 * eznProgress))
                            }
                            .padding(.horizontal, 40)
                        Button {
                            eznTogglePlayback()
                        } label: {
                            Label(eznPlaying ? "暂停回放" : "播放课堂回放", systemImage: eznPlaying ? "pause.fill" : "play.fill")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundStyle(EZNTheme.primary)
                                .padding(.horizontal, 20)
                                .padding(.vertical, 11)
                                .background(.white)
                                .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                        Text("回放内容为课堂学习摘要，完整视频以课堂服务为准")
                            .font(.system(size: 10))
                            .foregroundStyle(.white.opacity(0.5))
                    }
                }
                .frame(maxHeight: .infinity)
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                .padding(16)

                VStack(alignment: .leading, spacing: 10) {
                    Text("本课回顾").font(.system(size: 14, weight: .semibold))
                    Text("课堂重点：\(eznStore.eznRecord(.lesson, eznClassroom?.eznValue("lessonCode") ?? "")?.detail ?? "核心词汇与句型练习")")
                        .font(.system(size: 12))
                        .foregroundStyle(EZNTheme.textSecondary)
                        .lineSpacing(4)
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(.white)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .padding(.horizontal, 16)
                .padding(.bottom, 16)
            }
        }
        .background(EZNTheme.pageBackground.ignoresSafeArea())
        .navigationTitle("课堂回放")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                if eznShowsCloseButton {
                    Button("关闭") {
                        eznStop()
                        eznDismiss()
                    }
                }
            }
        }
        .onDisappear { eznStop() }
        .eznToast($eznNotice)
    }

    private func eznTogglePlayback() {
        if eznPlaying {
            eznSynthesizer.stopSpeaking(at: .immediate)
            eznPlaying = false
            eznTimer?.invalidate()
            return
        }
        do {
            let eznSession = AVAudioSession.sharedInstance()
            try eznSession.setCategory(.playback, mode: .spokenAudio)
            try eznSession.setActive(true)
            let eznUtterance = AVSpeechUtterance(string: "Welcome back. In this lesson, we practiced greeting friends and introducing our family. Great job today!")
            eznUtterance.voice = AVSpeechSynthesisVoice(language: "en-US")
            eznUtterance.rate = 0.45
            eznSynthesizer.speak(eznUtterance)
            eznPlaying = true
            eznProgress = 0
            eznTimer?.invalidate()
            eznTimer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { _ in
                Task { @MainActor in
                    eznProgress = min(1, eznProgress + 0.02)
                    if eznProgress >= 1 {
                        eznPlaying = false
                        eznTimer?.invalidate()
                    }
                }
            }
        } catch {
            eznNotice = "回放播放失败：\(error.localizedDescription)"
        }
    }

    private func eznStop() {
        eznSynthesizer.stopSpeaking(at: .immediate)
        eznTimer?.invalidate()
        eznPlaying = false
    }
}
