// Architecture: EventDrivenState
// Layer: Presentation

import SwiftUI
import PhotosUI
import Photos
import UIKit

struct EZNTaskCenterScreen: View {
    @EnvironmentObject private var eznStore: EZNWorkspaceStore
    @State private var eznShareTask: EZNRecord?
    @State private var eznNotice: String?

    private var eznActiveTasks: [EZNRecord] {
        eznStore.eznAll(.task).filter { ["active", "reviewing"].contains($0.status) }
    }
    private var eznGrouped: [(String, [EZNRecord])] {
        let eznOrder = ["新签任务", "续费任务", "完课任务", "周任务", "分享有礼任务", "活动任务"]
        let eznMap: [String: [EZNRecord]] = [
            "周任务": eznActiveTasks.filter { $0.subtitle == "周任务" },
            "完课任务": eznActiveTasks.filter { $0.subtitle == "完课任务" },
            "邀请推荐": eznActiveTasks.filter { $0.subtitle == "邀请推荐" }
        ]
        return eznOrder.compactMap { eznTitle in
            let eznList: [EZNRecord]
            switch eznTitle {
            case "周任务": eznList = eznMap["周任务"] ?? []
            case "完课任务": eznList = eznMap["完课任务"] ?? []
            case "活动任务": eznList = eznMap["邀请推荐"] ?? []
            default: eznList = eznActiveTasks.filter { $0.subtitle == eznTitle }
            }
            return eznList.isEmpty ? nil : (eznTitle, eznList)
        }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                ZStack(alignment: .bottomLeading) {
                    LinearGradient(colors: [Color.eznHex(0xFFE9B8), Color.eznHex(0xFFD58A)], startPoint: .topLeading, endPoint: .bottomTrailing)
                    VStack(alignment: .leading, spacing: 5) {
                        Text("做任务，攒积分").font(.system(size: 21, weight: .bold))
                        Text("当前可用积分 \(eznStore.eznPointBalance)").font(.system(size: 12)).foregroundStyle(EZNTheme.textSecondary)
                        Text("完成任务并在 1 个工作日内审核通过后发放奖励")
                            .font(.system(size: 10)).foregroundStyle(EZNTheme.textSecondary)
                    }
                    .padding(16)
                    Image(systemName: "gift.fill").font(.system(size: 54)).foregroundStyle(.white.opacity(0.45)).frame(maxWidth: .infinity, alignment: .trailing).padding(.trailing, 20)
                }
                .frame(height: 110)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

                if eznGrouped.isEmpty {
                    EZNEmptyState(eznIcon: "checklist", eznTitle: "暂无进行中任务~")
                } else {
                    ForEach(eznGrouped, id: \.0) { eznGroup in
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                Text(eznGroup.0).font(.system(size: 15, weight: .semibold))
                                Spacer()
                                Text("\(eznGroup.1.count) 个").font(.system(size: 10)).foregroundStyle(EZNTheme.textSecondary)
                            }
                            ForEach(eznGroup.1) { eznTask in
                                eznTaskCard(eznTask)
                            }
                        }
                    }
                }
            }
            .padding(16)
        }
        .background(EZNTheme.pageBackground.ignoresSafeArea())
        .navigationTitle("任务中心")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                NavigationLink(value: EZNAppRoute.eznTaskRules) {
                    Text("规则").font(.system(size: 12))
                }
                NavigationLink(value: EZNAppRoute.eznTaskHistory) {
                    Text("历史任务").font(.system(size: 12))
                }
            }
        }
        .sheet(item: $eznShareTask) { eznTask in
            EZNPosterScreen(eznTask: eznTask)
        }
        .eznToast($eznNotice)
    }

    private func eznTaskCard(_ eznTask: EZNRecord) -> some View {
        let eznShareStatus = eznTask.eznValue("shareStatus") ?? "unshared"
        let eznReviewing = eznTask.status == "reviewing"
        return VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(eznTask.title).font(.system(size: 15, weight: .semibold))
                    Text(eznTask.detail).font(.system(size: 11)).foregroundStyle(EZNTheme.textSecondary).lineSpacing(3)
                }
                Spacer()
                EZNTag(eznText: eznReviewing ? "审核中" : "进行中", eznForeground: eznReviewing ? .white : EZNTheme.primary, eznBackground: eznReviewing ? EZNTheme.primary : EZNTheme.paleBlue)
            }
            HStack(spacing: 8) {
                Image(systemName: "clock").foregroundStyle(EZNTheme.warning)
                Text("截止时间：\((eznTask.endDate ?? Date()).eznFormat("M月d日 HH:mm"))")
                Spacer()
                if Int(eznTask.eznValue("reward") ?? "0") ?? 0 > 0 {
                    Text("+\(eznTask.eznValue("reward") ?? "0") 积分").font(.system(size: 12, weight: .semibold)).foregroundStyle(EZNTheme.danger)
                }
            }
            .font(.system(size: 10))
            .foregroundStyle(EZNTheme.textSecondary)
            HStack(spacing: 8) {
                Button {
                    eznShareTask = eznTask
                } label: {
                    Label("分享海报", systemImage: "square.and.arrow.up")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(EZNTheme.primary)
                        .frame(maxWidth: .infinity).frame(height: 38)
                        .background(EZNTheme.paleBlue).clipShape(RoundedRectangle(cornerRadius: 9))
                }
                .buttonStyle(.plain)
                if eznReviewing {
                    NavigationLink(value: EZNAppRoute.eznTaskUpload(eznTask.code)) {
                        Text("查看截图")
                            .font(.system(size: 12, weight: .medium)).foregroundStyle(EZNTheme.primary)
                            .frame(maxWidth: .infinity).frame(height: 38)
                            .background(EZNTheme.pageBackground).clipShape(RoundedRectangle(cornerRadius: 9))
                    }
                    .buttonStyle(.plain)
                } else if eznShareStatus == "unshared" {
                    Button {
                        eznNotice = "请先分享海报再上传截图哦~"
                    } label: {
                        Text("上传截图")
                            .font(.system(size: 12, weight: .medium)).foregroundStyle(.white)
                            .frame(maxWidth: .infinity).frame(height: 38)
                            .background(EZNTheme.textSecondary.opacity(0.5)).clipShape(RoundedRectangle(cornerRadius: 9))
                    }
                    .buttonStyle(.plain)
                } else {
                    NavigationLink(value: EZNAppRoute.eznTaskUpload(eznTask.code)) {
                        Text("上传截图")
                            .font(.system(size: 12, weight: .medium)).foregroundStyle(.white)
                            .frame(maxWidth: .infinity).frame(height: 38)
                            .background(EZNTheme.primary).clipShape(RoundedRectangle(cornerRadius: 9))
                    }
                    .buttonStyle(.plain)
                }
            }
            if eznShareStatus == "unshared" {
                Text("分享朋友圈保留 30 分钟后才可以上传截图")
                    .font(.system(size: 9)).foregroundStyle(EZNTheme.warning)
            }
            if let eznReason = eznTask.eznValue("rejectReason"), !eznReason.isEmpty {
                Text("海报审核未通过，原因：\(eznReason)").font(.system(size: 10)).foregroundStyle(EZNTheme.danger)
            }
        }
        .padding(14)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

}

