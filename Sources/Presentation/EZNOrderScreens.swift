// Architecture: EventDrivenState
// Layer: Presentation

import SwiftUI

struct EZNOrdersScreen: View {
    let eznInitialType: String
    @EnvironmentObject private var eznStore: EZNWorkspaceStore
    @Environment(\.dismiss) private var eznDismiss
    @State private var eznTab = "course"

    private let eznTabs: [(String, String)] = [
        ("course", "课程"), ("mall", "商城"), ("redeemed", "兑换单"), ("mail", "邮寄单")
    ]

    private var eznRows: [EZNRecord] {
        let eznAll = eznStore.eznAll(.order).sorted { ($0.date ?? .distantPast) > ($1.date ?? .distantPast) }
        switch eznTab {
        case "course": return eznAll.filter { ["course", "subscription"].contains($0.eznValue("type") ?? "course") }
        case "mall": return eznAll.filter { $0.eznValue("type") == "mall" }
        case "redeemed": return eznAll.filter { $0.eznValue("type") == "redeemed" }
        default: return eznAll.filter { $0.eznValue("type") == "mail" || $0.status == "shipping" }
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                ForEach(eznTabs, id: \.0) { eznOption in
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

            ScrollView {
                VStack(spacing: 12) {
                    if eznRows.isEmpty {
                        EZNEmptyState(eznIcon: "doc.text", eznTitle: "暂无订单", eznMessage: "课程与商城订单会显示在这里")
                    } else {
                        ForEach(eznRows) { eznOrder in
                            NavigationLink(value: EZNAppRoute.eznOrder(eznOrder.code)) {
                                eznOrderCard(eznOrder)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(16)
            }
        }
        .background(EZNTheme.pageBackground.ignoresSafeArea())
        .navigationTitle("我的订单")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            if !eznInitialType.isEmpty { eznTab = eznInitialType == "subscription" ? "course" : eznInitialType }
        }
    }

    private func eznOrderCard(_ eznOrder: EZNRecord) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(eznOrder.title).font(.system(size: 15, weight: .semibold))
                Spacer()
                Text(eznStatusText(eznOrder.status))
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(eznStatusColor(eznOrder.status))
            }
            Text(eznOrder.subtitle).font(.system(size: 11)).foregroundStyle(EZNTheme.textSecondary)
            HStack {
                Text("订单号：\(eznOrder.code)").font(.system(size: 9)).foregroundStyle(EZNTheme.textSecondary)
                Spacer()
                Text(eznOrder.number.eznYuan()).font(.system(size: 15, weight: .semibold))
            }
            HStack {
                Text((eznOrder.date ?? Date()).eznFormat("yyyy-MM-dd HH:mm")).font(.system(size: 9)).foregroundStyle(EZNTheme.textSecondary)
                Spacer()
                Text("查看详情").font(.system(size: 11)).foregroundStyle(EZNTheme.primary)
                Image(systemName: "chevron.right").font(.system(size: 9)).foregroundStyle(EZNTheme.primary)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .contentShape(Rectangle())
    }

    private func eznStatusText(_ eznStatus: String) -> String {
        switch eznStatus {
        case "paid": return "已支付"
        case "pending": return "待支付"
        case "cancelled": return "已取消"
        case "shipping": return "待发货"
        case "refunded": return "已退款"
        default: return "已完成"
        }
    }

    private func eznStatusColor(_ eznStatus: String) -> Color {
        switch eznStatus {
        case "paid": return EZNTheme.success
        case "pending": return EZNTheme.warning
        case "shipping": return EZNTheme.orange
        case "cancelled", "refunded": return EZNTheme.textSecondary
        default: return EZNTheme.primary
        }
    }
}

struct EZNOrderDetailScreen: View {
    let eznOrderCode: String
    @EnvironmentObject private var eznStore: EZNWorkspaceStore
    @State private var eznShowRefund = false

    private var eznOrder: EZNRecord? { eznStore.eznRecords.first { $0.kind == .order && $0.code == eznOrderCode } }

    var body: some View {
        ScrollView {
            if let eznOrder {
                VStack(spacing: 14) {
                    VStack(spacing: 8) {
                        Image(systemName: eznOrder.status == "paid" ? "checkmark.circle.fill" : "shippingbox.fill")
                            .font(.system(size: 38))
                            .foregroundStyle(eznOrder.status == "paid" ? EZNTheme.success : EZNTheme.orange)
                        Text(eznOrder.status == "paid" ? "订单已完成" : (eznOrder.status == "shipping" ? "等待发货" : "订单状态"))
                            .font(.system(size: 18, weight: .semibold))
                    }
                    .padding(20)
                    .frame(maxWidth: .infinity)
                    .background(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

                    VStack(spacing: 0) {
                        eznRow("订单编号", eznOrder.code)
                        Divider()
                        eznRow("支付金额", eznOrder.number.eznYuan())
                        Divider()
                        eznRow("支付时间", (eznOrder.date ?? Date()).eznFormat("yyyy-MM-dd HH:mm"))
                        Divider()
                        eznRow("商品", eznOrder.title)
                        if eznOrder.eznValue("type") == "mail" || eznOrder.status == "shipping" {
                            Divider()
                            eznRow("收货信息", eznStore.eznAll(.address).first.map { "\($0.title) \($0.detail)" } ?? "未填写")
                        }
                    }
                    .background(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

                    if eznOrder.status == "paid" && eznOrder.eznValue("type") == "course" {
                        Text("更多详情请查看《课程购买条款》")
                            .font(.system(size: 11))
                            .foregroundStyle(EZNTheme.textSecondary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                .padding(16)
            } else {
                EZNEmptyState(eznIcon: "doc.text", eznTitle: "订单不存在")
            }
        }
        .background(EZNTheme.pageBackground.ignoresSafeArea())
        .navigationTitle("订单详情")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func eznRow(_ eznTitle: String, _ eznValue: String) -> some View {
        HStack(alignment: .top) {
            Text(eznTitle).font(.system(size: 12)).foregroundStyle(EZNTheme.textSecondary)
            Spacer()
            Text(eznValue).font(.system(size: 12)).multilineTextAlignment(.trailing)
        }
        .padding(14)
    }
}

struct EZNClassPackageScreen: View {
    let eznPackageCode: String
    @EnvironmentObject private var eznStore: EZNWorkspaceStore

    private var eznPackage: EZNRecord? { eznStore.eznRecord(.classPackage, eznPackageCode) ?? eznStore.eznAll(.classPackage).first }

    var body: some View {
        ScrollView {
            if let eznPackage {
                VStack(spacing: 14) {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text(eznPackage.title).font(.system(size: 23, weight: .bold))
                            Spacer()
                            Text(eznPackage.tags.first ?? "").font(.system(size: 10, weight: .medium)).foregroundStyle(.white)
                                .padding(.horizontal, 8).padding(.vertical, 4).background(EZNTheme.orange).clipShape(Capsule())
                        }
                        Text(eznPackage.subtitle).font(.system(size: 12)).foregroundStyle(EZNTheme.textSecondary)
                        Text(eznPackage.number.eznYuan()).font(.system(size: 30, weight: .bold)).foregroundStyle(EZNTheme.danger)
                        Text(eznPackage.detail).font(.system(size: 12)).foregroundStyle(EZNTheme.textSecondary).lineSpacing(4)
                    }
                    .padding(18)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))

                    VStack(alignment: .leading, spacing: 10) {
                        Text("包含权益").font(.system(size: 15, weight: .semibold))
                        eznBullet("\(Int(eznPackage.secondaryNumber)) 节外教系统课")
                        eznBullet("赠送 \(eznPackage.eznValue("bonus") ?? "0") 课时")
                        eznBullet("有效期 \(eznPackage.eznValue("period") ?? "365") 天")
                        eznBullet("配套学习报告与课堂回放")
                        eznBullet("专属课程顾问 1 对 1 服务")
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

                    VStack(alignment: .leading, spacing: 8) {
                        Text("购买说明").font(.system(size: 14, weight: .semibold))
                        Text("课程购买与支付需由服务端创建订单并接入支付渠道。本应用当前未配置支付商户信息与订单接口，暂不提供在线购买；如需报名，请通过意见反馈联系课程顾问。")
                            .font(.system(size: 12)).foregroundStyle(EZNTheme.textSecondary).lineSpacing(4)
                        Text("已购买的历史订单可在“我的订单”中查看。")
                            .font(.system(size: 11)).foregroundStyle(EZNTheme.textSecondary)
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(EZNTheme.lightWarning)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                    NavigationLink(value: EZNAppRoute.eznFeedback) {
                        Text("咨询课程顾问")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity).frame(height: 48)
                            .background(EZNTheme.primary).clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .buttonStyle(.plain)
                }
                .padding(16)
            }
        }
        .background(EZNTheme.pageBackground.ignoresSafeArea())
        .navigationTitle("课时包")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func eznBullet(_ eznText: String) -> some View {
        HStack(spacing: 7) {
            Image(systemName: "checkmark.circle.fill").foregroundStyle(EZNTheme.success).font(.system(size: 13))
            Text(eznText).font(.system(size: 12))
        }
    }
}
