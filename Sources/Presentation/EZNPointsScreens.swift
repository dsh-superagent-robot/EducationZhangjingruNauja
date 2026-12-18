// Architecture: EventDrivenState
// Layer: Presentation

import SwiftUI

struct EZNPointsScreen: View {
    @EnvironmentObject private var eznStore: EZNWorkspaceStore
    @EnvironmentObject private var eznMembership: EZNMembershipStore
    @State private var eznShowExpiry = false

    private var eznProducts: [EZNRecord] { Array(eznStore.eznAll(.pointProduct).prefix(4)) }

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                VStack(alignment: .leading, spacing: 14) {
                    HStack {
                        Image(systemName: "star.circle.fill").font(.system(size: 20)).foregroundStyle(EZNTheme.gold)
                        Text("可用积分").font(.system(size: 13, weight: .medium))
                        Spacer()
                        NavigationLink(value: EZNAppRoute.eznPointsLedger) {
                            HStack(spacing: 4) {
                                Text("支出明细").font(.system(size: 11))
                                Image(systemName: "chevron.right").font(.system(size: 9))
                            }
                            .foregroundStyle(EZNTheme.primary)
                            .padding(.horizontal, 10).padding(.vertical, 6)
                            .background(.white).clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                    Text("\(eznStore.eznPointBalance)").font(.system(size: 42, weight: .bold)).foregroundStyle(EZNTheme.primary)
                    Button {
                        eznShowExpiry = true
                    } label: {
                        HStack(spacing: 4) {
                            Text("最早过期时间：2027-01-31 23:59")
                            Image(systemName: "questionmark.circle")
                        }
                        .font(.system(size: 10))
                        .foregroundStyle(EZNTheme.textSecondary)
                    }
                    .buttonStyle(.plain)
                }
                .padding(18)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(LinearGradient(colors: [Color.eznHex(0xFFF7E4), Color.eznHex(0xFFEBC2)], startPoint: .topLeading, endPoint: .bottomTrailing))
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))

                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Label("积分商城", systemImage: "bag.fill")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(EZNTheme.textPrimary)
                        Spacer()
                        NavigationLink(value: EZNAppRoute.eznPointsStore) {
                            HStack(spacing: 2) {
                                Text("查看更多").font(.system(size: 11))
                                Image(systemName: "chevron.right").font(.system(size: 9))
                            }
                            .foregroundStyle(EZNTheme.textSecondary)
                        }
                        .buttonStyle(.plain)
                    }
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            ForEach(eznProducts) { eznProduct in
                                NavigationLink(value: EZNAppRoute.eznPointsProduct(eznProduct.code)) {
                                    VStack(alignment: .leading, spacing: 6) {
                                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                                            .fill(LinearGradient(colors: [EZNTheme.paleBlue, Color.eznHex(0xD9E9FF)], startPoint: .top, endPoint: .bottom))
                                            .frame(width: 100, height: 100)
                                            .overlay(Image(systemName: eznProduct.eznIconName).font(.system(size: 30)).foregroundStyle(EZNTheme.primary))
                                        Text(eznProduct.title).font(.system(size: 11, weight: .medium)).lineLimit(1)
                                        Text("\(Int(eznProduct.number)) 积分").font(.system(size: 11, weight: .semibold)).foregroundStyle(EZNTheme.danger)
                                    }
                                    .frame(width: 102)
                                    .contentShape(Rectangle())
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
                .padding(14)
                .background(.white)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

                VStack(alignment: .leading, spacing: 10) {
                    Text("赚积分").font(.system(size: 15, weight: .semibold))
                    NavigationLink(value: EZNAppRoute.eznTaskCenter) {
                        HStack(spacing: 12) {
                            Image(systemName: "square.and.arrow.up.fill").font(.system(size: 20)).foregroundStyle(.white)
                                .frame(width: 46, height: 46)
                                .background(LinearGradient(colors: [EZNTheme.warning, EZNTheme.orange], startPoint: .top, endPoint: .bottom))
                                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            VStack(alignment: .leading, spacing: 3) {
                                Text("分享活动").font(.system(size: 14, weight: .semibold))
                                Text("每分享 1 个家长最多可得 300 积分").font(.system(size: 10)).foregroundStyle(EZNTheme.textSecondary)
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
                    HStack {
                        Image(systemName: "clock.arrow.circlepath").foregroundStyle(EZNTheme.textSecondary)
                        Text("更多活动敬请期待").font(.system(size: 12)).foregroundStyle(EZNTheme.textSecondary)
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(EZNTheme.divider, style: StrokeStyle(lineWidth: 1, dash: [5])))
                }
            }
            .padding(16)
        }
        .background(EZNTheme.pageBackground.ignoresSafeArea())
        .navigationTitle("我的积分")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $eznShowExpiry) {
            VStack(alignment: .leading, spacing: 14) {
                Text("剩余积分有效期").font(.system(size: 19, weight: .bold))
                Text("每笔积分独立计算有效期，活动积分以活动发放规则为准。")
                    .font(.system(size: 12)).foregroundStyle(EZNTheme.textSecondary)
                ForEach([("1130 积分", "2027-01-31 23:59"), ("150 积分", "2026-12-31 23:59")], id: \.0) { eznItem in
                    HStack {
                        Text(eznItem.0).font(.system(size: 13, weight: .medium))
                        Spacer()
                        Text("有效期 \(eznItem.1)").font(.system(size: 10)).foregroundStyle(EZNTheme.textSecondary)
                    }
                    .padding(12).background(EZNTheme.pageBackground).clipShape(RoundedRectangle(cornerRadius: 9))
                }
                Spacer()
            }
            .padding(20)
            .presentationDetents([.height(300)])
        }
    }
}