struct EZNTaskHistoryScreen: View {
    @EnvironmentObject private var eznStore: EZNWorkspaceStore
    private var eznHistory: [EZNRecord] {
        eznStore.eznAll(.task).filter { ["completed", "expired"].contains($0.status) }
    }

    var body: some View {
        Group {
            if eznHistory.isEmpty {
                EZNEmptyState(eznIcon: "clock.arrow.circlepath", eznTitle: "暂无历史任务")
            } else {
                List(eznHistory) { eznTask in
                    NavigationLink(value: EZNAppRoute.eznTaskUpload(eznTask.code)) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(eznTask.title).font(.system(size: 14, weight: .semibold))
                            Text(eznTask.detail).font(.system(size: 11)).foregroundStyle(EZNTheme.textSecondary).lineLimit(2)
                            Text(eznTask.status == "completed" ? "已完成 · 奖励已发放" : "已过期")
                                .font(.system(size: 10)).foregroundStyle(eznTask.status == "completed" ? EZNTheme.success : EZNTheme.textSecondary)
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
        }
        .background(EZNTheme.pageBackground.ignoresSafeArea())
        .navigationTitle("历史任务")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct EZNTaskRulesScreen: View {
    private let eznRules = [
        "任务中心会不定期发布分享、邀请、完课等任务，完成任务可领取积分或权益奖励。",
        "分享任务需将海报分享至朋友圈并保留至少 30 分钟，再上传完整截图。",
        "同一任务仅可提交一次截图，提交后进入审核中状态。",
        "审核通常会在 1 个工作日内完成，审核通过后奖励自动发放到账户。",
        "若上传的截图不清晰、不完整或未按要求分享，审核可能不通过并说明原因。",
        "任务有截止时间，请在截止前完成分享与截图上传。",
        "通过邀请好友获得的奖励，以好友实际注册或购课状态为准。",
        "平台有权对异常分享、重复提交等行为取消任务参与资格。"
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                ForEach(Array(eznRules.enumerated()), id: \.offset) { eznIndex, eznRule in
                    HStack(alignment: .top, spacing: 10) {
                        Text("\(eznIndex + 1)").font(.system(size: 12, weight: .bold)).foregroundStyle(EZNTheme.primary)
                            .frame(width: 22, height: 22).background(EZNTheme.paleBlue).clipShape(Circle())
                        Text(eznRule).font(.system(size: 13)).lineSpacing(5)
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
            }
            .padding(16)
        }
        .background(EZNTheme.pageBackground.ignoresSafeArea())
        .navigationTitle("任务规则")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct EZNTaskUploadScreen: View {
    let eznTaskCode: String
    @EnvironmentObject private var eznStore: EZNWorkspaceStore
    @State private var eznItems: [PhotosPickerItem] = []
    @State private var eznFiles: [String] = []
    @State private var eznLink = ""
    @State private var eznSubmitting = false
    @State private var eznNotice: String?
    @State private var eznShowSuccess = false
    @State private var eznDidSubmit = false

    private var eznTask: EZNRecord? { eznStore.eznRecords.first { $0.kind == .task && $0.code == eznTaskCode } }
    private var eznReadOnly: Bool {
        guard let eznTask else { return false }
        return eznTask.status != "active"
    }
    private var eznMaxAttachments: Int { max(1, Int(eznTask?.eznValue("maxAttachments") ?? "1") ?? 1) }

    var body: some View {
        ScrollView {
            if let eznTask {
                VStack(alignment: .leading, spacing: 14) {
                    VStack(alignment: .leading, spacing: 5) {
                        Text("上传截图").font(.system(size: 21, weight: .bold))
                        Text(eznTask.title).font(.system(size: 13, weight: .medium)).foregroundStyle(EZNTheme.primary)
                        Text(eznTask.detail).font(.system(size: 11)).foregroundStyle(EZNTheme.textSecondary)
                    }
                    if eznFiles.isEmpty && !eznReadOnly {
                        PhotosPicker(selection: $eznItems, maxSelectionCount: eznMaxAttachments, matching: .images) {
                            VStack(spacing: 8) {
                                Image(systemName: "photo.on.rectangle.angled").font(.system(size: 28)).foregroundStyle(EZNTheme.primary)
                                Text("上传截图").font(.system(size: 13, weight: .medium))
                                Text("最多 \(eznMaxAttachments) 张，请保证内容清晰完整").font(.system(size: 10)).foregroundStyle(EZNTheme.textSecondary)
                            }
                            .frame(maxWidth: .infinity).frame(height: 130)
                            .background(EZNTheme.paleBlue)
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        }
                        .onChange(of: eznItems) { eznNew in
                            Task { await eznLoad(eznNew) }
                        }
                    }
                    if !eznFiles.isEmpty {
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 100), spacing: 8)], spacing: 8) {
                            ForEach(eznFiles, id: \.self) { eznFile in
                                ZStack(alignment: .topTrailing) {
                                    if let eznImage = EZNAttachmentStore.eznThumbnail(eznFile) {
                                        Image(uiImage: eznImage).resizable().scaledToFill().frame(height: 110)
                                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                    }
                                    if !eznReadOnly {
                                        Button {
                                            EZNAttachmentStore.eznDelete(eznFile)
                                            eznFiles.removeAll { $0 == eznFile }
                                        } label: {
                                            Image(systemName: "xmark.circle.fill").foregroundStyle(.white, .black.opacity(0.6))
                                        }
                                        .buttonStyle(.plain).padding(5)
                                    }
                                }
                            }
                        }
                    }
                    if !eznReadOnly {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("补充链接（选填）").font(.system(size: 12, weight: .medium))
                            TextField("请输入链接", text: $eznLink)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                                .padding(12)
                                .background(.white)
                                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        }
                        Button {
                            Task { await eznSubmit() }
                        } label: {
                            Text(eznSubmitting ? "上传中..." : "上传")
                        }
                        .buttonStyle(EZNPrimaryButtonStyle())
                        .disabled(eznSubmitting || eznFiles.isEmpty)
                        Text("提交后工作人员将在 1 个工作日内完成审核")
                            .font(.system(size: 10)).foregroundStyle(EZNTheme.textSecondary)
                    } else if eznTask.status == "reviewing" {
                        EZNNoticeBanner(eznText: "已完成提交，工作人员将在 1 个工作日内完成审核", eznColor: EZNTheme.primary)
                    } else if eznTask.status == "completed" {
                        Text("审核已通过，奖励已发放到账户").font(.system(size: 13)).foregroundStyle(EZNTheme.success)
                    } else if eznTask.status == "expired" {
                        Text("任务已过期").font(.system(size: 13)).foregroundStyle(EZNTheme.textSecondary)
                    }
                }
                .padding(16)
            }
        }
        .background(EZNTheme.pageBackground.ignoresSafeArea())
        .navigationTitle("上传截图")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            eznFiles = EZNAttachmentStore.eznFiles(from: eznTask?.eznValue("files") ?? "")
        }
        .eznToast($eznNotice)
        .onDisappear {
            guard !eznDidSubmit, !eznReadOnly else { return }
            for eznFile in eznFiles {
                EZNAttachmentStore.eznDelete(eznFile)
            }
        }
        .sheet(isPresented: $eznShowSuccess) {
            VStack(spacing: 14) {
                Image(systemName: "checkmark.circle.fill").font(.system(size: 46)).foregroundStyle(EZNTheme.success)
                Text("上传成功").font(.system(size: 21, weight: .bold))
                Text("工作人员将在 1 个工作日内完成审核").font(.system(size: 13)).foregroundStyle(EZNTheme.textSecondary)
                Button("立即参加") { eznShowSuccess = false }
                    .buttonStyle(EZNPrimaryButtonStyle()).padding(.horizontal, 24)
            }
            .padding(24)
            .presentationDetents([.height(300)])
        }
    }

