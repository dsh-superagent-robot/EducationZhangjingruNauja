// Architecture: EventDrivenState
// Layer: Presentation

import SwiftUI
import PhotosUI

struct EZNStudentFormScreen: View {
    let eznStudentCode: String
    @EnvironmentObject private var eznStore: EZNWorkspaceStore
    @Environment(\.dismiss) private var eznDismiss

    @State private var eznName = ""
    @State private var eznBirthday = Date()
    @State private var eznAvatarLetter = "M"
    @State private var eznAvatarColor = "blue"
    @State private var eznAvatarFile = ""
    @State private var eznShowAvatarPicker = false
    @State private var eznShowNameEditor = false
    @State private var eznShowBirthday = false
    @State private var eznShowDelete = false
    @State private var eznNameDraft = ""
    @State private var eznNotice: String?
    @State private var eznSaving = false
    @State private var eznPhotoItem: PhotosPickerItem?
    @State private var eznShowCamera = false

    private var eznExisting: EZNRecord? {
        eznStudentCode.isEmpty ? nil : eznStore.eznRecord(.student, eznStudentCode)
    }
    private var eznIsEdit: Bool { !eznStudentCode.isEmpty }
    private var eznMinBirthday: Date {
        Calendar.current.date(byAdding: .month, value: -216, to: Date()) ?? Date()
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                VStack(spacing: 0) {
                    Button {
                        eznShowAvatarPicker = true
                    } label: {
                        HStack(spacing: 12) {
                            eznAvatarPreview
                            Text(eznAvatarFile.isEmpty && eznAvatarLetter.isEmpty ? "请上传头像" : "更换头像")
                                .font(.system(size: 13)).foregroundStyle(EZNTheme.textSecondary)
                            Spacer()
                            Image(systemName: "chevron.right").font(.system(size: 11)).foregroundStyle(EZNTheme.textSecondary)
                        }
                        .padding(14).contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    Divider().padding(.leading, 16)
                    Button {
                        eznNameDraft = eznName
                        eznShowNameEditor = true
                    } label: {
                        HStack {
                            Text("用户昵称").font(.system(size: 13))
                            Spacer()
                            Text(eznName.isEmpty ? "请输入" : eznName)
                                .font(.system(size: 13)).foregroundStyle(eznName.isEmpty ? EZNTheme.textSecondary : EZNTheme.textPrimary)
                            Image(systemName: "chevron.right").font(.system(size: 11)).foregroundStyle(EZNTheme.textSecondary)
                        }
                        .padding(14).contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    Divider().padding(.leading, 16)
                    Button {
                        eznShowBirthday = true
                    } label: {
                        HStack {
                            Text("生日").font(.system(size: 13))
                            Spacer()
                            Text(eznBirthday.eznFormat("yyyy-MM-dd"))
                                .font(.system(size: 13)).foregroundStyle(EZNTheme.textPrimary)
                            Image(systemName: "chevron.right").font(.system(size: 11)).foregroundStyle(EZNTheme.textSecondary)
                        }
                        .padding(14).contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
                .background(.white)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

                Button {
                    Task { await eznSave() }
                } label: {
                    Text(eznSaving ? "保存中..." : "保存")
                }
                .buttonStyle(EZNPrimaryButtonStyle())
                .disabled(eznSaving)

                if eznIsEdit && eznStore.eznStudents.count > 1 {
                    Button(role: .destructive) {
                        eznShowDelete = true
                    } label: {
                        Text("删除学员").font(.system(size: 13, weight: .medium)).frame(maxWidth: .infinity).frame(height: 44)
                            .overlay(RoundedRectangle(cornerRadius: 10).stroke(EZNTheme.danger, lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                }

                Text("昵称仅支持英文字母、空格与点号，最多 15 个字符。")
                    .font(.system(size: 10)).foregroundStyle(EZNTheme.textSecondary)
            }
            .padding(16)
        }
        .background(EZNTheme.pageBackground.ignoresSafeArea())
        .navigationTitle(eznIsEdit ? "编辑学生" : "添加学生")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { eznLoad() }
        .eznToast($eznNotice)
        .sheet(isPresented: $eznShowAvatarPicker) {
            eznAvatarPicker
        }
        .sheet(isPresented: $eznShowNameEditor) {
            EZNStudentNameSheet(eznDraft: $eznNameDraft) {
                eznName = eznNameDraft.eznTrimmed
                eznShowNameEditor = false
            } eznOnCancel: {
                eznShowNameEditor = false
            }
        }
        .sheet(isPresented: $eznShowBirthday) {
            NavigationStack {
                DatePicker("生日", selection: $eznBirthday, in: eznMinBirthday...Date(), displayedComponents: .date)
                    .datePickerStyle(.wheel)
                    .labelsHidden()
                    .padding()
                    .navigationTitle("选择生日")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .confirmationAction) { Button("完成") { eznShowBirthday = false } }
                    }
            }
            .presentationDetents([.medium])
        }
        .confirmationDialog("确定删除这位学员吗？", isPresented: $eznShowDelete, titleVisibility: .visible) {
            Button("删除", role: .destructive) {
                Task {
                    guard let eznExisting else { return }
                    if await eznStore.eznDelete(eznExisting, eznSuccessNotice: "已删除学员") {
                        eznDismiss()
                    }
                }
            }
            Button("取消", role: .cancel) {}
        } message: {
            Text("删除后该学员的学习记录仍会保留在原设备中。")
        }
    }

    private var eznAvatarPreview: some View {
        Group {
            if !eznAvatarFile.isEmpty, let eznImage = EZNAttachmentStore.eznThumbnail(eznAvatarFile) {
                Image(uiImage: eznImage).resizable().scaledToFill()
                    .frame(width: 54, height: 54).clipShape(Circle())
            } else {
                EZNAvatar(eznName: eznAvatarLetter, eznSize: 54, eznColor: eznAvatarColor == "orange" ? EZNTheme.orange : EZNTheme.primary)
            }
        }
    }

    private var eznAvatarPicker: some View {
        NavigationStack {
            VStack(spacing: 18) {
                Text("选择预设头像").font(.system(size: 17, weight: .bold))
                HStack(spacing: 12) {
                    ForEach(["M", "L", "B", "S", "K"], id: \.self) { eznLetter in
                        Button {
                            eznAvatarLetter = eznLetter
                            eznAvatarFile = ""
                        } label: {
                            ZStack(alignment: .bottomTrailing) {
                                EZNAvatar(eznName: eznLetter, eznSize: 52, eznColor: eznLetter == "L" || eznLetter == "K" ? EZNTheme.orange : EZNTheme.primary)
                                if eznAvatarFile.isEmpty && eznAvatarLetter == eznLetter {
                                    Image(systemName: "checkmark.circle.fill").foregroundStyle(EZNTheme.primary).background(.white).clipShape(Circle())
                                }
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
                PhotosPicker(selection: $eznPhotoItem, matching: .images) {
                    Label("自定义头像", systemImage: "photo.badge.plus")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(EZNTheme.primary)
                }
                .onChange(of: eznPhotoItem) { eznNew in
                    guard let eznNew else { return }
                    Task {
                        if let eznData = try? await eznNew.loadTransferable(type: Data.self),
                           let eznName = try? EZNAttachmentStore.eznSaveImage(eznData, eznPrefix: "avatar") {
                            eznAvatarFile = eznName
                        }
                        eznPhotoItem = nil
                    }
                }
                if EZNCameraPicker.eznIsAvailable {
                    Button {
                        eznShowCamera = true
                    } label: {
                        Label("拍照设置头像", systemImage: "camera.fill")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(EZNTheme.primary)
                    }
                    .buttonStyle(.plain)
                }
                Spacer()
                Button("完成") { eznShowAvatarPicker = false }
                    .buttonStyle(EZNPrimaryButtonStyle())
            }
            .padding(20)
            .navigationTitle("头像")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("关闭") { eznShowAvatarPicker = false } }
            }
        }
        .presentationDetents([.medium])
        .sheet(isPresented: $eznShowCamera) {
            EZNCameraPicker { eznImage in
                if let eznData = eznImage.jpegData(compressionQuality: 0.88),
                   let eznName = try? EZNAttachmentStore.eznSaveImage(eznData, eznPrefix: "avatar") {
                    eznAvatarFile = eznName
                }
            }
            .ignoresSafeArea()
        }
    }

    private func eznLoad() {
        guard let eznExisting else {
            let eznLetters = ["M", "L", "B", "S", "K"]
            eznAvatarLetter = eznLetters.randomElement() ?? "M"
            eznBirthday = Calendar.current.date(byAdding: .year, value: -5, to: Date()) ?? Date()
            return
        }
        eznName = eznExisting.title
        eznAvatarLetter = eznExisting.eznValue("avatar") ?? String(eznExisting.title.prefix(1)).uppercased()
        eznAvatarColor = eznExisting.eznValue("color") ?? "blue"
        eznAvatarFile = eznExisting.eznValue("avatarFile") ?? ""
        if let eznDate = eznExisting.date {
            eznBirthday = eznDate
        } else if let eznString = eznExisting.eznValue("birthday") {
            let eznFormatter = DateFormatter()
            eznFormatter.dateFormat = "yyyy-MM-dd"
            eznBirthday = eznFormatter.date(from: eznString) ?? eznBirthday
        }
    }

    private func eznValidateName(_ eznCandidate: String) -> String? {
        let eznTrimmed = eznCandidate.eznTrimmed
        if eznTrimmed.isEmpty { return "请输入学员昵称" }
        if eznTrimmed.count > 15 { return "请输入英文字母, 15个字符以内" }
        if eznTrimmed.lowercased() == "learner" { return "Please fill in a personalized nickname." }
        let eznAllowed = CharacterSet(charactersIn: "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ .")
        if eznTrimmed.unicodeScalars.contains(where: { !eznAllowed.contains($0) }) {
            return "请输入英文字母, 15个字符以内"
        }
        return nil
    }

    private func eznSave() async {
        if let eznError = eznValidateName(eznName) {
            eznNotice = eznError
            return
        }
        if let eznDuplicate = eznStore.eznStudents.first(where: { $0.title.lowercased() == eznName.eznTrimmed.lowercased() && $0.code != eznStudentCode }) {
            eznNotice = "Learner's nickname cannot be repeated, please re-enter"
            _ = eznDuplicate
            return
        }
        guard !eznSaving else { return }
        eznSaving = true
        defer { eznSaving = false }
        let eznAge = Calendar.current.dateComponents([.year], from: eznBirthday, to: Date()).year ?? 0
        let eznRecord = EZNRecord(
            id: eznExisting?.id ?? UUID(),
            kind: .student,
            code: eznStudentCode.isEmpty ? "STU-\(Int(Date().timeIntervalSince1970))" : eznStudentCode,
            title: eznName.eznTrimmed,
            subtitle: "\(max(0, eznAge))岁",
            status: "active",
            number: Double(max(0, eznAge)),
            date: eznBirthday,
            tags: eznExisting?.tags ?? ["G1"],
            metadata: [
                "avatar": eznAvatarLetter,
                "color": eznAvatarColor,
                "avatarFile": eznAvatarFile,
                "birthday": eznBirthday.eznFormat("yyyy-MM-dd"),
                "level": eznExisting?.eznValue("level") ?? "G1"
            ]
        )
        if await eznStore.eznSave(eznRecord, eznSuccessNotice: "保存成功") {
            eznDismiss()
        }
    }
}

struct EZNStudentNameSheet: View {
    @Binding var eznDraft: String
    let eznOnConfirm: () -> Void
    let eznOnCancel: () -> Void
    @State private var eznError: String?

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 12) {
                TextField("请输入英文昵称", text: $eznDraft)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .padding(14)
                    .background(EZNTheme.pageBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                if let eznError {
                    Text(eznError).font(.system(size: 11)).foregroundStyle(EZNTheme.danger)
                }
                Text("仅支持英文字母、空格与点号，最多 15 个字符。")
                    .font(.system(size: 10)).foregroundStyle(EZNTheme.textSecondary)
                Spacer()
            }
            .padding(16)
            .navigationTitle("学员昵称")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("取消") { eznOnCancel() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        let eznTrimmed = eznDraft.eznTrimmed
                        if eznTrimmed.isEmpty {
                            eznError = "can not be empty"
                        } else if eznTrimmed.lowercased() == "learner" {
                            eznError = "Please fill in a personalized nickname."
                        } else if eznTrimmed.count > 15 {
                            eznError = "请输入英文字母, 15个字符以内"
                        } else {
                            let eznAllowed = CharacterSet(charactersIn: "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ .")
                            if eznTrimmed.unicodeScalars.contains(where: { !eznAllowed.contains($0) }) {
                                eznError = "请输入英文字母, 15个字符以内"
                            } else {
                                eznOnConfirm()
                            }
                        }
                    }
                }
            }
        }
        .presentationDetents([.height(260)])
    }
}
