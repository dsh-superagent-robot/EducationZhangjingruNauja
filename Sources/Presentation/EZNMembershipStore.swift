// Architecture: EventDrivenState
// Layer: Presentation

import Foundation
import StoreKit

struct EZNMembershipPlan: Identifiable, Sendable {
    let id: String
    let eznName: String
    let eznDescription: String
    let eznPrice: String
    let eznPeriod: String
    let eznBadge: String
}

@MainActor
final class EZNMembershipStore: ObservableObject {
    static let eznWeeklyID = "com.speaking.quiz.comet.week.jr"
    static let eznYearlyID = "com.speaking.quiz.comet.year.jr"

    @Published private(set) var eznProducts: [Product] = []
    @Published private(set) var eznIsEntitled = false
    @Published private(set) var eznIsPurchasing = false
    @Published var eznMessage: String?
    @Published var eznIsPaywallPresented = false
    @Published var eznSelectedPlanID = EZNMembershipStore.eznYearlyID

    private var eznUpdatesTask: Task<Void, Never>?
    private var eznPendingAction: (() -> Void)?
    private var eznReady = false

    init() {
        eznUpdatesTask = Task { [weak self] in
            for await eznUpdate in Transaction.updates {
                guard let self else { return }
                if case .verified(let eznTransaction) = eznUpdate {
                    if eznTransaction.revocationDate == nil {
                        self.eznIsEntitled = true
                    }
                    await eznTransaction.finish()
                }
            }
        }
    }

    var eznPlans: [EZNMembershipPlan] {
        [Self.eznWeeklyID, Self.eznYearlyID].map { eznID in
            let eznProduct = eznProducts.first { $0.id == eznID }
            let eznFallback = eznID == Self.eznWeeklyID
                ? ("周会员", "每周自动续订，随时取消", "US$7.99", "每周", "")
                : ("年会员", "全年畅学，相当于每周不到 ¥6", "US$39.99", "每年", "推荐")
            return EZNMembershipPlan(
                id: eznID,
                eznName: eznFallback.0,
                eznDescription: eznFallback.1,
                eznPrice: eznProduct?.displayPrice ?? eznFallback.2,
                eznPeriod: eznID == Self.eznWeeklyID ? "每周" : "每年",
                eznBadge: eznFallback.4
            )
        }
    }

    func eznStart() async {
        guard !eznReady else { return }
        eznReady = true
        await eznRefreshEntitlement()
        await eznLoadProducts()
    }

    func eznLoadProducts() async {
        do {
            let eznIDs = [Self.eznWeeklyID, Self.eznYearlyID]
            eznProducts = try await Product.products(for: eznIDs)
                .sorted { $0.id == Self.eznWeeklyID && $1.id == Self.eznYearlyID }
        } catch {
            eznProducts = []
            eznMessage = "暂时无法从 App Store 获取会员方案，请稍后重试"
        }
    }

    func eznRefreshEntitlement() async {
        var eznHasEntitlement = false
        for await eznResult in Transaction.currentEntitlements {
            guard case .verified(let eznTransaction) = eznResult else { continue }
            guard eznTransaction.revocationDate == nil else { continue }
            if let eznExpiration = eznTransaction.expirationDate, eznExpiration < Date() { continue }
            eznHasEntitlement = true
        }
        eznIsEntitled = eznHasEntitlement
    }

    func eznPurchaseSelected() async {
        guard let eznProduct = eznProducts.first(where: { $0.id == eznSelectedPlanID }) else {
            eznMessage = "会员方案尚未加载完成，请检查网络后重试"
            return
        }
        guard !eznIsPurchasing else { return }
        eznIsPurchasing = true
        eznMessage = nil
        defer { eznIsPurchasing = false }
        do {
            let eznResult = try await eznProduct.purchase()
            switch eznResult {
            case .success(let eznVerification):
                guard case .verified(let eznTransaction) = eznVerification else {
                    eznMessage = "购买验证失败，请稍后重试"
                    return
                }
                await eznTransaction.finish()
                eznIsEntitled = true
                eznIsPaywallPresented = false
                eznResumePendingActionAfterDismiss()
            case .userCancelled:
                eznMessage = "已取消购买"
            case .pending:
                eznMessage = "购买正在等待确认，请稍后查看"
            @unknown default:
                eznMessage = "购买未完成，请稍后重试"
            }
        } catch {
            eznMessage = "购买失败：\(error.localizedDescription)"
        }
    }

    func eznRestore() async {
        guard !eznIsPurchasing else { return }
        eznIsPurchasing = true
        eznMessage = nil
        defer { eznIsPurchasing = false }
        do {
            try await AppStore.sync()
            await eznRefreshEntitlement()
            if eznIsEntitled {
                eznIsPaywallPresented = false
                eznResumePendingActionAfterDismiss()
                eznMessage = "已恢复会员权益"
            } else {
                eznMessage = "未找到可恢复的会员权益"
            }
        } catch {
            eznMessage = "恢复购买失败：\(error.localizedDescription)"
        }
    }

    // MARK: - 订阅拦截与一次性续接

    /// 所有需要会员权益的入口都经过这一个判定与续接点。
    func eznRequestPremium(_ eznAction: @escaping () -> Void) {
        if eznIsEntitled {
            eznAction()
            return
        }
        eznPendingAction = eznAction
        eznIsPaywallPresented = true
    }

    func eznCancelPaywall() {
        eznPendingAction = nil
        eznIsPaywallPresented = false
    }

    private func eznResumePendingActionAfterDismiss() {
        guard let eznAction = eznPendingAction else { return }
        eznPendingAction = nil
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 350_000_000)
            eznAction()
        }
    }

    func eznClearMessage() {
        eznMessage = nil
    }
}