    private func eznLoad(_ eznNew: [PhotosPickerItem]) async {
        for eznItem in eznNew {
            if let eznData = try? await eznItem.loadTransferable(type: Data.self),
               let eznName = try? EZNAttachmentStore.eznSaveImage(eznData, eznPrefix: "task") {
                if !eznFiles.contains(eznName) { eznFiles.append(eznName) }
            }
        }
        eznItems = []
    }

    private func eznSubmit() async {
        guard let eznTask, !eznReadOnly else { return }
        guard !eznFiles.isEmpty else {
            eznNotice = "请先上传截图"
            return
        }
        guard !eznSubmitting else { return }
        eznSubmitting = true
        defer { eznSubmitting = false }
        var eznUpdated = eznTask
        eznUpdated.status = "reviewing"
        eznUpdated.metadata["files"] = eznFiles.joined(separator: ",")
        eznUpdated.metadata["link"] = eznLink
        var eznChanges: [EZNChange] = [.eznSave(eznUpdated)]
        let eznReward = Int(eznTask.eznValue("reward") ?? "0") ?? 0
        if eznReward > 0 {
            let eznLedger = eznStore.eznCreateLedgerEntry(
                eznKind: .pointLedger,
                eznTitle: "任务奖励 · \(eznTask.title)",
                eznSubtitle: "BONUS",
                eznAmount: Double(eznReward),
                eznStatus: "ADD"
            )
            eznChanges.append(.eznSave(eznLedger))
        }
        _ = await eznStore.eznApply(eznChanges, eznSuccessNotice: nil)
        eznDidSubmit = true
        eznShowSuccess = true
    }
}

