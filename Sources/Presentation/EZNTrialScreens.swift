// Architecture: EventDrivenState
// Layer: Presentation

import SwiftUI

struct EZNTrialLandingScreen: View {
    @EnvironmentObject private var eznStore: EZNWorkspaceStore
    @State private var eznShowBooking = false

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                ZStack(alignment: .bottomLeading) {
                    LinearGradient(colors: [Color.eznHex(0x0B4E93), Color.eznHex(0x4A9BE0)], startPoint: .topLeading, endPoint: .bottomTrailing)
                    Circle().fill(.white.opacity(0.12)).frame(width: 190).offset(x: 110, y: -60)
                    VStack(alignment: .leading, spacing: 7) {
                        Text("免费试听课").font(.system(size: 28, weight: .bold)).foregroundStyle(.white)
                        Text("25 分钟 · 1 对 1 外教 · 4-8 岁").font(.system(size: 12)).foregroundStyle(.white.opacity(0.85))
                        Text("先体验，再决定").font(.system(size: 11, weight: .medium)).foregroundStyle(EZNTheme.gold)
                    }
                    .padding(20)
                    Image(systemName: "graduationcap.fill").font(.system(size: 58)).foregroundStyle(.white.opacity(0.25)).frame(maxWidth: .infinity, alignment: .trailing).padding(.trailing, 22)
                }
                .frame(height: 180)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))

                VStack(alignment: .leading, spacing: 10) {
                    Text("试听能收获什么").font(.system(size: 16, weight: .semibold))
                    ForEach([
                        ("person.fill", "1 对 1 外教互动", "真实课堂体验，观察孩子的参与度"),
                        ("chart.bar.fill", "专属学习建议", "课后获得老师的水平评估与建议"),
                        ("book.fill", "试听配套教材", "预约成功后寄送试听材料")
                    ], id: \.0) { eznItem in
                        HStack(spacing: 10) {
                            Image(systemName: eznItem.0).foregroundStyle(EZNTheme.primary)
                                .frame(width: 34, height: 34).background(EZNTheme.paleBlue).clipShape(RoundedRectangle(cornerRadius: 9))
                            VStack(alignment: .leading, spacing: 2) {
                                Text(eznItem.1).font(.system(size: 13, weight: .medium))
                                Text(eznItem.2).font(.system(size: 10)).foregroundStyle(EZNTheme.textSecondary)
                            }
                            Spacer()
                        }
                    }
                }
                .padding(14)
                .background(.white)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

                VStack(alignment: .leading, spacing: 6) {
                    Text("试听须知").font(.system(size: 14, weight: .semibold))
                    Text("1. 每位学员最多可预约 2 次试听课；\n2. 预约成功后课程顾问会在 1 天内电话联系；\n3. 试听教材将在 30 个工作日内寄出。")
                        .font(.system(size: 11)).foregroundStyle(EZNTheme.textSecondary).lineSpacing(4)
                }
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(.white)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

                Button("预约免费试听") { eznShowBooking = true }
                    .buttonStyle(EZNPrimaryButtonStyle())
            }
            .padding(16)
        }
        .background(EZNTheme.pageBackground.ignoresSafeArea())
        .navigationTitle("免费试听")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $eznShowBooking) {
            NavigationStack { EZNTrialBookingScreen() }
        }
    }
}

struct EZNTrialBookingScreen: View {
    @EnvironmentObject private var eznStore: EZNWorkspaceStore
    @Environment(\.dismiss) private var eznDismiss
    @State private var eznDayIndex = 0
    @State private var eznSelectedSlot: String?
    @State private var eznShowForm = false
    @State private var eznShowSuccess = false
    @State private var eznNotice: String?
    @State private var eznName = ""
    @State private var eznPhone = ""
    @State private var eznAge = 5

    private var eznDays: [Date] {
        (0..<7).compactMap { Calendar.current.date(byAdding: .day, value: $0, to: Date()) }
    }