struct EZNPointsLedgerScreen: View {
    @EnvironmentObject private var eznStore: EZNWorkspaceStore
    @State private var eznTab = 0
    @State private var eznShowRules = false

    private var eznRows: [EZNRecord] {
        let eznAll = eznStore.eznAll(.pointLedger).sorted { ($0.date ?? .distantPast) > ($1.date ?? .distantPast) }
        if eznTab == 0 { return eznAll }
        if eznTab == 1 { return eznAll.filter { $0.number > 0 } }
        return eznAll.filter { $0.number < 0 }
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                ForEach(["全部", "收入", "支出"], id: \.self) { eznTitle in
                    let eznIndex = ["全部", "收入", "支出"].firstIndex(of: eznTitle) ?? 0
                    Button {
                        eznTab = eznIndex
                    } label: {
                        VStack(spacing: 6) {
                            Text(eznTitle).font(.system(size: 13, weight: eznTab == eznIndex ? .semibold : .regular))
                                .foregroundStyle(eznTab == eznIndex ? EZNTheme.primary : EZNTheme.textSecondary)
                            Capsule().fill(eznTab == eznIndex ? EZNTheme.primary : .clear).frame(width: 24, height: 3)
                        }
                        .frame(maxWidth: .infinity).padding(.top, 10)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
            .background(.white)
            ScrollView {
                VStack(spacing: 10) {
                    if eznRows.isEmpty {
                        EZNEmptyState(eznIcon: "list.bullet", eznTitle: "暂无积分变动记录")
                    } else {
                        ForEach(eznRows) { eznRow in
                            HStack(alignment: .top, spacing: 12) {
                                Text(eznRow.number > 0 ? "增加" : (eznRow.status == "FREEZE" ? "冻结" : "消耗"))
                                    .font(.system(size: 10, weight: .medium))
                                    .foregroundStyle(eznRow.number > 0 ? EZNTheme.success : EZNTheme.warning)
                                    .padding(.horizontal, 7).padding(.vertical, 4)
                                    .background(eznRow.number > 0 ? EZNTheme.lightSuccess : EZNTheme.lightWarning)
                                    .clipShape(RoundedRectangle(cornerRadius: 5))
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(eznRow.title).font(.system(size: 13, weight: .medium))
                                    Text(eznRow.subtitle).font(.system(size: 10)).foregroundStyle(EZNTheme.textSecondary)
                                    Text((eznRow.date ?? Date()).eznFormat("yyyy-MM-dd HH:mm"))
                                        .font(.system(size: 9)).foregroundStyle(EZNTheme.textSecondary)
                                }
                                Spacer()
                                Text("\(eznRow.number > 0 ? "+" : "")\(Int(eznRow.number))")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundStyle(eznRow.number > 0 ? EZNTheme.success : EZNTheme.warning)
                            }
                            .padding(14)
                            .background(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        }
                    }
                }
                .padding(16)
            }
        }
        .background(EZNTheme.pageBackground.ignoresSafeArea())
        .navigationTitle("积分明细")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("规则") { eznShowRules = true }
            }
        }
        .sheet(isPresented: $eznShowRules) { NavigationStack { EZNPointsRulesScreen() } }
    }
}

