// Architecture: EventDrivenState
// Layer: Presentation

import SwiftUI

struct EZNAddressesScreen: View {
    @EnvironmentObject private var eznStore: EZNWorkspaceStore
    @Environment(\.dismiss) private var eznDismiss
    @State private var eznNotice: String?
    @State private var eznDeleteTarget: EZNRecord?

    private var eznAddresses: [EZNRecord] {
        eznStore.eznAll(.address).sorted { ($0.eznValue("isDefault") == "true" ? 0 : 1) < ($1.eznValue("isDefault") == "true" ? 0 : 1) }
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 12) {
                    HStack(spacing: 8) {
                        Image(systemName: "info.circle.fill").foregroundStyle(EZNTheme.warning)
                        Text("当您获得活动奖品后，我们将向您的默认收货地址进行发货")
                            .font(.system(size: 11)).foregroundStyle(EZNTheme.warning)
                    }
                    .padding(10)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.eznHex(0xFCF4EB))
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

                    if eznAddresses.isEmpty {
                        EZNEmptyState(eznIcon: "mappin.and.ellipse", eznTitle: "暂无数据～", eznMessage: "添加收货地址后，兑换礼品更便捷")
                    } else {
                        ForEach(eznAddresses) { eznAddress in
                            eznAddressCard(eznAddress)
                        }
                    }
                }
                .padding(16)
                .padding(.bottom, 80)
            }
            if eznAddresses.count < 10 {
                NavigationLink(value: EZNAppRoute.eznAddressForm("")) {
                    Text("新增收货地址")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity).frame(height: 48)
                        .background(EZNTheme.primary)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .buttonStyle(.plain)
                .padding(16)
                .background(.white)
            }
        }
        .background(EZNTheme.pageBackground.ignoresSafeArea())
        .navigationTitle("收货地址")
        .navigationBarTitleDisplayMode(.inline)
        .eznToast($eznNotice)
        .confirmationDialog("您确定删除吗?", isPresented: Binding(
            get: { eznDeleteTarget != nil },
            set: { if !$0 { eznDeleteTarget = nil } }
        ), titleVisibility: .visible) {
            Button("取消", role: .cancel) { eznDeleteTarget = nil }
            Button("确定", role: .destructive) {
                guard let eznTarget = eznDeleteTarget else { return }
                eznDeleteTarget = nil
                Task {
                    _ = await eznStore.eznDelete(eznTarget, eznSuccessNotice: "删除成功～")
                }
            }
        }
    }

    private func eznAddressCard(_ eznAddress: EZNRecord) -> some View {
        let eznIsDefault = eznAddress.eznValue("isDefault") == "true"
        return VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Text(eznAddress.title).font(.system(size: 15, weight: .semibold))
                Text(eznAddress.subtitle).font(.system(size: 12)).foregroundStyle(EZNTheme.textSecondary)
                Spacer()
                if eznIsDefault {
                    HStack(spacing: 3) {
                        Image(systemName: "checkmark.circle.fill").font(.system(size: 11))
                        Text("默认收货地址").font(.system(size: 10))
                    }
                    .foregroundStyle(EZNTheme.primary)
                }
            }
            Text(eznAddress.detail).font(.system(size: 12)).foregroundStyle(EZNTheme.textSecondary).lineSpacing(3)
            Divider()
            HStack {
                if eznIsDefault {
                    Label("默认地址", systemImage: "checkmark.circle.fill")
                        .font(.system(size: 10)).foregroundStyle(EZNTheme.primary)
                    Spacer()
                } else {
                    Spacer()
                }
                NavigationLink(value: EZNAppRoute.eznAddressForm(eznAddress.code)) {
                    Label("编辑", systemImage: "pencil").font(.system(size: 11)).foregroundStyle(EZNTheme.textSecondary)
                }
                .buttonStyle(.plain)
                if !eznIsDefault {
                    Button {
                        eznDeleteTarget = eznAddress
                    } label: {
                        Label("删除", systemImage: "trash").font(.system(size: 11)).foregroundStyle(EZNTheme.danger)
                    }
                    .buttonStyle(.plain)
                    .padding(.leading, 10)
                }
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}

struct EZNAddressFormScreen: View {
    let eznAddressCode: String
    @EnvironmentObject private var eznStore: EZNWorkspaceStore
    @Environment(\.dismiss) private var eznDismiss

    @State private var eznName = ""
    @State private var eznPhone = ""
    @State private var eznDetail = ""
    @State private var eznProvince = ""
    @State private var eznCity = ""
    @State private var eznDistrict = ""
    @State private var eznIsDefault = false
    @State private var eznShowRegion = false
    @State private var eznNotice: String?
    @State private var eznSaving = false