struct EZNPosterScreen: View {
    let eznTask: EZNRecord
    @EnvironmentObject private var eznStore: EZNWorkspaceStore
    @Environment(\.dismiss) private var eznDismiss
    @State private var eznShareImage: UIImage?
    @State private var eznShowShare = false
    @State private var eznNotice: String?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Image(systemName: "graduationcap.fill").foregroundStyle(EZNTheme.primary)
                            Text("单词卡").font(.system(size: 16, weight: .bold))
                            Spacer()
                            Text("邀请好友一起学").font(.system(size: 10)).foregroundStyle(EZNTheme.textSecondary)
                        }
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(LinearGradient(colors: [Color.eznHex(0x0A4D97), Color.eznHex(0x3C8DDB)], startPoint: .topLeading, endPoint: .bottomTrailing))
                            .frame(height: 190)
                            .overlay(
                                VStack(spacing: 8) {
                                    Image(systemName: "gift.fill").font(.system(size: 40)).foregroundStyle(EZNTheme.gold)
                                    Text(eznTask.title).font(.system(size: 20, weight: .bold)).foregroundStyle(.white)
                                    Text(eznTask.detail).font(.system(size: 11)).foregroundStyle(.white.opacity(0.85)).multilineTextAlignment(.center).padding(.horizontal, 18)
                                }
                            )
                        HStack {
                            VStack(alignment: .leading, spacing: 3) {
                                Text("我的邀请码").font(.system(size: 10)).foregroundStyle(EZNTheme.textSecondary)
                                Text("EZJ8686").font(.system(size: 20, weight: .bold)).foregroundStyle(EZNTheme.primary)
                            }
                            Spacer()
                            Image(systemName: "qrcode").resizable().frame(width: 72, height: 72).foregroundStyle(EZNTheme.textPrimary)
                        }
                    }
                    .padding(16)
                    .background(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))

                    Button {
                        eznGeneratePoster()
                    } label: {
                        Text("生成分享海报")
                    }
                    .buttonStyle(EZNPrimaryButtonStyle())

                    if let eznShareImage {
                        Image(uiImage: eznShareImage)
                            .resizable().scaledToFit()
                            .frame(maxHeight: 300)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        HStack(spacing: 10) {
                            Button("保存到相册") {
                                Task {
                                    await eznSaveToPhotos(eznShareImage)
                                    await eznMarkShared()
                                }
                            }
                            .buttonStyle(EZNOutlineButtonStyle())
                            Button("分享海报") {
                                eznShowShare = true
                                Task { await eznMarkShared() }
                            }
                            .buttonStyle(EZNPrimaryButtonStyle())
                        }
                    }
                    Text("分享后请保留 30 分钟，再回到任务中心上传截图。")
                        .font(.system(size: 10)).foregroundStyle(EZNTheme.textSecondary)
                }
                .padding(16)
            }
            .background(EZNTheme.pageBackground.ignoresSafeArea())
            .navigationTitle("分享海报")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("关闭") { eznDismiss() } }
            }
            .sheet(isPresented: $eznShowShare) {
                if let eznShareImage {
                    EZNShareSheet(eznItems: [eznShareImage])
                }
            }
            .eznToast($eznNotice)
        }
    }

    private func eznMarkShared() async {
        if eznTask.eznValue("shareStatus") == "unshared" {
            _ = await eznStore.eznUpdate(.task, eznTask.code) { eznRecord in
                eznRecord.metadata["shareStatus"] = "shared"
            }
        }
    }

    private func eznGeneratePoster() {
        let eznPoster = VStack(spacing: 16) {
            Text("单词卡 · \(eznTask.title)")
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(.white)
            Text(eznTask.detail)
                .font(.system(size: 13))
                .foregroundStyle(.white.opacity(0.85))
                .multilineTextAlignment(.center)
            Image(systemName: "gift.fill")
                .font(.system(size: 50))
                .foregroundStyle(EZNTheme.gold)
            Text("邀请码 EZJ8686")
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(.white)
        }
        .padding(30)
        .frame(width: 320, height: 440)
        .background(LinearGradient(colors: [Color.eznHex(0x0A4D97), Color.eznHex(0x3C8DDB)], startPoint: .top, endPoint: .bottom))
        let eznRenderer = ImageRenderer(content: eznPoster)
        eznRenderer.scale = 3
        eznShareImage = eznRenderer.uiImage
        if eznShareImage == nil { eznNotice = "海报生成失败，请重试" }
    }

    private func eznSaveToPhotos(_ eznImage: UIImage) async {
        let eznStatus = await PHPhotoLibrary.requestAuthorization(for: .addOnly)
        guard eznStatus == .authorized || eznStatus == .limited else {
            eznNotice = "未获得相册权限，无法保存"
            return
        }
        do {
            try await PHPhotoLibrary.shared().performChanges {
                PHAssetChangeRequest.creationRequestForAsset(from: eznImage)
            }
            eznNotice = "已保存到相册"
        } catch {
            eznNotice = "保存失败：\(error.localizedDescription)"
        }
    }
}

