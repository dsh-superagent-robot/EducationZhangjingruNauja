// Architecture: EventDrivenState
// Layer: Presentation

import SwiftUI
import AVFoundation

struct EZNTeachersScreen: View {
    @EnvironmentObject private var eznStore: EZNWorkspaceStore
    @State private var eznExpanded: Set<String> = []
    @State private var eznVideoTeacher: EZNRecord?
    @State private var eznBookingTeacher: EZNRecord?
    @State private var eznNotice: String?

    private var eznTeachers: [EZNRecord] { eznStore.eznAll(.teacher) }

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                HStack {
                    Text("严选外教团队").font(.system(size: 18, weight: .bold))
                    Spacer()
                    NavigationLink(value: EZNAppRoute.eznFollows) {
                        Label("我的关注", systemImage: "heart")
                            .font(.system(size: 11))
                            .foregroundStyle(EZNTheme.primary)
                    }
                    .buttonStyle(.plain)
                }
                Text("每个老师近 14 天新增热门日程，工作日 17:00-21:00、周末 9:00-21:00 可约。")
                    .font(.system(size: 11))
                    .foregroundStyle(EZNTheme.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .leading)

                if eznTeachers.isEmpty {
                    EZNEmptyState(eznIcon: "person.2", eznTitle: "没有可约的老师")
                } else {
                    ForEach(eznTeachers) { eznTeacher in
                        eznTeacherCard(eznTeacher)
                    }
                }
            }
            .padding(16)
        }
        .background(EZNTheme.pageBackground.ignoresSafeArea())
        .navigationTitle("外教老师")
        .navigationBarTitleDisplayMode(.inline)
        .eznToast($eznNotice)
        .sheet(item: $eznVideoTeacher) { eznTeacher in
            EZNTeacherVideoSheet(eznTeacher: eznTeacher)
        }
        .sheet(item: $eznBookingTeacher) { eznTeacher in
            EZNTeacherBookingSheet(eznTeacher: eznTeacher)
        }
    }

    private func eznTeacherCard(_ eznTeacher: EZNRecord) -> some View {
        let eznTeacherExpanded = eznExpanded.contains(eznTeacher.code)
        let eznFavorite = eznTeacher.eznValue("favorite") == "true"
        return VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 12) {
                EZNAvatar(eznName: eznTeacher.title, eznSize: 54)
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Text(eznTeacher.title).font(.system(size: 17, weight: .semibold))
                        Text(eznTeacher.eznValue("nationality") ?? "").font(.system(size: 10)).foregroundStyle(EZNTheme.textSecondary)
                        if eznTeacher.code == "TEA-01" {
                            EZNTag(eznText: "已预约", eznForeground: EZNTheme.primary, eznBackground: EZNTheme.paleBlue)
                        }
                    }
                    Text("\(eznTeacher.eznValue("education") ?? "") ｜ \(eznTeacher.eznValue("years") ?? "5") 年教育经验")
                        .font(.system(size: 10))
                        .foregroundStyle(EZNTheme.textSecondary)
                    Text(eznTeacher.detail)
                        .font(.system(size: 11))
                        .foregroundStyle(EZNTheme.textSecondary)
                        .lineSpacing(3)
                        .lineLimit(eznTeacherExpanded ? nil : 3)
                }
                Spacer(minLength: 0)
            }
            HStack(spacing: 10) {
                if eznTeacher.eznValue("video") == "present" {
                    Button {
                        eznVideoTeacher = eznTeacher
                    } label: {
                        Label("介绍视频", systemImage: "play.circle")
                            .font(.system(size: 11))
                            .foregroundStyle(EZNTheme.primary)
                    }
                    .buttonStyle(.plain)
                }
                Button {
                    withAnimation { 
                        if eznTeacherExpanded { eznExpanded.remove(eznTeacher.code) }
                        else { eznExpanded.insert(eznTeacher.code) }
                    }
                } label: {
                    Text(eznTeacherExpanded ? "收起" : "查看更多")
                        .font(.system(size: 11))
                        .foregroundStyle(EZNTheme.textSecondary)
                }
                .buttonStyle(.plain)
                Spacer()
                Button {
                    Task { await eznToggleFavorite(eznTeacher) }
                } label: {
                    Image(systemName: eznFavorite ? "heart.fill" : "heart")
                        .font(.system(size: 15))
                        .foregroundStyle(eznFavorite ? EZNTheme.danger : EZNTheme.textSecondary)
                }
                .buttonStyle(.plain)
                Button {
                    eznBookingTeacher = eznTeacher
                } label: {
                    Text("预约")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(EZNTheme.primary)
                        .clipShape(Capsule())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(14)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private func eznToggleFavorite(_ eznTeacher: EZNRecord) async {
        var eznUpdated = eznTeacher
        eznUpdated.metadata["favorite"] = eznTeacher.eznValue("favorite") == "true" ? "false" : "true"
        _ = await eznStore.eznSave(eznUpdated)
    }
}

struct EZNFollowsScreen: View {
    @EnvironmentObject private var eznStore: EZNWorkspaceStore
    private var eznFavorites: [EZNRecord] {
        eznStore.eznAll(.teacher).filter { $0.eznValue("favorite") == "true" }
    }

    var body: some View {
        Group {
            if eznFavorites.isEmpty {
                EZNEmptyState(eznIcon: "heart", eznTitle: "你还没有关注老师哦", eznMessage: "在老师列表点击爱心即可关注")
            } else {
                List(eznFavorites) { eznTeacher in
                    HStack(spacing: 12) {
                        EZNAvatar(eznName: eznTeacher.title, eznSize: 40)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(eznTeacher.title).font(.system(size: 15, weight: .medium))
                            Text(eznTeacher.subtitle).font(.system(size: 11)).foregroundStyle(EZNTheme.textSecondary)
                        }
                        Spacer()
                        Button {
                            Task {
                                var eznUpdated = eznTeacher
                                eznUpdated.metadata["favorite"] = "false"
                                _ = await eznStore.eznSave(eznUpdated, eznSuccessNotice: "已取消关注")
                            }
                        } label: {
                            Image(systemName: "heart.slash").foregroundStyle(EZNTheme.textSecondary)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .background(EZNTheme.pageBackground.ignoresSafeArea())
        .navigationTitle("我的关注")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct EZNTeacherVideoSheet: View {
    let eznTeacher: EZNRecord
    @Environment(\.dismiss) private var eznDismiss
    @State private var eznPlaying = false
    @State private var eznSynthesizer = AVSpeechSynthesizer()

    var body: some View {
        NavigationStack {
            VStack(spacing: 18) {
                ZStack {
                    LinearGradient(colors: [EZNTheme.primary, EZNTheme.secondaryBlue], startPoint: .topLeading, endPoint: .bottomTrailing)
                    Circle().fill(.white.opacity(0.12)).frame(width: 180)
                    Image(systemName: eznPlaying ? "waveform" : "play.circle.fill")
                        .font(.system(size: 64))
                        .foregroundStyle(.white)
                }
                .frame(height: 230)
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                Text(eznTeacher.title).font(.system(size: 20, weight: .bold))
                Text("“\(eznTeacher.detail)”")
                    .font(.system(size: 13))
                    .foregroundStyle(EZNTheme.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
                Button {
                    if eznPlaying {
                        eznSynthesizer.stopSpeaking(at: .immediate)
                        eznPlaying = false
                    } else {
                        let eznUtterance = AVSpeechUtterance(string: "Hello! I'm \(eznTeacher.title). I love helping children learn English through stories and games. I can't wait to meet you in class.")
                        eznUtterance.voice = AVSpeechSynthesisVoice(language: "en-US")
                        eznUtterance.rate = 0.44
                        eznSynthesizer.speak(eznUtterance)
                        eznPlaying = true
                    }
                } label: {
                    Label(eznPlaying ? "停止播放" : "播放介绍", systemImage: eznPlaying ? "stop.fill" : "play.fill")
                }
                .buttonStyle(EZNPrimaryButtonStyle())
                .padding(.horizontal, 24)
                Spacer()
            }
            .padding(16)
            .navigationTitle("老师介绍")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("关闭") { eznDismiss() } }
            }
        }
        .presentationDetents([.large])
    }
}

struct EZNTeacherBookingSheet: View {
    let eznTeacher: EZNRecord
    @EnvironmentObject private var eznStore: EZNWorkspaceStore
    @Environment(\.dismiss) private var eznDismiss
    @State private var eznSelectedDay = 0
    @State private var eznSelectedSlot: String?
    @State private var eznSubmitting = false

    private var eznDays: [Date] {
        (1...7).compactMap { Calendar.current.date(byAdding: .day, value: $0, to: Date()) }
    }

    private var eznSlots: [String] {
        let eznDay = eznDays[eznSelectedDay]
        let eznWeekday = Calendar.current.component(.weekday, from: eznDay)
        let eznWeekend = eznWeekday == 1 || eznWeekday == 7
        let eznStart = eznWeekend ? 9 : 17
        let eznEnd = eznWeekend ? 21 : 21
        var eznResult: [String] = []
        for eznHour in eznStart..<eznEnd {
            eznResult.append(String(format: "%02d:00", eznHour))
            if eznHour != eznEnd - 1 { eznResult.append(String(format: "%02d:30", eznHour)) }
        }
        return eznResult
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    HStack(spacing: 12) {
                        EZNAvatar(eznName: eznTeacher.title, eznSize: 46)
                        VStack(alignment: .leading, spacing: 3) {
                            Text(eznTeacher.title).font(.system(size: 17, weight: .semibold))
                            Text(eznTeacher.subtitle).font(.system(size: 11)).foregroundStyle(EZNTheme.textSecondary)
                        }
                    }
                    Text("选择体验课时间").font(.system(size: 14, weight: .semibold))
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(Array(eznDays.enumerated()), id: \.offset) { eznIndex, eznDay in
                                Button {
                                    eznSelectedDay = eznIndex
                                    eznSelectedSlot = nil
                                } label: {
                                    VStack(spacing: 4) {
                                        Text(eznDay.eznFormat("E")).font(.system(size: 10))
                                        Text(eznDay.eznFormat("M/d")).font(.system(size: 13, weight: .semibold))
                                    }
                                    .foregroundStyle(eznSelectedDay == eznIndex ? .white : EZNTheme.textPrimary)
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 9)
                                    .background(eznSelectedDay == eznIndex ? EZNTheme.primary : .white)
                                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 78), spacing: 8)], spacing: 8) {
                        ForEach(eznSlots, id: \.self) { eznSlot in
                            Button {
                                eznSelectedSlot = eznSlot
                            } label: {
                                Text(eznSlot)
                                    .font(.system(size: 12, weight: .medium))
                                    .foregroundStyle(eznSelectedSlot == eznSlot ? .white : EZNTheme.primary)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 9)
                                    .background(eznSelectedSlot == eznSlot ? EZNTheme.primary : EZNTheme.paleBlue)
                                    .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    Text("体验课时长 25 分钟，适合 4-8 岁孩子，预约后课程顾问会与您确认。")
                        .font(.system(size: 10))
                        .foregroundStyle(EZNTheme.textSecondary)
                }
                .padding(16)
            }
            .background(EZNTheme.pageBackground.ignoresSafeArea())
            .navigationTitle("预约体验课")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("取消") { eznDismiss() } }
            }
            .safeAreaInset(edge: .bottom) {
                Button {
                    guard let eznSlot = eznSelectedSlot, !eznSubmitting else { return }
                    eznSubmitting = true
                    Task {
                        let eznDay = eznDays[eznSelectedDay]
                        let eznRecord = EZNRecord(
                            kind: .trialBooking,
                            code: "TRIAL-\(Int(Date().timeIntervalSince1970))",
                            title: "体验课 · \(eznTeacher.title)",
                            subtitle: "\(eznDay.eznFormat("M月d日")) \(eznSlot)",
                            status: "booked",
                            date: eznDay,
                            tags: [eznTeacher.title]
                        )
                        _ = await eznStore.eznSave(eznRecord, eznSuccessNotice: "预约成功，课程顾问会尽快联系您")
                        eznSubmitting = false
                        eznDismiss()
                    }
                } label: {
                    if eznSubmitting { ProgressView().tint(.white) }
                    else { Text(eznSelectedSlot == nil ? "请选择时间" : "确认预约") }
                }
                .buttonStyle(EZNPrimaryButtonStyle())
                .disabled(eznSelectedSlot == nil || eznSubmitting)
                .padding(16)
                .background(.white)
            }
        }
        .presentationDetents([.large])
    }
}
