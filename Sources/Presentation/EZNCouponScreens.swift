// Architecture: EventDrivenState
// Layer: Presentation

import SwiftUI

struct EZNCouponsScreen: View {
    @EnvironmentObject private var eznStore: EZNWorkspaceStore
    @State private var eznStatus = "20"
    @State private var eznExpanded: Set<String> = []
    @State private var eznShowProducts = false
    @State private var eznUseCoupon: EZNRecord?

    private let eznTabs: [(String, String)] = [
        ("20", "可用"), ("21", "待生效"), ("30", "已使用"), ("40", "已过期")
    ]
    private var eznCoupons: [EZNRecord] {
        eznStore.eznAll(.coupon).filter { $0.status == eznStatus }.sorted { $0.code < $1.code }
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 22) {
                    ForEach(eznTabs, id: \.0) { eznTab in
                        let eznCount = eznStore.eznCouponCounts[eznTab.0] ?? 0
                        Button {
                            eznStatus = eznTab.0
                        } label: {
                            VStack(spacing: 6) {
                                Text("\(eznTab.1) (\(eznCount))")
                                    .font(.system(size: 13, weight: eznStatus == eznTab.0 ? .semibold : .regular))
                                    .foregroundStyle(eznStatus == eznTab.0 ? EZNTheme.primary : EZNTheme.textSecondary)
                                Capsule()
                                    .fill(eznStatus == eznTab.0 ? EZNTheme.primary : .clear)
                                    .frame(width: 24, height: 3)
                            }
                            .padding(.top, 12)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 16)
            }
            .background(.white)

            ScrollView {
                VStack(spacing: 12) {
                    if eznCoupons.isEmpty {
                        EZNEmptyState(eznIcon: "ticket", eznTitle: "暂无优惠券~", eznMessage: "参加活动或完成任务可获得优惠券")
                    } else {
                        ForEach(eznCoupons) { eznCoupon in
                            eznCouponCard(eznCoupon)
                        }
                    }
                    NavigationLink(value: EZNAppRoute.eznRedemption) {
                        HStack {
                            Image(systemName: "qrcode.viewfinder").foregroundStyle(EZNTheme.primary)
                            Text("兑换码核销").font(.system(size: 13, weight: .medium))
                            Spacer()
                            Image(systemName: "chevron.right").font(.system(size: 11)).foregroundStyle(EZNTheme.textSecondary)
                        }
                        .padding(14)
                        .background(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
                .padding(16)
            }
        }
        .background(EZNTheme.pageBackground.ignoresSafeArea())
        .navigationTitle("我的优惠券")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $eznUseCoupon) { eznCoupon in
            EZNCouponProductsSheet(eznCoupon: eznCoupon)
        }
    }

    private func eznCouponCard(_ eznCoupon: EZNRecord) -> some View {
        let eznGrayed = eznCoupon.status == "30" || eznCoupon.status == "40"
        let eznPanelExpanded = eznExpanded.contains(eznCoupon.code)
        return VStack(spacing: 0) {
            HStack(spacing: 12) {
                VStack(spacing: 2) {
                    HStack(alignment: .firstTextBaseline, spacing: 2) {
                        Text("¥").font(.system(size: 13, weight: .semibold))
                        Text(String(format: "%.0f", eznCoupon.number / 100)).font(.system(size: 27, weight: .bold))
                    }
                    .foregroundStyle(eznGrayed ? EZNTheme.textSecondary : EZNTheme.danger)
                    Text(eznCoupon.secondaryNumber > 0 ? "满 \(Int(eznCoupon.secondaryNumber / 100)) 可用" : "无门槛")
                        .font(.system(size: 9)).foregroundStyle(EZNTheme.textSecondary)
                }
                .frame(width: 86, height: 68)
                .background(eznGrayed ? EZNTheme.pageBackground : EZNTheme.lightDanger)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                VStack(alignment: .leading, spacing: 5) {
                    Text(eznCoupon.title)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(eznGrayed ? EZNTheme.textSecondary : EZNTheme.textPrimary)
                    Text(eznCoupon.subtitle).font(.system(size: 10)).foregroundStyle(EZNTheme.textSecondary)
                    Text("\((eznCoupon.date ?? Date()).eznFormat("yyyy.MM.dd")) - \((eznCoupon.endDate ?? Date()).eznFormat("yyyy.MM.dd"))")
                        .font(.system(size: 9)).foregroundStyle(EZNTheme.textSecondary)
                }
                Spacer(minLength: 0)
                if eznCoupon.status == "20" {
                    Button("立即使用") {
                        eznUseCoupon = eznCoupon
                    }
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 10).padding(.vertical, 7)
                    .background(EZNTheme.primary)
                    .clipShape(Capsule())
                } else if eznCoupon.status == "21" {
                    Text("待生效")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(EZNTheme.textSecondary)
                        .padding(.horizontal, 10).padding(.vertical, 7)
                        .background(EZNTheme.pageBackground)
                        .clipShape(Capsule())
                }
            }
            .padding(14)
            Divider().overlay(EZNTheme.divider)
            VStack(alignment: .leading, spacing: 4) {
                HStack(alignment: .top) {
                    Text(eznCoupon.detail)
                        .font(.system(size: 10))
                        .foregroundStyle(EZNTheme.textSecondary)
                        .lineLimit(eznPanelExpanded ? nil : 2)
                    Spacer()
                    Button {
                        withAnimation { 
                            if eznPanelExpanded { eznExpanded.remove(eznCoupon.code) }
                            else { eznExpanded.insert(eznCoupon.code) }
                        }
                    } label: {
                        Image(systemName: eznPanelExpanded ? "chevron.up" : "chevron.down")
                            .font(.system(size: 9)).foregroundStyle(EZNTheme.textSecondary)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(12)
        }
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .opacity(eznGrayed ? 0.72 : 1)
    }
}

struct EZNCouponProductsSheet: View {
    let eznCoupon: EZNRecord
    @EnvironmentObject private var eznStore: EZNWorkspaceStore
    @Environment(\.dismiss) private var eznDismiss

    private var eznPackages: [EZNRecord] { eznStore.eznAll(.classPackage) }
    private var eznProducts: [EZNRecord] { eznStore.eznAll(.pointProduct) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    Text("可用商品").font(.system(size: 19, weight: .bold))
                    Text("本券适用于以下课程与商品").font(.system(size: 11)).foregroundStyle(EZNTheme.textSecondary)
                    ForEach(eznPackages) { eznPackage in
                        NavigationLink(value: EZNAppRoute.eznClassPackage(eznPackage.code)) {
                            HStack(spacing: 12) {
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .fill(EZNTheme.paleBlue)
                                    .frame(width: 70, height: 56)
                                    .overlay(Image(systemName: "book.closed.fill").foregroundStyle(EZNTheme.primary))
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(eznPackage.title).font(.system(size: 14, weight: .semibold))
                                    Text(eznPackage.subtitle).font(.system(size: 10)).foregroundStyle(EZNTheme.textSecondary)
                                    HStack {
                                        Text(eznPackage.number.eznYuan()).font(.system(size: 14, weight: .bold)).foregroundStyle(EZNTheme.danger)
                                        Text("\(Int(eznPackage.secondaryNumber)) 课时").font(.system(size: 10)).foregroundStyle(EZNTheme.textSecondary)
                                    }
                                }
                                Spacer()
                                Image(systemName: "chevron.right").font(.system(size: 11)).foregroundStyle(EZNTheme.textSecondary)
                            }
                            .padding(12)
                            .background(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                    if eznCoupon.title.contains("绘本") || eznCoupon.title.contains("积分") {
                        ForEach(eznProducts.prefix(2)) { eznProduct in
                            NavigationLink(value: EZNAppRoute.eznPointsProduct(eznProduct.code)) {
                                HStack(spacing: 12) {
                                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                                        .fill(EZNTheme.lightWarning)
                                        .frame(width: 64, height: 52)
                                        .overlay(Image(systemName: eznProduct.eznIconName).foregroundStyle(EZNTheme.warning))
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(eznProduct.title).font(.system(size: 14, weight: .semibold))
                                        Text("\(Int(eznProduct.number)) 积分").font(.system(size: 12)).foregroundStyle(EZNTheme.danger)
                                    }
                                    Spacer()
                                    Image(systemName: "chevron.right").font(.system(size: 11)).foregroundStyle(EZNTheme.textSecondary)
                                }
                                .padding(12)
                                .background(.white)
                                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(16)
            }
            .background(EZNTheme.pageBackground.ignoresSafeArea())
            .navigationTitle("适用商品")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("关闭") { eznDismiss() } }
            }
            .navigationDestination(for: EZNAppRoute.self) { EZNRouteView(eznRoute: $0) }
        }
        .presentationDetents([.large])
    }
}

struct EZNRedemptionScreen: View {
    @EnvironmentObject private var eznStore: EZNWorkspaceStore
    @State private var eznCode = ""
    @State private var eznLoading = false
    @State private var eznNotice: String?
    @State private var eznShowSuccess = false
    @State private var eznRedeemedProduct = ""

    private let eznValidCodes = ["EDU-2026-8888", "WELCOME2026"]

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                VStack(spacing: 14) {
                    Image(systemName: "ticket.fill")
                        .font(.system(size: 32))
                        .foregroundStyle(EZNTheme.primary)
                        .padding(.top, 18)
                    TextField("请您在此输入核销码", text: $eznCode)
                        .textInputAutocapitalization(.characters)
                        .autocorrectionDisabled()
                        .padding(14)
                        .background(EZNTheme.pageBackground)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    Button {
                        Task { await eznVerify() }
                    } label: {
                        if eznLoading { ProgressView().tint(.white) } else { Text("确认核销") }
                    }
                    .buttonStyle(EZNPrimaryButtonStyle())
                    .disabled(eznLoading)
                    Text("核销码由购买平台提供（内部测试码：EDU-2026-8888）")
                        .font(.system(size: 10)).foregroundStyle(EZNTheme.textSecondary)
                }
                .padding(16)
                .background(.white)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

                VStack(alignment: .leading, spacing: 8) {
                    Label("温馨提示", systemImage: "exclamationmark.circle.fill")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(EZNTheme.warning)
                    Text("• 您购买的核销码仅支持核销一次，请勿将核销码转发给他人")
                    Text("• 如有疑问，请联系购买平台店铺客服")
                }
                .font(.system(size: 11))
                .foregroundStyle(EZNTheme.textSecondary)
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(.white)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
            .padding(16)
        }
        .background(EZNTheme.pageBackground.ignoresSafeArea())
        .navigationTitle("核销")
        .navigationBarTitleDisplayMode(.inline)
        .eznToast($eznNotice)
        .sheet(isPresented: $eznShowSuccess) {
            VStack(spacing: 14) {
                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 46)).foregroundStyle(EZNTheme.success)
                Text("核销成功").font(.system(size: 21, weight: .bold))
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("核销手机号").foregroundStyle(EZNTheme.textSecondary)
                        Spacer()
                        Text(eznMaskedPhone)
                    }
                    HStack {
                        Text("核销商品").foregroundStyle(EZNTheme.textSecondary)
                        Spacer()
                        Text(eznRedeemedProduct)
                    }
                }
                .font(.system(size: 13))
                .padding(14)
                .background(EZNTheme.pageBackground)
                .clipShape(RoundedRectangle(cornerRadius: 10))
                Button("完成") { eznShowSuccess = false }
                    .buttonStyle(EZNPrimaryButtonStyle())
                    .padding(.horizontal, 24)
            }
            .padding(24)
            .presentationDetents([.height(340)])
        }
    }

    private var eznMaskedPhone: String {
        if let eznPhone = eznStore.eznAll(.address).first?.eznValue("phone"), eznPhone.count >= 7 {
            return "\(eznPhone.prefix(3))****\(eznPhone.suffix(4))"
        }
        return "未填写"
    }

    private func eznVerify() async {
        let eznTrimmed = eznCode.eznTrimmed
        guard !eznTrimmed.isEmpty else {
            eznNotice = "请输入核销码"
            return
        }
        guard !eznLoading else { return }
        eznLoading = true
        defer { eznLoading = false }
        try? await Task.sleep(nanoseconds: 1_200_000_000)
        guard eznValidCodes.contains(eznTrimmed.uppercased()) else {
            eznNotice = "核销码无效或已使用"
            return
        }
        let eznCoupon = EZNRecord(
            kind: .coupon,
            code: "CP-\(Int(Date().timeIntervalSince1970))",
            title: "核销兑换券",
            subtitle: "满 299 减 50",
            detail: "通过核销码兑换，适用于系统课与会员购买。",
            status: "20",
            number: 5000,
            secondaryNumber: 29900,
            date: Date(),
            endDate: Calendar.current.date(byAdding: .day, value: 30, to: Date()),
            tags: ["满减券"]
        )
        let eznSuccess = await eznStore.eznSave(eznCoupon, eznSuccessNotice: "核销成功")
        if eznSuccess {
            eznRedeemedProduct = "系统课 · 外教"
            eznCode = ""
            eznShowSuccess = true
        }
    }
}