    private var eznExisting: EZNRecord? {
        eznAddressCode.isEmpty ? nil : eznStore.eznRecord(.address, eznAddressCode)
    }
    private var eznHasDefault: Bool {
        eznStore.eznAll(.address).contains { $0.eznValue("isDefault") == "true" && $0.code != eznAddressCode }
    }
    private var eznRegionText: String {
        [eznProvince, eznCity, eznDistrict].filter { !$0.isEmpty }.joined(separator: " ")
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                VStack(spacing: 0) {
                    eznFieldRow("收件人", eznPlaceholder: "请填写收件人姓名", eznText: $eznName, eznLimit: 12)
                    Divider().padding(.leading, 82)
                    HStack(spacing: 8) {
                        Text("手机号码").font(.system(size: 13)).frame(width: 70, alignment: .leading)
                        Text("+86").font(.system(size: 13)).foregroundStyle(EZNTheme.textSecondary)
                        Divider().frame(height: 18)
                        TextField("请填写收件人手机号", text: $eznPhone)
                            .keyboardType(.numberPad)
                            .font(.system(size: 13))
                            .onChange(of: eznPhone) { eznNew in
                                eznPhone = String(eznNew.filter(\.isNumber).prefix(11))
                            }
                    }
                    .padding(14)
                    Divider().padding(.leading, 82)
                    Button {
                        eznShowRegion = true
                    } label: {
                        HStack {
                            Text("所在地区").font(.system(size: 13)).frame(width: 70, alignment: .leading)
                            Text(eznRegionText.isEmpty ? "请选择省市区" : eznRegionText)
                                .font(.system(size: 13)).foregroundStyle(eznRegionText.isEmpty ? EZNTheme.textSecondary : EZNTheme.textPrimary)
                            Spacer()
                            Image(systemName: "chevron.right").font(.system(size: 11)).foregroundStyle(EZNTheme.textSecondary)
                        }
                        .padding(14)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    Divider().padding(.leading, 82)
                    HStack(alignment: .top) {
                        Text("详细地址").font(.system(size: 13)).frame(width: 70, alignment: .leading).padding(.top, 3)
                        TextField("请填写详细地址（2-120 字）", text: $eznDetail, axis: .vertical)
                            .lineLimit(3...5)
                            .font(.system(size: 13))
                            .onChange(of: eznDetail) { eznNew in
                                if eznNew.count > 120 { eznDetail = String(eznNew.prefix(120)) }
                            }
                    }
                    .padding(14)
                }
                .background(.white)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

                Toggle("设为默认收货地址", isOn: $eznIsDefault)
                    .font(.system(size: 13))
                    .tint(EZNTheme.primary)
                    .padding(14)
                    .background(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .disabled(eznAddressCode.isEmpty && eznHasDefault)

                Button {
                    Task { await eznSave() }
                } label: {
                    Text(eznSaving ? "保存中..." : "保存")
                }
                .buttonStyle(EZNPrimaryButtonStyle())
                .disabled(eznSaving)
            }
            .padding(16)
        }
        .background(EZNTheme.pageBackground.ignoresSafeArea())
        .navigationTitle(eznAddressCode.isEmpty ? "新增收货地址" : "编辑收货地址")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { eznPrefill() }
        .sheet(isPresented: $eznShowRegion) {
            EZNRegionPickerSheet(eznProvince: $eznProvince, eznCity: $eznCity, eznDistrict: $eznDistrict)
                .presentationDetents([.medium])
        }
        .eznToast($eznNotice)
    }

    private func eznFieldRow(_ eznTitle: String, eznPlaceholder: String, eznText: Binding<String>, eznLimit: Int) -> some View {
        HStack {
            Text(eznTitle).font(.system(size: 13)).frame(width: 70, alignment: .leading)
            TextField(eznPlaceholder, text: eznText).font(.system(size: 13))
                .onChange(of: eznText.wrappedValue) { eznNew in
                    if eznNew.count > eznLimit { eznText.wrappedValue = String(eznNew.prefix(eznLimit)) }
                }
        }
        .padding(14)
    }

    private func eznPrefill() {
        guard let eznExisting else { return }
        eznName = eznExisting.title
        eznPhone = eznExisting.eznValue("phone") ?? ""
        eznDetail = eznExisting.detail.replacingOccurrences(of: "\(eznExisting.eznValue("province") ?? "") \(eznExisting.eznValue("city") ?? "") \(eznExisting.eznValue("district") ?? "") ", with: "")
        eznProvince = eznExisting.eznValue("province") ?? ""
        eznCity = eznExisting.eznValue("city") ?? ""
        eznDistrict = eznExisting.eznValue("district") ?? ""
        eznIsDefault = eznExisting.eznValue("isDefault") == "true"
        if eznDetail.isEmpty {
            eznDetail = eznExisting.detail
        }
    }