    private var eznSlots: [(String, Date)] {
        let eznCalendar = Calendar.current
        let eznDay = eznDays[eznDayIndex]
        return (0..<28).compactMap { eznIndex in
            let eznMinutes = 8 * 60 + eznIndex * 30
            guard let eznDate = eznCalendar.date(bySettingHour: eznMinutes / 60, minute: eznMinutes % 60, second: 0, of: eznDay) else { return nil }
            return (String(format: "%02d:%02d", eznMinutes / 60, eznMinutes % 60), eznDate)
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("选择上课时间").font(.system(size: 18, weight: .bold))
                Text("可预约未来 7 天，开课前 60 分钟停止预约").font(.system(size: 11)).foregroundStyle(EZNTheme.textSecondary)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(Array(eznDays.enumerated()), id: \.offset) { eznIndex, eznDay in
                            Button {
                                eznDayIndex = eznIndex
                                eznSelectedSlot = nil
                            } label: {
                                VStack(spacing: 3) {
                                    Text(eznIndex == 0 ? "今天" : eznDay.eznFormat("E"))
                                        .font(.system(size: 10))
                                    Text(eznDay.eznFormat("M/d")).font(.system(size: 13, weight: .semibold))
                                }
                                .foregroundStyle(eznDayIndex == eznIndex ? .white : EZNTheme.textPrimary)
                                .padding(.horizontal, 14).padding(.vertical, 9)
                                .background(eznDayIndex == eznIndex ? EZNTheme.primary : .white)
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 76), spacing: 8)], spacing: 8) {
                    ForEach(eznSlots, id: \.0) { eznSlot in
                        let eznAvailable = eznSlot.1 > Date().addingTimeInterval(3600)
                        Button {
                            if eznAvailable { eznSelectedSlot = eznSlot.0 }
                        } label: {
                            Text(eznSlot.0)
                                .font(.system(size: 12, weight: .medium))
                                .foregroundStyle(eznSelectedSlot == eznSlot.0 ? .white : (eznAvailable ? EZNTheme.primary : EZNTheme.textSecondary.opacity(0.4)))
                                .frame(maxWidth: .infinity).padding(.vertical, 9)
                                .background(eznSelectedSlot == eznSlot.0 ? EZNTheme.primary : (eznAvailable ? EZNTheme.paleBlue : EZNTheme.pageBackground))
                                .clipShape(RoundedRectangle(cornerRadius: 9))
                        }
                        .buttonStyle(.plain)
                        .disabled(!eznAvailable)
                    }
                }
            }
            .padding(16)
            .padding(.bottom, 80)
        }
        .background(EZNTheme.pageBackground.ignoresSafeArea())
        .navigationTitle("预约试听")
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom) {
            Button {
                guard eznSelectedSlot != nil else {
                    eznNotice = "请先选择上课时间"
                    return
                }
                eznShowForm = true
            } label: {
                Text("下一步")
            }
            .buttonStyle(EZNPrimaryButtonStyle())
            .padding(16).background(.white)
        }
        .eznToast($eznNotice)
        .sheet(isPresented: $eznShowForm) {
            NavigationStack {
                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        Text("预约信息").font(.system(size: 18, weight: .bold))
                        Text("\(eznDays[eznDayIndex].eznFormat("M月d日")) \(eznSelectedSlot ?? "")").font(.system(size: 12)).foregroundStyle(EZNTheme.primary)
                        TextField("孩子姓名", text: $eznName).padding(12).background(EZNTheme.pageBackground).clipShape(RoundedRectangle(cornerRadius: 9))
                        TextField("联系电话", text: $eznPhone).keyboardType(.numberPad)
                            .onChange(of: eznPhone) { eznNew in eznPhone = String(eznNew.filter(\.isNumber).prefix(11)) }
                            .padding(12).background(EZNTheme.pageBackground).clipShape(RoundedRectangle(cornerRadius: 9))
                        Stepper("孩子年龄：\(eznAge) 岁", value: $eznAge, in: 4...8)
                            .padding(12).background(EZNTheme.pageBackground).clipShape(RoundedRectangle(cornerRadius: 9))
                        Text("提交后课程顾问会在 1 天内与您联系，确认老师与上课方式。")
                            .font(.system(size: 10)).foregroundStyle(EZNTheme.textSecondary)
                    }
                    .padding(16)
                }
                .background(EZNTheme.pageBackground.ignoresSafeArea())
                .navigationTitle("确认预约")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) { Button("取消") { eznShowForm = false } }
                }
                .safeAreaInset(edge: .bottom) {
                    Button("确认预约") {
                        Task { await eznBook() }
                    }
                    .buttonStyle(EZNPrimaryButtonStyle())
                    .padding(16).background(.white)
                }
            }
            .presentationDetents([.medium, .large])
        }
        .sheet(isPresented: $eznShowSuccess) {
            EZNTrialSuccessSheet()
        }
    }

    private func eznBook() async {
        let eznNameTrimmed = eznName.eznTrimmed
        guard !eznNameTrimmed.isEmpty else {
            eznNotice = "请填写孩子姓名"
            return
        }
        guard eznPhone.count == 11 else {
            eznNotice = "请填写正确的联系电话"
            return
        }
        let eznBooked = eznStore.eznAll(.trialBooking).filter { $0.status == "booked" }.count
        guard eznBooked < 2 else {
            eznNotice = "每位学员最多可预约 2 次试听课"
            return
        }
        guard let eznSlot = eznSelectedSlot else { return }
        let eznDay = eznDays[eznDayIndex]
        let eznRecord = EZNRecord(
            kind: .trialBooking,
            code: "TRIAL-\(Int(Date().timeIntervalSince1970))",
            title: "免费试听课 · \(eznNameTrimmed)",
            subtitle: "\(eznDay.eznFormat("M月d日")) \(eznSlot)",
            detail: "联系电话：\(eznPhone)，年龄：\(eznAge) 岁",
            status: "booked",
            date: eznDay,
            tags: ["\(eznAge)岁"]
        )
        if await eznStore.eznSave(eznRecord, eznSuccessNotice: nil) {
            eznShowForm = false
            try? await Task.sleep(nanoseconds: 350_000_000)
            eznShowSuccess = true
        }
    }
}

struct EZNTrialSuccessSheet: View {
    @Environment(\.dismiss) private var eznDismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: 14) {
                Image(systemName: "checkmark.circle.fill").font(.system(size: 48)).foregroundStyle(EZNTheme.success)
            Text("预约成功").font(.system(size: 23, weight: .bold))
            Text("课程顾问将在 1 天内电话联系您，确认试听安排。")
                .font(.system(size: 13)).foregroundStyle(EZNTheme.textSecondary).multilineTextAlignment(.center)
            NavigationLink(value: EZNAppRoute.eznAddresses) {
                Text("填写收货地址").font(.system(size: 14, weight: .semibold)).foregroundStyle(.white)
                    .frame(maxWidth: .infinity).frame(height: 46).background(EZNTheme.primary).clipShape(RoundedRectangle(cornerRadius: 12))
            }
            Text("试听教材将在 30 个工作日内寄出")
                .font(.system(size: 10)).foregroundStyle(EZNTheme.textSecondary)
                Button("完成") { eznDismiss() }.font(.system(size: 13)).foregroundStyle(EZNTheme.textSecondary)
            }
            .padding(24)
            .navigationDestination(for: EZNAppRoute.self) { EZNRouteView(eznRoute: $0) }
        }
        .presentationDetents([.height(360)])
    }
}
