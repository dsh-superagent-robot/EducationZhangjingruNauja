// Architecture: EventDrivenState
// Layer: Presentation

import SwiftUI
import StoreKit

struct EZNProfileScreen: View {
    @EnvironmentObject private var eznStore: EZNWorkspaceStore
    @EnvironmentObject private var eznSettings: EZNAppSettings
    @EnvironmentObject private var eznMembership: EZNMembershipStore
    @Environment(\.requestReview) private var eznRequestReview
    let eznSelectTab: (Int) -> Void

    private var eznPointProducts: [EZNRecord] { Array(eznStore.eznAll(.pointProduct).prefix(4)) }

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                eznProfileHeader
                eznMembershipCard
                eznInviteCard
                eznMainGrid
                eznStudentsCard
                if !eznPointProducts.isEmpty { eznPointMallCard }
                eznSecondaryGrid
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 24)
        }
        .background(EZNTheme.pageBackground.ignoresSafeArea())
        .navigationBarHidden(true)
    }

    private var eznProfileHeader: some View {
        VStack(spacing: 10) {
            HStack {
                Image(systemName: "graduationcap.fill").foregroundStyle(EZNTheme.primary)
                Text("个人中心").font(.system(size: 17, weight: .bold))
                Spacer()
                if eznMembership.eznIsEntitled {
                    Label("会员", systemImage: "crown.fill")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(EZNTheme.warning)
                        .padding(.horizontal, 8).padding(.vertical, 4)
                        .background(EZNTheme.lightWarning)
                        .clipShape(Capsule())
                }
            }
            HStack(spacing: 14) {
                ZStack(alignment: .bottomTrailing) {
                    EZNAvatar(eznName: "家长", eznSize: 64)
                    Image(systemName: "checkmark.seal.fill")
                        .foregroundStyle(.white, EZNTheme.primary)
                        .font(.system(size: 18))
                        .background(EZNTheme.primary)
                        .clipShape(Circle())
                }
                VStack(alignment: .leading, spacing: 5) {
                    Text("家长用户").font(.system(size: 19, weight: .bold))
                    Text("陪伴 \(eznStore.eznStudents.count) 位小学员快乐成长")
                        .font(.system(size: 11)).foregroundStyle(EZNTheme.textSecondary)
                    NavigationLink(value: EZNAppRoute.eznAssetsClassHour) {
                        HStack(spacing: 4) {
                            Text("剩余课时 \(eznStore.eznLessonBalance.eznLessonText())")
                            Image(systemName: "chevron.right").font(.system(size: 8))
                        }
                        .font(.system(size: 10, weight: .medium))
                        .foregroundStyle(EZNTheme.primary)
                    }
                    .buttonStyle(.plain)
                }
                Spacer()
            }
            .padding(16)
            .background(LinearGradient(colors: [Color.white, Color.eznHex(0xEDF6FF)], startPoint: .topLeading, endPoint: .bottomTrailing))
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
        .padding(.top, 6)
    }

    private var eznMembershipCard: some View {
        Button {
            eznMembership.eznIsPaywallPresented = true
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "crown.fill")
                    .font(.system(size: 21))
                    .foregroundStyle(EZNTheme.gold)
                    .frame(width: 46, height: 46)
                    .background(LinearGradient(colors: [Color.eznHex(0x09335D), Color.eznHex(0x1B5C9B)], startPoint: .top, endPoint: .bottom))
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                VStack(alignment: .leading, spacing: 3) {
                    Text(eznMembership.eznIsEntitled ? "会员权益已生效" : "开通单词卡会员")
                        .font(.system(size: 14, weight: .semibold))
                    Text(eznMembership.eznIsEntitled ? "专属绘本、儿歌与课堂回放已解锁" : "专属绘本、儿歌与课堂回放")
                        .font(.system(size: 10)).foregroundStyle(EZNTheme.textSecondary)
                }
                Spacer()
                Text(eznMembership.eznIsEntitled ? "查看" : "立即开通")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 12).padding(.vertical, 7)
                    .background(EZNTheme.primary)
                    .clipShape(Capsule())
            }
            .padding(12)
            .background(.white)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var eznInviteCard: some View {
        NavigationLink(value: EZNAppRoute.eznReferrals) {
            HStack(spacing: 12) {
                Image(systemName: "person.2.fill")
                    .font(.system(size: 20))
                    .foregroundStyle(.white)
                    .frame(width: 44, height: 44)
                    .background(LinearGradient(colors: [EZNTheme.orange, EZNTheme.danger], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                VStack(alignment: .leading, spacing: 3) {
                    Text("邀请好友").font(.system(size: 14, weight: .semibold))
                    Text("邀请好友注册或购课，最高得 300 积分").font(.system(size: 10)).foregroundStyle(EZNTheme.textSecondary)
                }
                Spacer()
                Image(systemName: "gift.fill").foregroundStyle(EZNTheme.warning)
                Image(systemName: "chevron.right").font(.system(size: 10)).foregroundStyle(EZNTheme.textSecondary)
            }
            .padding(12)
            .background(.white)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var eznMainGrid: some View {
        let eznItems: [(String, String, EZNAppRoute?)] = [
            ("doc.text", "我的订单", .eznOrders("")),
            ("star.circle", "我的积分", .eznPoints),
            ("clock", "我的课时", .eznAssetsClassHour),
            ("calendar.badge.plus", "补课机会", .eznAssetsMakeup),
            ("checkmark.seal", "蓝思测评", .eznAssetsAssessment),
            ("mappin.and.ellipse", "收货地址", .eznAddresses),
            ("ticket", "优惠券", .eznCoupons),
            ("checklist", "任务中心", .eznTaskCenter)
        ]
        return VStack(spacing: 14) {
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 4), spacing: 16) {
                ForEach(eznItems, id: \.1) { eznItem in
                    if let eznRoute = eznItem.2 {
                        NavigationLink(value: eznRoute) {
                            eznEntryLabel(eznItem.0, eznItem.1)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .padding(14)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private func eznEntryLabel(_ eznIcon: String, _ eznTitle: String) -> some View {
        VStack(spacing: 6) {
            Image(systemName: eznIcon)
                .font(.system(size: 19))
                .foregroundStyle(EZNTheme.primary)
                .frame(width: 40, height: 40)
                .background(EZNTheme.paleBlue)
                .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
            Text(eznTitle).font(.system(size: 10)).foregroundStyle(EZNTheme.textPrimary)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity)
        .contentShape(Rectangle())
    }

    private var eznStudentsCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("我的学员").font(.system(size: 15, weight: .semibold))
                Spacer()
                NavigationLink(value: EZNAppRoute.eznStudentForm("")) {
                    Label("添加学员", systemImage: "plus.circle")
                        .font(.system(size: 11)).foregroundStyle(EZNTheme.primary)
                }
                .buttonStyle(.plain)
            }
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(eznStore.eznStudents) { eznStudent in
                        NavigationLink(value: EZNAppRoute.eznStudentForm(eznStudent.code)) {
                            VStack(spacing: 6) {
                                EZNStudentAvatar(eznStudent: eznStudent, eznSize: 52)
                                Text(eznStudent.title).font(.system(size: 12, weight: .medium))
                                Text("\(eznStudent.subtitle)").font(.system(size: 9)).foregroundStyle(EZNTheme.textSecondary)
                            }
                            .frame(width: 92)
                            .padding(.vertical, 8)
                            .background(EZNTheme.pageBackground)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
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
    }

    private var eznPointMallCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("积分好礼").font(.system(size: 15, weight: .semibold))
                Spacer()
                NavigationLink(value: EZNAppRoute.eznPointsStore) {
                    HStack(spacing: 2) {
                        Text("去兑换").font(.system(size: 11))
                        Image(systemName: "chevron.right").font(.system(size: 9))
                    }
                    .foregroundStyle(EZNTheme.textSecondary)
                }
                .buttonStyle(.plain)
            }
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(eznPointProducts) { eznProduct in
                        NavigationLink(value: EZNAppRoute.eznPointsProduct(eznProduct.code)) {
                            VStack(spacing: 5) {
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .fill(EZNTheme.paleBlue)
                                    .frame(width: 92, height: 72)
                                    .overlay(Image(systemName: eznProduct.eznIconName).font(.system(size: 26)).foregroundStyle(EZNTheme.primary))
                                Text(eznProduct.title).font(.system(size: 10)).lineLimit(1)
                                Text("\(Int(eznProduct.number)) 积分").font(.system(size: 10, weight: .semibold)).foregroundStyle(EZNTheme.danger)
                            }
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
    }

    private var eznSecondaryGrid: some View {
        let eznItems: [(String, String)] = [
            ("location.circle", "城市选择"),
            ("bubble.left.and.bubble.right", "意见反馈"),
            ("star.bubble", "APP评价"),
            ("info.circle", "关于我们")
        ]
        return VStack(alignment: .leading, spacing: 10) {
            Text("更多功能").font(.system(size: 15, weight: .semibold))
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 4), spacing: 16) {
                ForEach(eznItems, id: \.1) { eznItem in
                    if eznItem.1 == "意见反馈" {
                        NavigationLink(value: EZNAppRoute.eznFeedback) { eznEntryLabel(eznItem.0, eznItem.1) }
                            .buttonStyle(.plain)
                    } else if eznItem.1 == "APP评价" {
                        Button { eznRequestReview() } label: { eznEntryLabel(eznItem.0, eznItem.1) }
                            .buttonStyle(.plain)
                    } else if eznItem.1 == "城市选择" {
                        NavigationLink(value: EZNAppRoute.eznCityPicker) {
                            VStack(spacing: 6) {
                                Image(systemName: eznItem.0)
                                    .font(.system(size: 19)).foregroundStyle(EZNTheme.primary)
                                    .frame(width: 40, height: 40).background(EZNTheme.paleBlue)
                                    .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                                Text(eznSettings.eznSelectedCity).font(.system(size: 10)).foregroundStyle(EZNTheme.textPrimary).lineLimit(1)
                            }
                            .frame(maxWidth: .infinity).contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    } else {
                        NavigationLink(value: EZNAppRoute.eznAbout) { eznEntryLabel(eznItem.0, eznItem.1) }
                            .buttonStyle(.plain)
                    }
                }
            }
        }
        .padding(14)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}

struct EZNStudentAvatar: View {
    let eznStudent: EZNRecord
    var eznSize: CGFloat = 52

    var body: some View {
        if let eznFile = eznStudent.eznValue("avatarFile"), let eznImage = EZNAttachmentStore.eznThumbnail(eznFile) {
            Image(uiImage: eznImage)
                .resizable().scaledToFill()
                .frame(width: eznSize, height: eznSize)
                .clipShape(Circle())
        } else {
            EZNAvatar(
                eznName: eznStudent.eznValue("avatar") ?? eznStudent.title,
                eznSize: eznSize,
                eznColor: eznStudent.eznValue("color") == "orange" ? EZNTheme.orange : EZNTheme.primary
            )
        }
    }
}
