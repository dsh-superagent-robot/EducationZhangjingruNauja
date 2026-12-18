// Architecture: EventDrivenState
// Layer: Presentation

import Foundation

enum EZNAppRoute: Hashable {
    case eznPolicy(EZNPolicyKind)
    case eznAbout
    case eznClassSelection(String)
    case eznWishClass(String)
    case eznCourses
    case eznCourse(String)
    case eznUnit(String)
    case eznLesson(String)
    case eznHomework(String)
    case eznHomeworkDetail(String)
    case eznLearningReport(String)
    case eznTeachers
    case eznFollows
    case eznOrders(String)
    case eznOrder(String)
    case eznClassPackage(String)
    case eznAssetsClassHour
    case eznAssetsMakeup
    case eznMakeupRules
    case eznAssetsAssessment
    case eznAssessmentRules
    case eznPoints
    case eznPointsLedger
    case eznPointsStore
    case eznPointsProduct(String)
    case eznPointsRules
    case eznCoupons
    case eznRedemption
    case eznTaskCenter
    case eznTaskHistory
    case eznTaskRules
    case eznTaskUpload(String)
    case eznReferrals
    case eznPoster(String)
    case eznAddresses
    case eznAddressForm(String)
    case eznFeedback
    case eznFeedbackForm(String)
    case eznContent
    case eznContentCategory(Int)
    case eznContentBook(String)
    case eznLottery
    case eznLotteryRecords
    case eznTrial
    case eznCityPicker
    case eznReplay(String)
    case eznStudentForm(String)
}
