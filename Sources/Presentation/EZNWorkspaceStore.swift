// Architecture: EventDrivenState
// Layer: Presentation

import Foundation
import SwiftUI

@MainActor
final class EZNWorkspaceStore: ObservableObject {
    @Published private(set) var eznSnapshot: EZNSnapshot?
    @Published private(set) var eznBusy = false
    @Published var eznNotice: String?
    @Published private(set) var eznReady = false
    @Published private(set) var eznLoadError: String?

    private var eznFeature: (any EZNFeatureAPI)?
    private let eznSettings: EZNAppSettings

    init(eznSettings: EZNAppSettings) {
        self.eznSettings = eznSettings
    }

    // MARK: - 生命周期

    func eznBootstrap() async {
        guard !eznReady else { return }
        do {
            let eznUrl = try EZNAssembly.eznRecordsUrl()
            let eznFeature = try EZNAssembly.eznMake(eznUrl: eznUrl)
            self.eznFeature = eznFeature
            _ = try await eznFeature.eznSeedIfNeeded(EZNSeedData.eznDefaultRecords())
            eznSnapshot = try await eznFeature.eznLoad()
            eznReady = true
            eznLoadError = nil
            eznEnsureStudentSelection()
        } catch {
            eznLoadError = error.localizedDescription
        }
    }

    func eznReload() async {
        guard let eznFeature else { return }
        do {
            eznSnapshot = try await eznFeature.eznLoad()
            eznLoadError = nil
            eznEnsureStudentSelection()
        } catch {
            eznLoadError = error.localizedDescription
        }
    }

    // MARK: - 查询

    var eznRecords: [EZNRecord] { eznSnapshot?.eznRecords ?? [] }

    func eznAll(_ eznKind: EZNRecordKind) -> [EZNRecord] {
        eznRecords.filter { $0.kind == eznKind }
    }

    func eznRecord(_ eznKind: EZNRecordKind, _ eznCode: String) -> EZNRecord? {
        eznSnapshot?.eznRecord(eznCode, eznKind)
    }

    var eznStudents: [EZNRecord] { eznAll(.student) }

    var eznSelectedStudent: EZNRecord? {
        eznRecord(.student, eznSettings.eznSelectedStudentCode) ?? eznStudents.first
    }

    var eznSelectedStudentName: String { eznSelectedStudent?.title ?? "学员" }

    var eznPointBalance: Int {
        eznAll(.pointLedger).reduce(0) { $0 + Int($1.number) }
    }

    var eznLessonAccount: EZNRecord? {
        eznAll(.lessonAccount).first
    }

    var eznLessonBalance: Double {
        eznLessonAccount?.number ?? 0
    }

    var eznMakeupBalance: Double {
        eznAll(.makeupLedger).reduce(0) { $0 + $1.number }
    }

    var eznAssessmentBalance: Double {
        eznAll(.assessmentInfo).filter { ["1", "2"].contains($0.status) }.count > 0
            ? Double(eznAll(.assessmentLedger).reduce(0) { $0 + $1.number })
            : 0
    }

    var eznCouponCounts: [String: Int] {
        Dictionary(grouping: eznAll(.coupon), by: \.status).mapValues(\.count)
    }

    var eznMembershipActive: Bool { false }

    // MARK: - 修改

    /// 串行业务提交，防止并发提交冲突。返回是否成功。
    @discardableResult
    func eznApply(_ eznChanges: [EZNChange], eznSuccessNotice: String? = nil) async -> Bool {
        guard let eznFeature else {
            eznNotice = "数据尚未准备好，请稍后重试"
            return false
        }
        guard !eznBusy else {
            eznNotice = "操作进行中，请稍后重试"
            return false
        }
        eznBusy = true
        defer { eznBusy = false }
        do {
            var eznLatest = eznSnapshot
            for eznChange in eznChanges {
                eznLatest = try await eznFeature.eznChange(eznChange)
            }
            eznSnapshot = eznLatest
            eznEnsureStudentSelection()
            if let eznSuccessNotice { eznNotice = eznSuccessNotice }
            return true
        } catch {
            eznNotice = error.localizedDescription
            return false
        }
    }

    @discardableResult
    func eznSave(_ eznRecord: EZNRecord, eznSuccessNotice: String? = nil) async -> Bool {
        await eznApply([.eznSave(eznRecord)], eznSuccessNotice: eznSuccessNotice)
    }

    @discardableResult
    func eznDelete(_ eznRecord: EZNRecord, eznSuccessNotice: String? = nil) async -> Bool {
        await eznApply([.eznDelete(eznRecord.id)], eznSuccessNotice: eznSuccessNotice)
    }

    /// 按种类 + 编号更新，保留记录标识。
    @discardableResult
    func eznUpdate(
        _ eznKind: EZNRecordKind,
        _ eznCode: String,
        eznSuccessNotice: String? = nil,
        _ eznMutation: (inout EZNRecord) -> Void
    ) async -> Bool {
        guard var eznFound = eznRecord(eznKind, eznCode) else {
            eznNotice = "记录已不存在"
            return false
        }
        eznMutation(&eznFound)
        return await eznSave(eznFound, eznSuccessNotice: eznSuccessNotice)
    }

    func eznSelectStudent(_ eznCode: String) {
        eznSettings.eznSelectedStudentCode = eznCode
        objectWillChange.send()
    }

    private func eznEnsureStudentSelection() {
        guard !eznStudents.isEmpty else { return }
        if eznRecord(.student, eznSettings.eznSelectedStudentCode) == nil,
           let eznFirst = eznStudents.first {
            eznSettings.eznSelectedStudentCode = eznFirst.code
        }
    }

    // MARK: - 派生业务

    var eznUpcomingClassrooms: [EZNRecord] {
        eznAll(.classroom)
            .filter { $0.status == "upcoming" }
            .sorted { ($0.date ?? .distantFuture) < ($1.date ?? .distantFuture) }
    }

    var eznFinishedClassrooms: [EZNRecord] {
        eznAll(.classroom)
            .filter { $0.status == "finished" }
            .sorted { ($0.date ?? .distantPast) > ($1.date ?? .distantPast) }
    }

    func eznHomeworks(eznClassroomCode: String) -> [EZNRecord] {
        eznAll(.homeworkItem)
            .filter { $0.eznValue("classroomCode") == eznClassroomCode }
            .sorted { $0.code < $1.code }
    }

    func eznTaskShareStatus(_ eznTask: EZNRecord) -> String {
        eznTask.eznValue("shareStatus") ?? "unshared"
    }

    func eznCreateLedgerEntry(
        eznKind: EZNRecordKind,
        eznTitle: String,
        eznSubtitle: String,
        eznAmount: Double,
        eznStatus: String
    ) -> EZNRecord {
        .init(
            kind: eznKind,
            code: "\(eznKind.rawValue.uppercased())-\(Int(Date().timeIntervalSince1970))-\(Int.random(in: 100...999))",
            title: eznTitle,
            subtitle: eznSubtitle,
            status: eznStatus,
            number: eznAmount,
            date: Date(),
            tags: [eznSubtitle]
        )
    }
}
