// Architecture: EventDrivenState
// Layer: Presentation

import SwiftUI

struct EZNLearningScreen: View {
    @EnvironmentObject private var eznStore: EZNWorkspaceStore
    @StateObject private var eznAudio = EZNLearningAudioPlayer()
    @State private var eznSelectedStudentCode: String?
    @State private var eznShowStudents = false
    @State private var eznFeedbackReport: EZNRecord?
    @State private var eznPlayingReport: EZNRecord?
    @State private var eznToastMessage: String?
    @State private var eznLoaded = false

    private var eznSelectedStudentName: String {
        guard let eznSelectedStudentCode else { return "全部学员" }
        return eznStore.eznRecord(.student, eznSelectedStudentCode)?.title ?? "学员"
    }

    private var eznReports: [EZNRecord] {
        let eznAll = eznStore.eznAll(.learningReport).sorted { ($0.date ?? .distantPast) > ($1.date ?? .distantPast) }
        guard let eznSelectedStudentCode else { return eznAll }
        return eznAll.filter { ($0.eznValue("studentCode") ?? "STU-001") == eznSelectedStudentCode }
    }

    private var eznGroupedReports: [(String, [EZNRecord])] {
        let eznGroups = Dictionary(grouping: eznReports) { ($0.date ?? Date()).eznDayString() }
        return eznGroups.keys.sorted(by: >).map { ($0, eznGroups[$0] ?? []) }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                eznHero
                if !eznLoaded {
                    ProgressView("加载中...")
                        .padding(.top, 40)
                } else if eznReports.isEmpty {
                    EZNEmptyState(eznIcon: "sparkles", eznTitle: "暂无学习动态", eznMessage: "完成课堂与作业后，学习动态会出现在这里")
                } else {
                    ForEach(eznGroupedReports, id: \.0) { eznGroup in
                        VStack(spacing: 10) {
                            HStack(spacing: 8) {
                                Text(eznGroup.0).font(.system(size: 12, weight: .medium)).foregroundStyle(EZNTheme.textSecondary)
                                Rectangle().fill(EZNTheme.divider).frame(height: 1)
                            }
                            ForEach(eznGroup.1) { eznReport in
                                eznReportCard(eznReport)
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 24)
        }
        .background(EZNTheme.pageBackground.ignoresSafeArea())
        .navigationBarHidden(true)
        .sheet(isPresented: $eznShowStudents) {
            EZNLearningStudentSheet(eznSelectedCode: $eznSelectedStudentCode)
        }
        .sheet(item: $eznFeedbackReport) { eznReport in
            EZNFeedbackRatingSheet(eznReport: eznReport)
        }
        .sheet(item: $eznPlayingReport) { eznReport in
            EZNPracticePlayerSheet(eznReport: eznReport, eznAudio: eznAudio)
        }
        .eznToast($eznToastMessage)
        .task {
            try? await Task.sleep(nanoseconds: 350_000_000)
            eznLoaded = true
        }
        .onChange(of: eznSelectedStudentCode) { _ in
            eznAudio.eznStop()
        }
    }

    private var eznHero: some View {
        ZStack {
            LinearGradient(colors: [EZNTheme.lightPurple, Color.eznHex(0xDCE6FF)], startPoint: .topLeading, endPoint: .bottomTrailing)
            Circle().fill(.white.opacity(0.35)).frame(width: 180).offset(x: 130, y: -60)
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("学习中心").font(.system(size: 24, weight: .bold)).foregroundStyle(EZNTheme.textPrimary)
                        Text("记录每一次课堂与成长").font(.system(size: 11)).foregroundStyle(EZNTheme.textSecondary)
                    }
                    Spacer()
                    Button {
                        eznShowStudents = true
                    } label: {
                        HStack(spacing: 4) {
                            EZNAvatar(eznName: eznSelectedStudentName, eznSize: 38)
                            Image(systemName: "arrow.triangle.2.circlepath")
                                .font(.system(size: 10, weight: .bold))
                                .foregroundStyle(.white)
                                .frame(width: 18, height: 18)
                                .background(EZNTheme.success)
                                .clipShape(Circle())
                        }
                    }
                    .buttonStyle(.plain)
                    .disabled(eznStore.eznStudents.count <= 1)
                }
                HStack(spacing: 6) {
                    Image(systemName: "seal.fill").foregroundStyle(EZNTheme.primary)
                    Text(eznSelectedStudentCode == nil ? "全部学员" : eznSelectedStudentName)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(EZNTheme.primary)
                }
                .padding(.horizontal, 9).padding(.vertical, 5)
                .background(.white.opacity(0.7))
                .clipShape(Capsule())
            }
            .padding(16)
        }
        .frame(height: 138)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .padding(.top, 6)
    }

    private func eznReportCard(_ eznReport: EZNRecord) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text(eznReport.title).font(.system(size: 15, weight: .semibold))
                    Text(eznReport.subtitle).font(.system(size: 10)).foregroundStyle(EZNTheme.textSecondary)
                }
                Spacer()
                EZNTag(
                    eznText: eznReport.status == "classroom" ? "课堂报告" : (eznReport.status == "practice" ? "练习报告" : "作业报告"),
                    eznForeground: EZNTheme.primary,
                    eznBackground: EZNTheme.paleBlue
                )
            }
            NavigationLink(value: EZNAppRoute.eznLearningReport(eznReport.code)) {
                ZStack(alignment: .bottomLeading) {
                    LinearGradient(
                        colors: eznReport.status == "homework"
                            ? [Color.eznHex(0xB7D5FF), Color.eznHex(0xE8F2FF)]
                            : [Color.eznHex(0xE5F2FF), Color.eznHex(0xF6FAFF)],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    )
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Image(systemName: eznReport.status == "classroom" ? "person.2.fill" : (eznReport.status == "practice" ? "waveform" : "doc.text.fill"))
                                .font(.system(size: 24))
                                .foregroundStyle(EZNTheme.primary)
                            Text(eznReport.detail)
                                .font(.system(size: 11))
                                .foregroundStyle(EZNTheme.textSecondary)
                                .lineLimit(2)
                        }
                        Spacer()
                        Image(systemName: "chevron.right.circle.fill")
                            .font(.system(size: 24))
                            .foregroundStyle(EZNTheme.primary.opacity(0.7))
                    }
                    .padding(16)
                }
                .frame(height: 118)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            if eznReport.status == "practice" {
                HStack(spacing: 8) {
                    Button {
                        eznAudio.eznToggle(eznID: "\(eznReport.code)-example", eznResource: "audio-sample")
                    } label: {
                        Label(eznAudio.eznPlayingID == "\(eznReport.code)-example" ? "暂停示范" : "示范音频", systemImage: eznAudio.eznPlayingID == "\(eznReport.code)-example" ? "pause.circle.fill" : "play.circle.fill")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(EZNTheme.primary)
                            .frame(maxWidth: .infinity).padding(.vertical, 8)
                            .background(EZNTheme.paleBlue).clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                    .buttonStyle(.plain)
                    Button {
                        eznAudio.eznToggle(eznID: "\(eznReport.code)-student", eznResource: "audio-student")
                    } label: {
                        Label(eznAudio.eznPlayingID == "\(eznReport.code)-student" ? "暂停录音" : "学员录音", systemImage: eznAudio.eznPlayingID == "\(eznReport.code)-student" ? "pause.circle.fill" : "mic.circle.fill")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(EZNTheme.primary)
                            .frame(maxWidth: .infinity).padding(.vertical, 8)
                            .background(EZNTheme.paleBlue).clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                    .buttonStyle(.plain)
                    Button {
                        eznFeedbackReport = eznReport
                    } label: {
                        Label("反馈", systemImage: "star.bubble")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(EZNTheme.warning)
                            .frame(width: 64).padding(.vertical, 8)
                            .background(EZNTheme.lightWarning).clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                    .buttonStyle(.plain)
                }
                eznStars(Int(eznReport.eznValue("stars") ?? "0") ?? 0)
            } else {
                HStack(spacing: 8) {
                    NavigationLink(value: EZNAppRoute.eznLearningReport(eznReport.code)) {
                        Text("查看详情")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(EZNTheme.primary)
                            .padding(.vertical, 7)
                            .frame(maxWidth: .infinity)
                            .background(EZNTheme.paleBlue)
                            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    Button("反馈评分") {
                        eznFeedbackReport = eznReport
                    }
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(EZNTheme.warning)
                    .padding(.vertical, 7)
                    .frame(maxWidth: .infinity)
                    .background(EZNTheme.lightWarning)
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(14)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private func eznStars(_ eznValue: Int) -> some View {
        let eznClamped = max(0, min(3, eznValue))
        return HStack(spacing: 4) {
            ForEach(1...3, id: \.self) { eznIndex in
                Image(systemName: eznIndex <= eznClamped ? "star.fill" : "star")
                    .font(.system(size: 12))
                    .foregroundStyle(eznIndex <= eznClamped ? EZNTheme.star : EZNTheme.starGray)
            }
            Text("\(eznClamped) 星").font(.system(size: 10)).foregroundStyle(EZNTheme.textSecondary)
        }
        .accessibilityLabel("\(eznClamped) 星")
    }
}

struct EZNLearningStudentSheet: View {
    @Binding var eznSelectedCode: String?
    @EnvironmentObject private var eznStore: EZNWorkspaceStore
    @Environment(\.dismiss) private var eznDismiss

    var body: some View {
        NavigationStack {
            List {
                Button {
                    eznSelectedCode = nil
                    eznDismiss()
                } label: {
                    HStack {
                        Image(systemName: "person.3.fill").foregroundStyle(EZNTheme.primary)
                        Text("全部学员")
                        Spacer()
                        if eznSelectedCode == nil {
                            Image(systemName: "checkmark.circle.fill").foregroundStyle(EZNTheme.primary)
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                ForEach(eznStore.eznStudents) { eznStudent in
                    Button {
                        eznSelectedCode = eznStudent.code
                        eznDismiss()
                    } label: {
                        HStack(spacing: 12) {
                            EZNAvatar(eznName: eznStudent.title, eznSize: 36)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(eznStudent.title)
                                Text(eznStudent.subtitle).font(.system(size: 11)).foregroundStyle(EZNTheme.textSecondary)
                            }
                            Spacer()
                            if eznSelectedCode == eznStudent.code {
                                Image(systemName: "checkmark.circle.fill").foregroundStyle(EZNTheme.primary)
                            }
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
            .navigationTitle("选择学员")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

struct EZNPracticePlayerSheet: View {
    let eznReport: EZNRecord
    @ObservedObject var eznAudio: EZNLearningAudioPlayer
    @Environment(\.dismiss) private var eznDismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Text(eznReport.title).font(.system(size: 22, weight: .bold))
                Text(eznReport.eznValue("question") ?? "Hello! Good morning!").font(.system(size: 18, weight: .medium)).foregroundStyle(EZNTheme.primary)
                HStack(spacing: 16) {
                    Button {
                        eznAudio.eznToggle(eznID: "\(eznReport.code)-example", eznResource: "audio-sample")
                    } label: {
                        VStack(spacing: 5) {
                            Image(systemName: "speaker.wave.2.fill").font(.system(size: 26))
                            Text("示范音频").font(.system(size: 11))
                        }
                        .foregroundStyle(EZNTheme.primary)
                        .frame(width: 100, height: 90)
                        .background(EZNTheme.paleBlue)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    Button {
                        eznAudio.eznToggle(eznID: "\(eznReport.code)-student", eznResource: "audio-student")
                    } label: {
                        VStack(spacing: 5) {
                            Image(systemName: "mic.fill").font(.system(size: 26))
                            Text("学员录音").font(.system(size: 11))
                        }
                        .foregroundStyle(EZNTheme.primary)
                        .frame(width: 100, height: 90)
                        .background(EZNTheme.paleBlue)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
                Text("音频条宽度：\(Int(min(100, 40 + 12)))%")
                    .font(.system(size: 10)).foregroundStyle(EZNTheme.textSecondary)
                HStack(spacing: 6) {
                    ForEach(1...3, id: \.self) { eznIndex in
                        Image(systemName: eznIndex <= Int(eznReport.eznValue("stars") ?? "0") ?? 0 ? "star.fill" : "star")
                            .font(.system(size: 24))
                            .foregroundStyle(eznIndex <= Int(eznReport.eznValue("stars") ?? "0") ?? 0 ? EZNTheme.star : EZNTheme.starGray)
                    }
                }
                Text(eznReport.detail).font(.system(size: 12)).foregroundStyle(EZNTheme.textSecondary).multilineTextAlignment(.center).padding(.horizontal, 24)
                Spacer()
            }
            .padding(20)
            .navigationTitle("练习详情")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("完成") { eznDismiss() } } }
        }
        .presentationDetents([.medium])
    }
}

struct EZNFeedbackRatingSheet: View {
    let eznReport: EZNRecord
    @EnvironmentObject private var eznStore: EZNWorkspaceStore
    @Environment(\.dismiss) private var eznDismiss
    @State private var eznRatings: [String: Int] = [:]
    private let eznDimensions = ["专注度", "热情度", "听力", "口语", "阅读", "写作"]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    Text("为本次学习体验评分").font(.system(size: 19, weight: .bold))
                    ForEach(eznDimensions, id: \.self) { eznDimension in
                        HStack {
                            Text(eznDimension).font(.system(size: 13))
                            Spacer()
                            ForEach(1...5, id: \.self) { eznScore in
                                Button {
                                    eznRatings[eznDimension] = eznScore
                                } label: {
                                    Image(systemName: eznScore <= (eznRatings[eznDimension] ?? 0) ? "star.fill" : "star")
                                        .foregroundStyle(eznScore <= (eznRatings[eznDimension] ?? 0) ? EZNTheme.star : EZNTheme.starGray)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(12)
                        .background(EZNTheme.pageBackground)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    }
                }
                .padding(16)
            }
            .navigationTitle("反馈评分")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("关闭") { eznDismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("提交") {
                        let eznText = eznDimensions.compactMap { eznKey in
                            eznRatings[eznKey].map { "\(eznKey):\($0)" }
                        }.joined(separator: ",")
                        Task {
                            _ = await eznStore.eznUpdate(.learningReport, eznReport.code, eznSuccessNotice: "感谢您的反馈") { eznRecord in
                                eznRecord.metadata["rating"] = eznText
                            }
                            eznDismiss()
                        }
                    }
                    .disabled(eznRatings.count < eznDimensions.count)
                }
            }
        }
        .presentationDetents([.large])
    }
}

struct EZNLearningReportDetailScreen: View {
    let eznReportCode: String
    @EnvironmentObject private var eznStore: EZNWorkspaceStore
    @State private var eznShowTest = false
    @State private var eznShowWrong = false
    @State private var eznShowFeedback = false
    @State private var eznNotice: String?
    @State private var eznShowImageViewer = false
    @State private var eznViewerTitle = ""

    private var eznReport: EZNRecord? { eznStore.eznAll(.learningReport).first { $0.code == eznReportCode } }

    private var eznAccuracy: Int {
        guard let eznValue = Double(eznReport?.eznValue("correctRate") ?? "0"), eznValue.isFinite else { return 0 }
        return eznValue <= 1 ? Int((100 * eznValue).rounded()) : Int(eznValue.rounded())
    }

    var body: some View {
        ScrollView {
            if let eznReport {
                VStack(spacing: 14) {
                    ZStack(alignment: .bottomLeading) {
                        LinearGradient(colors: [EZNTheme.primary, Color.eznHex(0x2C7BC4)], startPoint: .topLeading, endPoint: .bottomTrailing)
                        VStack(alignment: .leading, spacing: 5) {
                            Text(eznReport.title).font(.system(size: 22, weight: .bold)).foregroundStyle(.white)
                            Text(eznReport.subtitle).font(.system(size: 11)).foregroundStyle(.white.opacity(0.75))
                            HStack(spacing: 16) {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("\(eznAccuracy)%").font(.system(size: 28, weight: .bold)).foregroundStyle(.white)
                                    Text("正确率").font(.system(size: 10)).foregroundStyle(.white.opacity(0.7))
                                }
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("\(max(0, min(3, Int(eznReport.eznValue("stars") ?? "0") ?? 0))) 星").font(.system(size: 28, weight: .bold)).foregroundStyle(EZNTheme.gold)
                                    Text("语音测评").font(.system(size: 10)).foregroundStyle(.white.opacity(0.7))
                                }
                            }
                            .padding(.top, 4)
                        }
                        .padding(18)
                    }
                    .frame(height: 190)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))

                    Text(eznAccuracy == 100 ? "掌握得非常棒！" : "要及时复习薄弱知识点哦！")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(eznAccuracy == 100 ? EZNTheme.success : EZNTheme.warning)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    if eznReport.status == "homework" {
                        eznImageSection("手册原图", eznIcon: "book.pages", eznColors: [Color.eznHex(0xD9ECFF), Color.eznHex(0xEFF8FF)])
                        eznImageSection("学生作业", eznIcon: "square.and.pencil", eznColors: [Color.eznHex(0xFFF3D9), Color.eznHex(0xFFFBF2)])
                        VStack(alignment: .leading, spacing: 6) {
                            Text("批改内容").font(.system(size: 14, weight: .semibold))
                            Text(eznReport.detail)
                                .font(.system(size: 12))
                                .foregroundStyle(EZNTheme.textSecondary)
                                .lineSpacing(4)
                            Text("建议：复习 father / mother 的书写，并尝试用完整句子介绍家人。")
                                .font(.system(size: 12))
                                .foregroundStyle(EZNTheme.textSecondary)
                                .lineSpacing(4)
                        }
                        .padding(14)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    } else {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("知识点掌握").font(.system(size: 14, weight: .semibold))
                            ForEach(["日常问候", "家庭成员", "发音语调"], id: \.self) { eznPoint in
                                HStack {
                                    Text(eznPoint).font(.system(size: 12))
                                    Spacer()
                                    ProgressView(value: eznPoint == "发音语调" ? 0.72 : 0.9)
                                        .tint(EZNTheme.primary)
                                        .frame(width: 120)
                                }
                            }
                        }
                        .padding(14)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }

                    HStack(spacing: 8) {
                        Button("查看报告") { eznShowTest = true }
                            .buttonStyle(EZNOutlineButtonStyle())
                        Button("反馈评分") { eznShowFeedback = true }
                            .buttonStyle(EZNPrimaryButtonStyle())
                    }
                    if eznReport.status == "practice" {
                        Button("查看错题") { eznShowWrong = true }
                            .buttonStyle(EZNOutlineButtonStyle())
                    }
                }
                .padding(16)
            } else {
                EZNEmptyState(eznIcon: "doc.text.magnifyingglass", eznTitle: "作业详情不存在", eznMessage: "请返回学习中心后重试")
            }
        }
        .background(EZNTheme.pageBackground.ignoresSafeArea())
        .navigationTitle("报告详情")
        .navigationBarTitleDisplayMode(.inline)
        .eznToast($eznNotice)
        .sheet(isPresented: $eznShowTest) {
            if let eznReport {
                EZNTestPanelSheet(eznReport: eznReport, eznAccuracy: eznAccuracy)
            }
        }
        .sheet(isPresented: $eznShowWrong) {
            EZNWrongQuestionSheet()
        }
        .sheet(isPresented: $eznShowFeedback) {
            if let eznReport { EZNFeedbackRatingSheet(eznReport: eznReport) }
        }
        .sheet(isPresented: $eznShowImageViewer) {
            EZNGalleryViewerSheet(eznTitle: eznViewerTitle)
        }
    }

    private func eznImageSection(_ eznTitle: String, eznIcon: String, eznColors: [Color]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(eznTitle).font(.system(size: 14, weight: .semibold))
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(0..<2) { eznIndex in
                        Button {
                            eznViewerTitle = "\(eznTitle) \(eznIndex + 1)"
                            eznShowImageViewer = true
                        } label: {
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .fill(LinearGradient(colors: eznColors, startPoint: .top, endPoint: .bottom))
                                .frame(width: 104, height: 124)
                                .overlay(
                                    VStack(spacing: 6) {
                                        Image(systemName: eznIcon).font(.system(size: 26)).foregroundStyle(EZNTheme.primary)
                                        Text("\(eznTitle) \(eznIndex + 1)").font(.system(size: 9)).foregroundStyle(EZNTheme.textSecondary)
                                    }
                                )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}

struct EZNTestPanelSheet: View {
    let eznReport: EZNRecord
    let eznAccuracy: Int
    @Environment(\.dismiss) private var eznDismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                Text(eznReport.title).font(.system(size: 20, weight: .bold))
                Text("\(eznAccuracy)%").font(.system(size: 38, weight: .bold)).foregroundStyle(EZNTheme.primary)
                Text(eznAccuracy < 80 ? "答题正确率\(eznAccuracy)，建议重点复习本节课学习知识点哦！" : (eznAccuracy == 100 ? "掌握得非常棒！" : "整体不错，及时复习薄弱知识点哦！"))
                    .font(.system(size: 13))
                    .foregroundStyle(EZNTheme.textSecondary)
                    .multilineTextAlignment(.center)
                Spacer()
            }
            .padding(20)
            .navigationTitle("随堂测试")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("关闭") { eznDismiss() } } }
        }
        .presentationDetents([.medium])
    }
}

struct EZNWrongQuestionSheet: View {
    @Environment(\.dismiss) private var eznDismiss
    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 110), spacing: 10)], spacing: 10) {
                    ForEach(0..<4) { eznIndex in
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(LinearGradient(colors: [EZNTheme.lightDanger, Color.white], startPoint: .top, endPoint: .bottom))
                            .frame(height: 120)
                            .overlay(
                                VStack(spacing: 6) {
                                    Image(systemName: "xmark.circle").font(.system(size: 24)).foregroundStyle(EZNTheme.danger)
                                    Text("错题 \(eznIndex + 1)").font(.system(size: 10)).foregroundStyle(EZNTheme.textSecondary)
                                }
                            )
                    }
                }
                .padding(16)
            }
            .navigationTitle("错题查看")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("关闭") { eznDismiss() } } }
        }
    }
}


struct EZNGalleryViewerSheet: View {
    let eznTitle: String
    @Environment(\.dismiss) private var eznDismiss

    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()
                VStack(spacing: 16) {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(LinearGradient(colors: [Color.eznHex(0xD9ECFF), Color.eznHex(0xF6FAFF)], startPoint: .top, endPoint: .bottom))
                        .frame(width: 300, height: 380)
                        .overlay(
                            VStack(spacing: 10) {
                                Image(systemName: "doc.text.image").font(.system(size: 58)).foregroundStyle(EZNTheme.primary)
                                Text(eznTitle).font(.system(size: 14, weight: .medium))
                                Text("学习报告图片预览").font(.system(size: 11)).foregroundStyle(EZNTheme.textSecondary)
                            }
                        )
                    Text("图片查看器").font(.system(size: 12)).foregroundStyle(.white.opacity(0.6))
                }
            }
            .navigationTitle(eznTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("关闭") { eznDismiss() }
                }
            }
        }
    }
}