struct EZNShareSheet: UIViewControllerRepresentable {
    let eznItems: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: eznItems, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

struct EZNReferralsScreen: View {
    @EnvironmentObject private var eznStore: EZNWorkspaceStore
    @State private var eznTab = 1

    private var eznRows: [EZNRecord] {
        eznStore.eznAll(.referral).filter { eznTab == 1 ? $0.status == "registered" : $0.status == "purchased" }
    }
    private var eznTotal: Int {
        eznStore.eznAll(.referral).reduce(0) { $0 + Int($1.number) }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                VStack(spacing: 6) {
                    Text("累计获得积分").font(.system(size: 11)).foregroundStyle(EZNTheme.textSecondary)
                    Text("\(eznTotal)").font(.system(size: 38, weight: .bold)).foregroundStyle(EZNTheme.primary)
                    Text("邀请好友注册或购课可获积分奖励").font(.system(size: 10)).foregroundStyle(EZNTheme.textSecondary)
                }
                .padding(18)
                .frame(maxWidth: .infinity)
                .background(LinearGradient(colors: [Color.eznHex(0xFFF4DB), Color.eznHex(0xFFE6B5)], startPoint: .topLeading, endPoint: .bottomTrailing))
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

                HStack(spacing: 0) {
                    ForEach([(1, "已注册"), (2, "已购课")], id: \.0) { eznOption in
                        Button {
                            eznTab = eznOption.0
                        } label: {
                            VStack(spacing: 6) {
                                Text(eznOption.1).font(.system(size: 13, weight: eznTab == eznOption.0 ? .semibold : .regular))
                                    .foregroundStyle(eznTab == eznOption.0 ? EZNTheme.primary : EZNTheme.textSecondary)
                                Capsule().fill(eznTab == eznOption.0 ? EZNTheme.primary : .clear).frame(width: 22, height: 3)
                            }
                            .frame(maxWidth: .infinity).padding(.top, 10)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                }
                .background(.white)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                if eznRows.isEmpty {
                    EZNEmptyState(eznIcon: "person.2", eznTitle: "您还没有邀请记录呦~", eznMessage: "分享海报邀请好友，一起学习一起成长")
                } else {
                    VStack(spacing: 0) {
                        ForEach(eznRows) { eznRow in
                            HStack(spacing: 12) {
                                EZNAvatar(eznName: eznRow.title, eznSize: 38)
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(eznRow.title).font(.system(size: 13, weight: .medium))
                                    Text("\((eznRow.date ?? Date()).eznFormat("yyyy-MM-dd")) · \(eznRow.subtitle)")
                                        .font(.system(size: 10)).foregroundStyle(EZNTheme.textSecondary)
                                }
                                Spacer()
                                Text("+\(Int(eznRow.number))").font(.system(size: 14, weight: .semibold)).foregroundStyle(EZNTheme.success)
                            }
                            .padding(14)
                            if eznRow.id != eznRows.last?.id { Divider() }
                        }
                    }
                    .background(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }

                NavigationLink(value: EZNAppRoute.eznPoster("TASK-INVITE")) {
                    Text("邀请更多好友")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity).frame(height: 48)
                        .background(EZNTheme.primary).clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .buttonStyle(.plain)
            }
            .padding(16)
        }
        .background(EZNTheme.pageBackground.ignoresSafeArea())
        .navigationTitle("邀请记录")
        .navigationBarTitleDisplayMode(.inline)
    }
}
