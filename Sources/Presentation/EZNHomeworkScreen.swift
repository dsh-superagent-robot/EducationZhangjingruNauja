// Architecture: EventDrivenState
// Layer: Presentation

import SwiftUI
import PhotosUI
import AVKit

struct EZNHomeworkScreen: View {
    let eznClassroomCode: String
    @EnvironmentObject private var eznStore: EZNWorkspaceStore
    @State private var eznExpanded: Set<String> = []
    @State private var eznNotice: String?
    @State private var eznViewerFile: String?

    private var eznClassroom: EZNRecord? { eznStore.eznRecord(.classroom, eznClassroomCode) }
    private var eznHomeworks: [EZNRecord] { eznStore.eznHomeworks(eznClassroomCode: eznClassroomCode) }

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                if let eznClassroom {
                    eznClassroomHeader(eznClassroom)
                }
                if !eznHomeworks.isEmpty && eznHomeworks.allSatisfy({ $0.status == "feedback" }) {
                    VStack(spacing: 8) {
                        Image(systemName: "checkmark.seal.fill")
                            .font(.system(size: 40))
                            .foregroundStyle(EZNTheme.success)
                        Text("宝宝的作业都已上传").font(.system(size: 18, weight: .semibold))
                        Text("点个大大的赞吧~").font(.system(size: 12)).foregroundStyle(EZNTheme.textSecondary)
                    }
                    .padding(24)
                    .frame(maxWidth: .infinity)
                    .background(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
                if eznHomeworks.isEmpty {
                    EZNEmptyState(eznIcon: "doc.text", eznTitle: "本节课暂无作业")
                } else {
                    EZNNoticeBanner(eznText: "请分别在各作业项下上传图片或视频，提交后老师会尽快批改。", eznColor: EZNTheme.primary)
                    ForEach(eznHomeworks) { eznHomework in
                        eznHomeworkPanel(eznHomework)
                    }
                }
            }
            .padding(16)
        }
        .background(EZNTheme.pageBackground.ignoresSafeArea())
        .navigationTitle("课堂作业")
        .navigationBarTitleDisplayMode(.inline)
        .eznToast($eznNotice)
        .sheet(item: Binding(
            get: { eznViewerFile.map(EZNMediaSelection.init) },
            set: { eznViewerFile = $0?.eznFile }
        )) { eznSelection in
            EZNMediaViewerSheet(eznFile: eznSelection.eznFile)
        }
    }

    private func eznClassroomHeader(_ eznClassroom: EZNRecord) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text(eznClassroom.subtitle).font(.system(size: 11)).foregroundStyle(EZNTheme.primary)
                    Text(eznClassroom.title).font(.system(size: 20, weight: .bold))
                }
                Spacer()
                EZNAvatar(eznName: eznClassroom.eznValue("teacher") ?? "Emma", eznSize: 40)
            }
            HStack(spacing: 12) {
                Label("上课时间：\((eznClassroom.date ?? Date()).eznFormat("M月d日 HH:mm"))", systemImage: "clock")
                Label(eznClassroom.eznValue("teacher") ?? "Emma", systemImage: "person")
            }
            .font(.system(size: 10))
            .foregroundStyle(EZNTheme.textSecondary)
            HStack(spacing: 8) {
                Image(systemName: "info.circle.fill").foregroundStyle(EZNTheme.primary)
                Text("作业要求与位置请展开各作业项查看")
                    .font(.system(size: 11))
                    .foregroundStyle(EZNTheme.primary)
            }
            .padding(9)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(EZNTheme.paleBlue)
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        }
        .padding(14)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private func eznHomeworkPanel(_ eznHomework: EZNRecord) -> some View {
        let eznPanelExpanded = eznExpanded.contains(eznHomework.code)
        return VStack(spacing: 0) {
            Button {
                withAnimation(.easeInOut(duration: 0.2)) {
                    if eznPanelExpanded { eznExpanded.remove(eznHomework.code) }
                    else { eznExpanded.insert(eznHomework.code) }
                }
            } label: {
                HStack(spacing: 10) {
                    Image(systemName: eznHomework.status == "unfinished" ? "square.and.arrow.up" : (eznHomework.status == "feedback" ? "text.bubble.fill" : "clock"))
                        .font(.system(size: 16))
                        .foregroundStyle(eznHomework.status == "feedback" ? EZNTheme.success : EZNTheme.primary)
                    VStack(alignment: .leading, spacing: 3) {
                        Text(eznHomework.title).font(.system(size: 14, weight: .semibold)).foregroundStyle(EZNTheme.textPrimary)
                        Text(eznHomework.subtitle).font(.system(size: 10)).foregroundStyle(EZNTheme.textSecondary)
                    }
                    Spacer()
                    eznStatusTag(eznHomework.status)
                    Image(systemName: eznPanelExpanded ? "chevron.up" : "chevron.down")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(EZNTheme.textSecondary)
                }
                .padding(14)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            if eznPanelExpanded {
                Divider()
                eznHomeworkDetail(eznHomework)
            }
        }
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private func eznStatusTag(_ eznStatus: String) -> some View {
        switch eznStatus {
        case "unfinished": return EZNTag(eznText: "待上传", eznForeground: EZNTheme.warning, eznBackground: EZNTheme.lightWarning)
        case "feedback": return EZNTag(eznText: "已反馈", eznForeground: EZNTheme.success, eznBackground: EZNTheme.lightSuccess)
        case "submitted": return EZNTag(eznText: "待反馈", eznForeground: EZNTheme.primary, eznBackground: EZNTheme.paleBlue)
        default: return EZNTag(eznText: "待处理")
        }
    }

    private func eznHomeworkDetail(_ eznHomework: EZNRecord) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 5) {
                Text("作业要求").font(.system(size: 12, weight: .semibold))
                Text(eznHomework.detail)
                    .font(.system(size: 11))
                    .foregroundStyle(EZNTheme.textSecondary)
                    .lineSpacing(3)
                    .padding(10)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(EZNTheme.lightDanger.opacity(0.55))
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                if let eznPosition = eznHomework.eznValue("position") {
                    HStack(spacing: 5) {
                        Text("作业位置：").foregroundStyle(EZNTheme.textSecondary)
                        Text(eznPosition)
                    }
                    .font(.system(size: 10))
                }
            }

            if eznHomework.status == "feedback" {
                VStack(alignment: .leading, spacing: 6) {
                    Text("老师反馈").font(.system(size: 12, weight: .semibold))
                    Text(eznHomework.eznValue("feedback") ?? "老师已批改本次作业。")
                        .font(.system(size: 11))
                        .foregroundStyle(EZNTheme.textPrimary)
                        .lineSpacing(3)
                        .padding(10)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(EZNTheme.lightSuccess)
                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                }
            }

            if eznHomework.status != "feedback" {
                eznMediaEditor(eznHomework)
            } else {
                NavigationLink(value: EZNAppRoute.eznHomeworkDetail(eznHomework.code)) {
                    Text("查看作业详情")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(EZNTheme.primary)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(14)
    }

    private func eznMediaEditor(_ eznHomework: EZNRecord) -> some View {
        let eznFiles = EZNAttachmentStore.eznFiles(from: eznHomework.eznValue("files") ?? "")
        let eznMaxImages = Int(eznHomework.eznValue("maxImages") ?? "6") ?? 6
        let eznMaxVideos = Int(eznHomework.eznValue("maxVideos") ?? "1") ?? 1
        let eznCanImage = (eznHomework.eznValue("type") ?? "image") != "video" || eznMaxImages > 0
        let eznCanVideo = (eznHomework.eznValue("type") ?? "image") != "image" || eznMaxVideos > 0
        return VStack(alignment: .leading, spacing: 10) {
            Text("已提交素材").font(.system(size: 12, weight: .semibold))
            if eznFiles.isEmpty {
                Text("还没有上传素材").font(.system(size: 11)).foregroundStyle(EZNTheme.textSecondary)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(eznFiles, id: \.self) { eznFile in
                            Button {
                                if eznFile.hasSuffix(".mov") || eznFile.hasSuffix(".mp4") {
                                    eznViewerFile = eznFile
                                } else {
                                    eznViewerFile = eznFile
                                }
                            } label: {
                                eznFileThumbnail(eznFile)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            EZNInlineImagePicker(eznHomework: eznHomework, eznMaxImages: eznMaxImages, eznMaxVideos: eznMaxVideos, eznNotice: $eznNotice)
            if eznHomework.status == "unfinished" {
                Button {
                    Task { await eznSubmit(eznHomework) }
                } label: {
                    Text("提交作业")
                }
                .buttonStyle(EZNPrimaryButtonStyle(eznHeight: 44))
            } else if eznHomework.status == "submitted" {
                HStack {
                    Text("已提交，等待老师批改").font(.system(size: 11)).foregroundStyle(EZNTheme.textSecondary)
                    Spacer()
                    Button("删除重传") { Task { await eznReset(eznHomework) } }
                        .font(.system(size: 11)).foregroundStyle(EZNTheme.danger)
                }
            }
        }
    }

    private func eznFileThumbnail(_ eznFile: String) -> some View {
        Group {
            if eznFile.hasSuffix(".mov") || eznFile.hasSuffix(".mp4") {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(Color.black.opacity(0.8))
                    .frame(width: 76, height: 76)
                    .overlay(Image(systemName: "play.circle.fill").font(.system(size: 24)).foregroundStyle(.white))
            } else if let eznImage = EZNAttachmentStore.eznThumbnail(eznFile) {
                Image(uiImage: eznImage)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 76, height: 76)
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            } else {
                RoundedRectangle(cornerRadius: 8).fill(EZNTheme.pageBackground).frame(width: 76, height: 76)
                    .overlay(Image(systemName: "photo").foregroundStyle(EZNTheme.textSecondary))
            }
        }
    }

    private func eznSubmit(_ eznHomework: EZNRecord) async {
        let eznFiles = EZNAttachmentStore.eznFiles(from: eznHomework.eznValue("files") ?? "")
        guard !eznFiles.isEmpty else {
            eznNotice = "请先上传作业哦"
            return
        }
        var eznUpdated = eznHomework
        eznUpdated.status = "submitted"
        eznUpdated.number = 1
        eznUpdated.metadata["submitDate"] = Date().eznFormat("yyyy-MM-dd HH:mm")
        _ = await eznStore.eznSave(eznUpdated, eznSuccessNotice: "作业提交成功")
    }

    private func eznReset(_ eznHomework: EZNRecord) async {
        for eznFile in EZNAttachmentStore.eznFiles(from: eznHomework.eznValue("files") ?? "") {
            EZNAttachmentStore.eznDelete(eznFile)
        }
        var eznUpdated = eznHomework
        eznUpdated.status = "unfinished"
        eznUpdated.number = 0
        eznUpdated.metadata["files"] = ""
        _ = await eznStore.eznSave(eznUpdated, eznSuccessNotice: "已删除，可重新上传")
    }
}

struct EZNInlineImagePicker: View {
    let eznHomework: EZNRecord
    let eznMaxImages: Int
    let eznMaxVideos: Int
    @Binding var eznNotice: String?
    @EnvironmentObject private var eznStore: EZNWorkspaceStore
    @State private var eznImageItems: [PhotosPickerItem] = []
    @State private var eznVideoItems: [PhotosPickerItem] = []
    @State private var eznUploading = false

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if eznMaxImages > 0 {
                PhotosPicker(selection: $eznImageItems, maxSelectionCount: eznMaxImages, matching: .images) {
                    Label("上传作业图片（最多 \(eznMaxImages) 张）", systemImage: "photo.badge.plus")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(EZNTheme.primary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(EZNTheme.paleBlue)
                        .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                }
                .onChange(of: eznImageItems) { eznNewItems in
                    guard !eznNewItems.isEmpty else { return }
                    Task { await eznLoad(eznNewItems, eznVideo: false) }
                }
            }
            if eznMaxVideos > 0 {
                PhotosPicker(selection: $eznVideoItems, maxSelectionCount: eznMaxVideos, matching: .videos) {
                    Label("上传作业视频（最多 \(eznMaxVideos) 个）", systemImage: "video.badge.plus")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(EZNTheme.primary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(EZNTheme.paleBlue)
                        .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                }
                .onChange(of: eznVideoItems) { eznNewItems in
                    guard !eznNewItems.isEmpty else { return }
                    Task { await eznLoad(eznNewItems, eznVideo: true) }
                }
            }
            if eznUploading {
                HStack(spacing: 6) {
                    ProgressView().scaleEffect(0.7)
                    Text("素材处理中，请稍等").font(.system(size: 10)).foregroundStyle(EZNTheme.textSecondary)
                }
            }
        }
    }

    private func eznLoad(_ eznItems: [PhotosPickerItem], eznVideo: Bool) async {
        guard !eznUploading else { return }
        eznUploading = true
        defer { eznUploading = false }
        var eznFileNames = EZNAttachmentStore.eznFiles(from: eznHomework.eznValue("files") ?? "")
        for eznItem in eznItems {
            do {
                if let eznData = try await eznItem.loadTransferable(type: Data.self) {
                    if eznVideo {
                        let eznName = try EZNAttachmentStore.eznSaveVideo(eznData)
                        eznFileNames.append(eznName)
                    } else {
                        let eznName = try EZNAttachmentStore.eznSaveImage(eznData, eznPrefix: "homework")
                        eznFileNames.append(eznName)
                    }
                }
            } catch {
                eznNotice = "素材处理失败：\(error.localizedDescription)"
            }
        }
        var eznUpdated = eznHomework
        eznUpdated.metadata["files"] = eznFileNames.joined(separator: ",")
        _ = await eznStore.eznSave(eznUpdated)
        eznImageItems = []
        eznVideoItems = []
    }
}

struct EZNHomeworkDetailScreen: View {
    let eznHomeworkCode: String
    @EnvironmentObject private var eznStore: EZNWorkspaceStore
    @Environment(\.dismiss) private var eznDismiss
    @State private var eznViewerFile: String?
    @State private var eznConfirmDelete = false

    private var eznHomework: EZNRecord? {
        eznStore.eznRecords.first { $0.kind == .homeworkItem && $0.code == eznHomeworkCode }
    }

    var body: some View {
        ScrollView {
            if let eznHomework {
                VStack(alignment: .leading, spacing: 14) {
                    VStack(alignment: .leading, spacing: 5) {
                        Text(eznHomework.title).font(.system(size: 22, weight: .bold))
                        Text(eznHomework.subtitle).font(.system(size: 12)).foregroundStyle(EZNTheme.textSecondary)
                    }
                    let eznFiles = EZNAttachmentStore.eznFiles(from: eznHomework.eznValue("files") ?? "")
                    if eznFiles.isEmpty {
                        Text("老师还未收到本次作业素材").font(.system(size: 13)).foregroundStyle(EZNTheme.textSecondary)
                    } else {
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 100), spacing: 8)], spacing: 8) {
                            ForEach(eznFiles, id: \.self) { eznFile in
                                Button { eznViewerFile = eznFile } label: {
                                    if let eznImage = EZNAttachmentStore.eznThumbnail(eznFile) {
                                        Image(uiImage: eznImage).resizable().scaledToFill().frame(height: 100)
                                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                    } else {
                                        RoundedRectangle(cornerRadius: 10).fill(Color.black).frame(height: 100)
                                            .overlay(Image(systemName: "play.circle.fill").foregroundStyle(.white))
                                    }
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    VStack(alignment: .leading, spacing: 6) {
                        Text("老师反馈").font(.system(size: 14, weight: .semibold))
                        Text(eznHomework.eznValue("feedback") ?? "老师还未对作业进行反馈")
                            .font(.system(size: 12))
                            .foregroundStyle(EZNTheme.textSecondary)
                            .lineSpacing(3)
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(EZNTheme.lightSuccess)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    Button(role: .destructive) { eznConfirmDelete = true } label: {
                        Text("删除作业").font(.system(size: 13, weight: .medium)).frame(maxWidth: .infinity).frame(height: 44)
                            .overlay(RoundedRectangle(cornerRadius: 10).stroke(EZNTheme.danger, lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                }
                .padding(16)
            }
        }
        .background(EZNTheme.pageBackground.ignoresSafeArea())
        .navigationTitle("作业详情")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: Binding(
            get: { eznViewerFile.map(EZNMediaSelection.init) },
            set: { eznViewerFile = $0?.eznFile }
        )) { eznSelection in
            EZNMediaViewerSheet(eznFile: eznSelection.eznFile)
        }
        .confirmationDialog("是否确认删除作业?", isPresented: $eznConfirmDelete, titleVisibility: .visible) {
            Button("删除", role: .destructive) {
                Task {
                    guard let eznHomework else { return }
                    for eznFile in EZNAttachmentStore.eznFiles(from: eznHomework.eznValue("files") ?? "") {
                        EZNAttachmentStore.eznDelete(eznFile)
                    }
                    var eznUpdated = eznHomework
                    eznUpdated.status = "unfinished"
                    eznUpdated.metadata["files"] = ""
                    _ = await eznStore.eznSave(eznUpdated, eznSuccessNotice: "作业删除成功")
                    eznDismiss()
                }
            }
            Button("取消", role: .cancel) {}
        }
    }
}

struct EZNMediaSelection: Identifiable {
    let eznFile: String
    var id: String { eznFile }
}

struct EZNMediaViewerSheet: View {
    let eznFile: String
    @Environment(\.dismiss) private var eznDismiss

    var body: some View {
        NavigationStack {
            Group {
                if eznFile.hasSuffix(".mov") || eznFile.hasSuffix(".mp4") {
                    VideoPlayer(player: AVPlayer(url: EZNAttachmentStore.eznURL(eznFile)))
                        .ignoresSafeArea()
                } else if let eznImage = EZNAttachmentStore.eznImage(eznFile) {
                    Image(uiImage: eznImage)
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(.black)
                } else {
                    EZNEmptyState(eznIcon: "photo", eznTitle: "图片无法读取")
                }
            }
            .background(.black)
            .navigationTitle("作业素材")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("关闭") { eznDismiss() }
                }
            }
        }
    }
}
