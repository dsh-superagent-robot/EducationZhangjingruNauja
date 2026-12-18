// Architecture: EventDrivenState
// Layer: Presentation

import SwiftUI
import PhotosUI

struct EZNFeedbackScreen: View {
    private let eznCategories: [(String, String, String)] = [
        ("1", "课程与约课", "课表、选班、请假与课堂问题"),
        ("2", "学习报告与作业", "作业提交、批改与学习报告问题"),
        ("3", "会员与支付", "会员订阅、订单与退款问题"),
        ("4", "其他建议", "产品功能建议或使用体验反馈")
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                HStack(spacing: 10) {
                    Image(systemName: "bubble.left.and.bubble.right.fill")
                        .font(.system(size: 22)).foregroundStyle(EZNTheme.primary)
                    VStack(alignment: .leading, spacing: 3) {
                        Text("意见反馈").font(.system(size: 18, weight: .bold))
                        Text("我们会在 1 个工作日内处理您的反馈").font(.system(size: 11)).foregroundStyle(EZNTheme.textSecondary)
                    }
                    Spacer()
                }
                .padding(16)
                .background(LinearGradient(colors: [Color.white, Color.eznHex(0xEDF6FF)], startPoint: .topLeading, endPoint: .bottomTrailing))
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

                ForEach(eznCategories, id: \.0) { eznCategory in
                    NavigationLink(value: EZNAppRoute.eznFeedbackForm(eznCategory.0)) {
                        HStack(spacing: 12) {
                            Image(systemName: eznIcon(eznCategory.0))
                                .font(.system(size: 17))
                                .foregroundStyle(EZNTheme.primary)
                                .frame(width: 40, height: 40)
                                .background(EZNTheme.paleBlue)
                                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                            VStack(alignment: .leading, spacing: 3) {
                                Text(eznCategory.1).font(.system(size: 14, weight: .semibold))
                                Text(eznCategory.2).font(.system(size: 10)).foregroundStyle(EZNTheme.textSecondary)
                            }
                            Spacer()
                            Image(systemName: "chevron.right").font(.system(size: 11)).foregroundStyle(EZNTheme.textSecondary)
                        }
                        .padding(14)
                        .background(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(16)
        }
        .background(EZNTheme.pageBackground.ignoresSafeArea())
        .navigationTitle("意见反馈")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func eznIcon(_ eznCode: String) -> String {
        switch eznCode {
        case "1": return "calendar"
        case "2": return "doc.text"
        case "3": return "crown"
        default: return "lightbulb"
        }
    }
}

struct EZNFeedbackFormScreen: View {
    let eznCategory: String
    @Environment(\.dismiss) private var eznDismiss
    @State private var eznContent = ""
    @State private var eznItems: [PhotosPickerItem] = []
    @State private var eznFiles: [String] = []
    @State private var eznSubmitting = false
    @State private var eznNotice: String?
    @State private var eznShowCamera = false
    @State private var eznDidSubmit = false

    private var eznCategoryName: String {
        switch eznCategory {
        case "1": return "课程与约课"
        case "2": return "学习报告与作业"
        case "3": return "会员与支付"
        default: return "其他建议"
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text(eznCategoryName)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(EZNTheme.primary)
                    .padding(.horizontal, 10).padding(.vertical, 5)
                    .background(EZNTheme.paleBlue)
                    .clipShape(Capsule())

                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("问题或建议").font(.system(size: 13, weight: .semibold))
                        Spacer()
                        Text("\(eznContent.count)/500").font(.system(size: 10)).foregroundStyle(EZNTheme.textSecondary)
                    }
                    TextEditor(text: $eznContent)
                        .font(.system(size: 13))
                        .frame(height: 160)
                        .scrollContentBackground(.hidden)
                        .padding(8)
                        .background(EZNTheme.pageBackground)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .overlay(alignment: .topLeading) {
                            if eznContent.isEmpty {
                                Text("请描述您遇到的问题或建议")
                                    .font(.system(size: 13)).foregroundStyle(EZNTheme.textSecondary.opacity(0.7))
                                    .padding(.top, 16).padding(.leading, 13)
                                    .allowsHitTesting(false)
                            }
                        }
                        .onChange(of: eznContent) { eznNew in
                            if eznNew.count > 500 { eznContent = String(eznNew.prefix(500)) }
                        }
                }
                .padding(14)
                .background(.white)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text("上传截图").font(.system(size: 13, weight: .semibold))
                        Spacer()
                        Text("\(eznFiles.count)/9").font(.system(size: 10)).foregroundStyle(EZNTheme.textSecondary)
                    }
                    if !eznFiles.isEmpty {
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 80), spacing: 8)], spacing: 8) {
                            ForEach(eznFiles, id: \.self) { eznFile in
                                ZStack(alignment: .topTrailing) {
                                    if let eznImage = EZNAttachmentStore.eznThumbnail(eznFile) {
                                        Image(uiImage: eznImage).resizable().scaledToFill()
                                            .frame(width: 80, height: 80)
                                            .clipShape(RoundedRectangle(cornerRadius: 8))
                                    }
                                    Button {
                                        EZNAttachmentStore.eznDelete(eznFile)
                                        eznFiles.removeAll { $0 == eznFile }
                                    } label: {
                                        Image(systemName: "xmark.circle.fill").foregroundStyle(.white, .black.opacity(0.6))
                                    }
                                    .buttonStyle(.plain).padding(3)
                                }
                            }
                        }
                    }
                    if eznFiles.count < 9 {
                        PhotosPicker(selection: $eznItems, maxSelectionCount: 9 - eznFiles.count, matching: .images) {
                            Label("添加图片", systemImage: "photo.badge.plus")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundStyle(EZNTheme.primary)
                                .frame(maxWidth: .infinity).frame(height: 42)
                                .background(EZNTheme.paleBlue)
                                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        }
                        .onChange(of: eznItems) { eznNew in
                            Task { await eznLoadImages(eznNew) }
                        }
                    }
                    if EZNCameraPicker.eznIsAvailable && eznFiles.count < 9 {
                        Button {
                            eznShowCamera = true
                        } label: {
                            Label("拍照上传", systemImage: "camera.fill")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundStyle(EZNTheme.primary)
                                .frame(maxWidth: .infinity).frame(height: 42)
                                .background(EZNTheme.pageBackground)
                                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(14)
                .background(.white)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

                Button {
                    Task { await eznSubmit() }
                } label: {
                    if eznSubmitting { ProgressView().tint(.white) } else { Text("提交反馈") }
                }
                .buttonStyle(EZNPrimaryButtonStyle())
                .disabled(eznSubmitting || eznContent.eznTrimmed.isEmpty)

                Text("反馈将发送至客服系统，提交后工作人员会在 1 个工作日内处理。")
                    .font(.system(size: 10)).foregroundStyle(EZNTheme.textSecondary)
            }
            .padding(16)
        }
        .background(EZNTheme.pageBackground.ignoresSafeArea())
        .navigationTitle("填写反馈")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $eznShowCamera) {
            EZNCameraPicker { eznImage in
                if let eznData = eznImage.jpegData(compressionQuality: 0.88),
                   let eznName = try? EZNAttachmentStore.eznSaveImage(eznData, eznPrefix: "feedback"),
                   eznFiles.count < 9 {
                    eznFiles.append(eznName)
                }
            }
            .ignoresSafeArea()
        }
        .eznToast($eznNotice)
        .onDisappear {
            if !eznDidSubmit {
                for eznFile in eznFiles {
                    EZNAttachmentStore.eznDelete(eznFile)
                }
            }
        }
    }

    private func eznLoadImages(_ eznNewItems: [PhotosPickerItem]) async {
        for eznItem in eznNewItems {
            if let eznData = try? await eznItem.loadTransferable(type: Data.self),
               let eznName = try? EZNAttachmentStore.eznSaveImage(eznData, eznPrefix: "feedback") {
                if !eznFiles.contains(eznName) && eznFiles.count < 9 {
                    eznFiles.append(eznName)
                }
            }
        }
        eznItems = []
    }

    private func eznSubmit() async {
        guard !eznSubmitting else { return }
        let eznText = eznContent.eznTrimmed
        guard !eznText.isEmpty else {
            eznNotice = "请描述您遇到的问题或建议"
            return
        }
        eznSubmitting = true
        defer { eznSubmitting = false }
        do {
            try await EZNFeedbackService().eznSendFeedback(eznContent: eznText, eznImageFiles: eznFiles)
            eznDidSubmit = true
            eznNotice = "感谢你的反馈"
            try? await Task.sleep(nanoseconds: 1_000_000_000)
            eznDismiss()
        } catch {
            if error is URLError {
                eznNotice = "网络不可用，请检查网络后重试"
            } else {
                eznNotice = error.localizedDescription
            }
        }
    }
}