    private func eznSave() async {
        let eznTrimmedName = eznName.eznTrimmed
        let eznTrimmedDetail = eznDetail.eznTrimmed
        guard !eznTrimmedName.isEmpty else { eznNotice = "请添加收件人姓名"; return }
        guard eznPhone.count == 11 else { eznNotice = "请填写收件人手机号"; return }
        guard !eznRegionText.isEmpty else { eznNotice = "请选择省市区"; return }
        guard eznTrimmedDetail.count >= 2 else { eznNotice = "请填写详细地址"; return }
        guard !eznSaving else { return }
        eznSaving = true
        defer { eznSaving = false }
        var eznChanges: [EZNChange] = []
        let eznMakeDefault = eznIsDefault || (!eznHasDefault && eznAddressCode.isEmpty)
        if eznMakeDefault {
            for eznOther in eznStore.eznAll(.address) where eznOther.code != eznAddressCode {
                var eznUpdated = eznOther
                eznUpdated.metadata["isDefault"] = "false"
                eznUpdated.status = ""
                if eznUpdated.eznValue("isDefault") != "true" {
                    eznChanges.append(.eznSave(eznUpdated))
                }
            }
        }
        let eznNew = EZNRecord(
            id: eznExisting?.id ?? UUID(),
            kind: .address,
            code: eznAddressCode.isEmpty ? "ADDR-\(Int(Date().timeIntervalSince1970))" : eznAddressCode,
            title: eznTrimmedName,
            subtitle: "\(eznPhone.prefix(3))****\(eznPhone.suffix(4))",
            detail: "\(eznProvince) \(eznCity) \(eznDistrict) \(eznTrimmedDetail)",
            status: eznMakeDefault ? "default" : "",
            tags: [eznProvince, eznCity, eznDistrict],
            metadata: [
                "phone": eznPhone,
                "province": eznProvince,
                "city": eznCity,
                "district": eznDistrict,
                "isDefault": eznMakeDefault ? "true" : "false"
            ]
        )
        eznChanges.append(.eznSave(eznNew))
        let eznSuccess = await eznStore.eznApply(eznChanges, eznSuccessNotice: "保存成功")
        if eznSuccess { eznDismiss() }
    }
}

struct EZNRegionPickerSheet: View {
    @Binding var eznProvince: String
    @Binding var eznCity: String
    @Binding var eznDistrict: String
    @Environment(\.dismiss) private var eznDismiss
    @State private var eznSelectedProvince = "北京市"
    @State private var eznSelectedCity = "北京市"
    @State private var eznSelectedDistrict = "朝阳区"

    private let eznTree: [String: [String: [String]]] = [
        "北京市": ["北京市": ["东城区", "西城区", "朝阳区", "海淀区", "丰台区", "通州区"]],
        "上海市": ["上海市": ["黄浦区", "徐汇区", "长宁区", "静安区", "浦东新区", "闵行区"]],
        "广东省": ["广州市": ["越秀区", "海珠区", "天河区", "白云区", "番禺区"], "深圳市": ["福田区", "罗湖区", "南山区", "宝安区", "龙岗区"]],
        "浙江省": ["杭州市": ["上城区", "拱墅区", "西湖区", "滨江区", "萧山区"], "宁波市": ["海曙区", "江北区", "镇海区", "鄞州区"]]
    ]

    private var eznProvinces: [String] { Array(eznTree.keys).sorted() }
    private var eznCities: [String] { Array(eznTree[eznSelectedProvince]?.keys ?? [:].keys).sorted() }
    private var eznDistricts: [String] { eznTree[eznSelectedProvince]?[eznSelectedCity] ?? [] }

    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                HStack(spacing: 0) {
                    Picker("省", selection: $eznSelectedProvince) {
                        ForEach(eznProvinces, id: \.self) { Text($0).tag($0) }
                    }
                    .pickerStyle(.wheel)
                    .onChange(of: eznSelectedProvince) { _ in
                        eznSelectedCity = eznCities.first ?? ""
                        eznSelectedDistrict = eznDistricts.first ?? ""
                    }
                    Picker("市", selection: $eznSelectedCity) {
                        ForEach(eznCities, id: \.self) { Text($0).tag($0) }
                    }
                    .pickerStyle(.wheel)
                    .onChange(of: eznSelectedCity) { _ in
                        eznSelectedDistrict = eznDistricts.first ?? ""
                    }
                    Picker("区", selection: $eznSelectedDistrict) {
                        ForEach(eznDistricts, id: \.self) { Text($0).tag($0) }
                    }
                    .pickerStyle(.wheel)
                }
                .frame(height: 200)
                Button("确认") {
                    eznProvince = eznSelectedProvince
                    eznCity = eznSelectedCity
                    eznDistrict = eznSelectedDistrict
                    eznDismiss()
                }
                .buttonStyle(EZNPrimaryButtonStyle())
                .padding(.horizontal, 20)
                Spacer()
            }
            .padding(.top, 16)
            .navigationTitle("选择所在区域")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("取消") { eznDismiss() } }
            }
        }
    }
}