struct EZNPointsStoreScreen: View {
    @EnvironmentObject private var eznStore: EZNWorkspaceStore
    @State private var eznCategory = "全部"

    private let eznCategories = ["全部", "实体礼品", "课程权益"]
    private var eznProducts: [EZNRecord] {
        let eznAll = eznStore.eznAll(.pointProduct)
        if eznCategory == "全部" { return eznAll }
        return eznAll.filter { $0.eznValue("category") == eznCategory }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                HStack {
                    Text("可用积分").font(.system(size: 12)).foregroundStyle(EZNTheme.textSecondary)
                    Text("\(eznStore.eznPointBalance)").font(.system(size: 22, weight: .bold)).foregroundStyle(EZNTheme.primary)
                    Spacer()
                    NavigationLink(value: EZNAppRoute.eznPoints) {
                        Text("积分明细").font(.system(size: 11)).foregroundStyle(EZNTheme.primary)
                    }
                    .buttonStyle(.plain)
                }
                .padding(14)
                .background(.white)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

                ZStack(alignment: .bottomLeading) {
                    LinearGradient(colors: [Color.eznHex(0xFFF3D7), Color.eznHex(0xFFD89B)], startPoint: .topLeading, endPoint: .bottomTrailing)
                    VStack(alignment: .leading, spacing: 4) {
                        Text("积分换好礼").font(.system(size: 18, weight: .bold))
                        Text("精选绘本、定制周边与课程权益").font(.system(size: 11)).foregroundStyle(EZNTheme.textSecondary)
                    }
                    .padding(16)
                    Image(systemName: "gift.fill").font(.system(size: 50)).foregroundStyle(.white.opacity(0.5)).frame(maxWidth: .infinity, alignment: .trailing).padding(.trailing, 20)
                }
                .frame(height: 100)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(eznCategories, id: \.self) { eznTitle in
                            Button {
                                eznCategory = eznTitle
                            } label: {
                                Text(eznTitle)
                                    .font(.system(size: 12, weight: eznCategory == eznTitle ? .semibold : .regular))
                                    .foregroundStyle(eznCategory == eznTitle ? .white : EZNTheme.textSecondary)
                                    .padding(.horizontal, 14).padding(.vertical, 7)
                                    .background(eznCategory == eznTitle ? EZNTheme.primary : .white)
                                    .clipShape(Capsule())
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }

                if eznProducts.isEmpty {
                    EZNEmptyState(eznIcon: "bag", eznTitle: "更多商品正在上架中")
                } else {
                    LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
                        ForEach(eznProducts) { eznProduct in
                            NavigationLink(value: EZNAppRoute.eznPointsProduct(eznProduct.code)) {
                                VStack(alignment: .leading, spacing: 8) {
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .fill(LinearGradient(colors: [EZNTheme.paleBlue, Color.eznHex(0xE7F1FF)], startPoint: .top, endPoint: .bottom))
                                        .frame(height: 124)
                                        .overlay(Image(systemName: eznProduct.eznIconName).font(.system(size: 38)).foregroundStyle(EZNTheme.primary))
                                    Text(eznProduct.title).font(.system(size: 12, weight: .medium)).lineLimit(1)
                                    HStack(alignment: .firstTextBaseline, spacing: 3) {
                                        Text("\(Int(eznProduct.number))").font(.system(size: 15, weight: .bold)).foregroundStyle(EZNTheme.danger)
                                        Text("积分").font(.system(size: 9)).foregroundStyle(EZNTheme.danger)
                                        if eznProduct.secondaryNumber > 0 {
                                            Text("或 \((eznProduct.secondaryNumber).eznYuan())").font(.system(size: 9)).foregroundStyle(EZNTheme.textSecondary)
                                        }
                                    }
                                }
                                .padding(10)
                                .background(.white)
                                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .padding(16)
        }
        .background(EZNTheme.pageBackground.ignoresSafeArea())
        .navigationTitle("积分商城")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct EZNPointsProductScreen: View {
    let eznProductCode: String
    @EnvironmentObject private var eznStore: EZNWorkspaceStore
    @State private var eznShowRedeem = false
    @State private var eznNotice: String?
    @State private var eznShowSuccess = false

    private var eznProduct: EZNRecord? { eznStore.eznRecord(.pointProduct, eznProductCode) }
    private var eznAffordable: Bool { (eznProduct?.number ?? 0) <= Double(eznStore.eznPointBalance) }

    var body: some View {
        ScrollView {
            if let eznProduct {
                VStack(spacing: 14) {
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(LinearGradient(colors: [EZNTheme.paleBlue, Color.eznHex(0xD9ECFF)], startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(height: 270)
                        .overlay(
                            VStack(spacing: 10) {
                                Image(systemName: eznProduct.eznIconName)
                                    .font(.system(size: 70))
                                    .foregroundStyle(EZNTheme.primary.opacity(0.8))
                                Text(eznProduct.subtitle).font(.system(size: 12)).foregroundStyle(EZNTheme.textSecondary)
                            }
                        )
                    VStack(alignment: .leading, spacing: 10) {
                        Text(eznProduct.title).font(.system(size: 21, weight: .bold))
                        HStack(alignment: .firstTextBaseline, spacing: 6) {
                            Text("\(Int(eznProduct.number))").font(.system(size: 25, weight: .bold)).foregroundStyle(EZNTheme.danger)
                            Text("积分").font(.system(size: 11)).foregroundStyle(EZNTheme.danger)
                            if eznProduct.secondaryNumber > 0 {
                                Text("或 \(eznProduct.secondaryNumber.eznYuan())").font(.system(size: 11)).foregroundStyle(EZNTheme.textSecondary)
                            }
                        }
                        Text(eznProduct.detail).font(.system(size: 13)).foregroundStyle(EZNTheme.textSecondary).lineSpacing(4)
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    NavigationLink(value: EZNAppRoute.eznPointsRules) {
                        Text("规则").font(.system(size: 11)).foregroundStyle(EZNTheme.textSecondary)
                    }
                    .buttonStyle(.plain)
                    Spacer(minLength: 20)
                }
                .padding(16)
                .padding(.bottom, 80)
            } else {
                EZNEmptyState(eznIcon: "gift", eznTitle: "商品不存在")
            }
        }
        .background(EZNTheme.pageBackground.ignoresSafeArea())
        .navigationTitle("商品详情")
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom) {
            if let eznProduct {
                Button {
                    if eznAffordable {
                        eznShowRedeem = true
                    } else {
                        eznNotice = "剩余积分不足，去赚积分"
                    }
                } label: {
                    Text(eznAffordable ? "立即兑换" : "剩余积分不足，去赚积分")
                }
                .buttonStyle(EZNPrimaryButtonStyle())
                .disabled(!eznAffordable)
                .padding(16)
                .background(.white)
            }
        }
        .sheet(isPresented: $eznShowRedeem) {
            if let eznProduct {
                EZNRedeemSheet(eznProduct: eznProduct) {
                    eznShowRedeem = false
                    eznShowSuccess = true
                }
            }
        }
        .sheet(isPresented: $eznShowSuccess) {
            EZNRedeemSuccessSheet(eznProduct: eznProduct)
        }
        .eznToast($eznNotice)
    }
}

struct EZNRedeemSheet: View {
    let eznProduct: EZNRecord
    let eznOnSuccess: () -> Void
    @EnvironmentObject private var eznStore: EZNWorkspaceStore
    @Environment(\.dismiss) private var eznDismiss
    @State private var eznUseCoupon = false
    @State private var eznSelectedCoupon: EZNRecord?
    @State private var eznQuantity = 1
    @State private var eznSubmitting = false
    @State private var eznNotice: String?

    private var eznIsEntity: Bool { eznProduct.eznValue("type") == "ENTITY" }
    private var eznAddress: EZNRecord? { eznStore.eznAll(.address).first { $0.eznValue("isDefault") == "true" } ?? eznStore.eznAll(.address).first }
    private var eznAvailableCoupons: [EZNRecord] { eznStore.eznAll(.coupon).filter { $0.status == "20" } }
    private var eznMaxQuantity: Int { max(1, Int(Double(eznStore.eznPointBalance) / max(1, eznProduct.number))) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    HStack(spacing: 12) {
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(LinearGradient(colors: [EZNTheme.paleBlue, Color.eznHex(0xD9ECFF)], startPoint: .top, endPoint: .bottom))
                            .frame(width: 86, height: 72)
                            .overlay(Image(systemName: eznProduct.eznIconName).font(.system(size: 28)).foregroundStyle(EZNTheme.primary))
                        VStack(alignment: .leading, spacing: 4) {
                            Text(eznProduct.title).font(.system(size: 15, weight: .semibold))
                            Text("\(Int(eznProduct.number)) 积分 × \(eznQuantity)").font(.system(size: 12)).foregroundStyle(EZNTheme.danger)
                        }
                    }
                    if eznIsEntity {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("收货地址").font(.system(size: 13, weight: .semibold))
                            if let eznAddress {
                                Text("\(eznAddress.title)  \(eznAddress.subtitle)")
                                    .font(.system(size: 12))
                                Text(eznAddress.detail).font(.system(size: 11)).foregroundStyle(EZNTheme.textSecondary)
                            } else {
                                NavigationLink(value: EZNAppRoute.eznAddressForm("")) {
                                    Text("请先填写收货地址").font(.system(size: 12)).foregroundStyle(EZNTheme.primary)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    }
                    if eznProduct.eznValue("type") != "ENTITY" {
                        HStack {
                            Text("兑换数量").font(.system(size: 13))
                            Spacer()
                            Button { if eznQuantity > 1 { eznQuantity -= 1 } } label: { Image(systemName: "minus.circle") }
                            Text("\(eznQuantity)").font(.system(size: 15, weight: .semibold)).frame(width: 30)
                            Button { if eznQuantity < eznMaxQuantity { eznQuantity += 1 } } label: { Image(systemName: "plus.circle") }
                        }
                        .foregroundStyle(EZNTheme.primary)
                        .buttonStyle(.plain)
                        .padding(12)
                        .background(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    }
                    if !eznAvailableCoupons.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Toggle("使用优惠券兑换", isOn: $eznUseCoupon)
                                .font(.system(size: 13))
                            if eznUseCoupon {
                                ForEach(eznAvailableCoupons) { eznCoupon in
                                    Button {
                                        eznSelectedCoupon = eznCoupon
                                    } label: {
                                        HStack {
                                            Text(eznCoupon.title).font(.system(size: 12))
                                            Spacer()
                                            Text(eznCoupon.subtitle).font(.system(size: 10)).foregroundStyle(EZNTheme.textSecondary)
                                            Image(systemName: eznSelectedCoupon?.code == eznCoupon.code ? "checkmark.circle.fill" : "circle")
                                                .foregroundStyle(eznSelectedCoupon?.code == eznCoupon.code ? EZNTheme.primary : EZNTheme.divider)
                                        }
                                        .padding(10)
                                        .background(EZNTheme.pageBackground)
                                        .clipShape(RoundedRectangle(cornerRadius: 8))
                                        .contentShape(Rectangle())
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                        .padding(12)
                        .background(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    }
                    Text("商品一经兑换后无法取消兑换").font(.system(size: 10)).foregroundStyle(EZNTheme.textSecondary)
                }
                .padding(16)
            }
            .background(EZNTheme.pageBackground.ignoresSafeArea())
            .navigationTitle("确认兑换")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("关闭") { eznDismiss() } }
            }
            .safeAreaInset(edge: .bottom) {
                Button {
                    Task { await eznRedeem() }
                } label: {
                    Text(eznSubmitting ? "兑换中..." : (eznUseCoupon && eznSelectedCoupon == nil ? "请选择优惠券" : "确认兑换"))
                }
                .buttonStyle(EZNPrimaryButtonStyle())
                .disabled(eznSubmitting)
                .padding(16).background(.white)
            }
            .eznToast($eznNotice)
            .navigationDestination(for: EZNAppRoute.self) { EZNRouteView(eznRoute: $0) }
        }
    }

    private func eznRedeem() async {
        guard !eznSubmitting else { return }
        if eznUseCoupon && eznSelectedCoupon == nil {
            eznNotice = "请选择优惠券"
            return
        }
        if eznIsEntity && eznAddress == nil {
            eznNotice = "请先填写收货地址"
            return
        }
        let eznCost = eznUseCoupon ? 0 : Int(eznProduct.number) * eznQuantity
        if eznCost > eznStore.eznPointBalance {
            eznNotice = "剩余积分不足，去赚积分"
            return
        }
        eznSubmitting = true
        defer { eznSubmitting = false }
        var eznChanges: [EZNChange] = []
        if eznCost > 0 {
            let eznLedger = eznStore.eznCreateLedgerEntry(
                eznKind: .pointLedger,
                eznTitle: "积分兑换 · \(eznProduct.title)",
                eznSubtitle: "EXCHANGE",
                eznAmount: Double(-eznCost),
                eznStatus: "SUBTRACT"
            )
            eznChanges.append(.eznSave(eznLedger))
        }
        if let eznCoupon = eznSelectedCoupon, eznUseCoupon {
            var eznUpdatedCoupon = eznCoupon
            eznUpdatedCoupon.status = "30"
            eznChanges.append(.eznSave(eznUpdatedCoupon))
        }
        let eznOrder = EZNRecord(
            kind: .order,
            code: "ORD-P-\(Int(Date().timeIntervalSince1970))",
            title: eznProduct.title,
            subtitle: "积分商城 · \(eznQuantity) 件",
            status: eznIsEntity ? "shipping" : "paid",
            number: 0,
            date: Date(),
            tags: [eznProduct.subtitle],
            metadata: ["type": "mall", "channel": eznUseCoupon ? "coupon" : "points", "address": eznAddress?.code ?? ""]
        )
        eznChanges.append(.eznSave(eznOrder))
        let eznSuccess = await eznStore.eznApply(eznChanges, eznSuccessNotice: nil)
        if eznSuccess {
            eznDismiss()
            eznOnSuccess()
        }
    }
}

struct EZNRedeemSuccessSheet: View {
    let eznProduct: EZNRecord?
    @Environment(\.dismiss) private var eznDismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: 14) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 48))
                    .foregroundStyle(EZNTheme.success)
            Text("兑换成功").font(.system(size: 21, weight: .bold))
            Text(eznProduct?.title ?? "商品")
                .font(.system(size: 14, weight: .medium))
            Text(eznProduct?.eznValue("type") == "ENTITY" ? "我们会尽快为您发货，可在订单中查看物流。" : "权益已发放，可在对应功能中查看。")
                .font(.system(size: 12)).foregroundStyle(EZNTheme.textSecondary).multilineTextAlignment(.center)
            NavigationLink(value: EZNAppRoute.eznOrders("mall")) {
                Text("查看订单").font(.system(size: 14, weight: .semibold)).foregroundStyle(.white)
                    .frame(maxWidth: .infinity).frame(height: 46)
                    .background(EZNTheme.primary).clipShape(RoundedRectangle(cornerRadius: 12))
            }
                Button("完成") { eznDismiss() }.font(.system(size: 13)).foregroundStyle(EZNTheme.textSecondary)
            }
            .padding(24)
            .navigationDestination(for: EZNAppRoute.self) { EZNRouteView(eznRoute: $0) }
        }
        .presentationDetents([.height(360)])
    }
}

struct EZNPointsRulesScreen: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("积分规则").font(.system(size: 20, weight: .bold))
                ForEach([
                    "积分可用于兑换积分商城中的课程权益、实物礼品与优惠券。",
                    "积分与现金之间没有固定换算比例，具体以商品兑换页展示为准。",
                    "积分自获得之日起 360 天内有效，过期自动失效。",
                    "活动积分以官方活动的具体发放时间及发放方法为准。",
                    "商品一经兑换后无法取消，实物礼品将在 10 个工作日内发货。"
                ], id: \.self) { eznRule in
                    HStack(alignment: .top, spacing: 8) {
                        Circle().fill(EZNTheme.warning).frame(width: 5, height: 5).padding(.top, 6)
                        Text(eznRule).font(.system(size: 13)).lineSpacing(4)
                    }
                }
            }
            .padding(20)
        }
        .navigationTitle("积分规则")
        .navigationBarTitleDisplayMode(.inline)
    }
}
