// Architecture: EventDrivenState
// Layer: Domain

import Foundation

enum EZNAppError: Error, LocalizedError, Equatable {
    case eznEmptyTitle
    case eznDuplicateID
    case eznDuplicateCode
    case eznNotFound
    case eznConflict
    case eznCorruptData
    case eznBusy
    case eznInvalidInput(String)
    case eznEntitlementRequired
    case eznExternalUnavailable(String)

    var errorDescription: String? {
        switch self {
        case .eznEmptyTitle: return "请填写名称"
        case .eznDuplicateID: return "数据标识重复"
        case .eznDuplicateCode: return "数据编号重复"
        case .eznNotFound: return "记录已不存在"
        case .eznConflict: return "数据已更新，请刷新后重试"
        case .eznCorruptData: return "无法读取保存的数据"
        case .eznBusy: return "操作进行中，请稍后重试"
        case .eznInvalidInput(let message): return message
        case .eznEntitlementRequired: return "该内容为会员专属，请先开通会员"
        case .eznExternalUnavailable(let message): return message
        }
    }
}
