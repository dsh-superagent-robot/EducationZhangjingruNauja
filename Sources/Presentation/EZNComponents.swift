// Architecture: EventDrivenState
// Layer: Presentation

import SwiftUI

struct EZNSectionHeader: View {
    let eznTitle: String
    var eznTrailing: String?
    var eznAction: (() -> Void)?

    var body: some View {
        HStack(alignment: .center) {
            Circle()
                .fill(EZNTheme.primary)
                .frame(width: 7, height: 7)
            Text(eznTitle)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(EZNTheme.textPrimary)
            Spacer()
            if let eznTrailing {
                Button {
                    eznAction?()
                } label: {
                    HStack(spacing: 2) {
                        Text(eznTrailing).font(.system(size: 12))
                        Image(systemName: "chevron.right").font(.system(size: 10, weight: .semibold))
                    }
                    .foregroundStyle(EZNTheme.textSecondary)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
    }
}

struct EZNCard<Content: View>: View {
    var eznPadding: CGFloat = 16
    @ViewBuilder let eznContent: () -> Content

    var body: some View {
        eznContent()
            .padding(eznPadding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(EZNTheme.card)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}

struct EZNTag: View {
    let eznText: String
    var eznForeground: Color = EZNTheme.primary
    var eznBackground: Color = EZNTheme.paleBlue

    var body: some View {
        Text(eznText)
            .font(.system(size: 11, weight: .medium))
            .foregroundStyle(eznForeground)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(eznBackground)
            .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
    }
}

struct EZNPrimaryButtonStyle: ButtonStyle {
    var eznColor: Color = EZNTheme.primary
    var eznHeight: CGFloat = 48

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 16, weight: .semibold))
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .frame(height: eznHeight)
            .background(eznColor.opacity(configuration.isPressed ? 0.82 : 1))
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .contentShape(Rectangle())
            .opacity(configuration.isPressed ? 0.95 : 1)
    }
}

struct EZNOutlineButtonStyle: ButtonStyle {
    var eznColor: Color = EZNTheme.primary
    var eznHeight: CGFloat = 44

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 14, weight: .medium))
            .foregroundStyle(eznColor)
            .frame(maxWidth: .infinity)
            .frame(height: eznHeight)
            .background(EZNTheme.card.opacity(configuration.isPressed ? 0.6 : 1))
            .overlay(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .stroke(eznColor.opacity(0.7), lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            .contentShape(Rectangle())
    }
}

struct EZNEmptyState: View {
    let eznIcon: String
    let eznTitle: String
    var eznMessage: String = ""

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: eznIcon)
                .font(.system(size: 44, weight: .light))
                .foregroundStyle(EZNTheme.textSecondary.opacity(0.5))
            Text(eznTitle)
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(EZNTheme.textSecondary)
            if !eznMessage.isEmpty {
                Text(eznMessage)
                    .font(.system(size: 12))
                    .foregroundStyle(EZNTheme.textSecondary.opacity(0.8))
                    .multilineTextAlignment(.center)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 36)
    }
}

struct EZNNoticeBanner: View {
    let eznText: String
    var eznColor: Color = EZNTheme.danger

    var body: some View {
        Text(eznText)
            .font(.system(size: 13))
            .foregroundStyle(eznColor)
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(eznColor.opacity(0.1))
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }
}

struct EZNSettingsRow: View {
    let eznIcon: String
    let eznTitle: String
    var eznValue: String = ""
    var eznShowsArrow: Bool = true
    var eznAction: (() -> Void)?

    var body: some View {
        Button {
            eznAction?()
        } label: {
            HStack(spacing: 12) {
                Image(systemName: eznIcon)
                    .frame(width: 24)
                    .foregroundStyle(EZNTheme.primary)
                Text(eznTitle)
                    .font(.system(size: 15))
                    .foregroundStyle(EZNTheme.textPrimary)
                Spacer()
                if !eznValue.isEmpty {
                    Text(eznValue)
                        .font(.system(size: 13))
                        .foregroundStyle(EZNTheme.textSecondary)
                        .lineLimit(1)
                }
                if eznShowsArrow {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(EZNTheme.textSecondary.opacity(0.6))
                }
            }
            .padding(.horizontal, 16)
            .frame(minHeight: 52)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// 仅用于提示信息，不会阻塞当前页面。
struct EZNToastModifier: ViewModifier {
    @Binding var eznMessage: String?

    func body(content: Content) -> some View {
        content.overlay(alignment: .bottom) {
            if let eznMessage {
                Text(eznMessage)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(Color.black.opacity(0.82))
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .padding(.horizontal, 24)
                    .padding(.bottom, 70)
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2.2) {
                            if self.eznMessage == eznMessage {
                                self.eznMessage = nil
                            }
                        }
                    }
            }
        }
        .animation(.easeInOut(duration: 0.2), value: eznMessage)
    }
}

extension View {
    func eznToast(_ eznMessage: Binding<String?>) -> some View {
        modifier(EZNToastModifier(eznMessage: eznMessage))
    }

    func eznPageBackground() -> some View {
        background(EZNTheme.pageBackground.ignoresSafeArea())
    }
}

struct EZNAvatar: View {
    let eznName: String
    var eznSize: CGFloat = 44
    var eznColor: Color = EZNTheme.primary

    var body: some View {
        Text(String(eznName.prefix(1)).uppercased())
            .font(.system(size: eznSize * 0.42, weight: .semibold))
            .foregroundStyle(.white)
            .frame(width: eznSize, height: eznSize)
            .background(
                LinearGradient(
                    colors: [eznColor.opacity(0.85), EZNTheme.secondaryBlue],
                    startPoint: .topLeading, endPoint: .bottomTrailing
                )
            )
            .clipShape(Circle())
    }
}

struct EZNAvatarChoice: View {
    let eznLetter: String
    var eznSize: CGFloat = 56
    var eznSelected: Bool = false

    var body: some View {
        ZStack {
            Circle()
                .fill(LinearGradient(
                    colors: [EZNTheme.primary.opacity(0.8), EZNTheme.secondaryBlue],
                    startPoint: .topLeading, endPoint: .bottomTrailing
                ))
            Text(eznLetter)
                .font(.system(size: eznSize * 0.4, weight: .semibold))
                .foregroundStyle(.white)
            if eznSelected {
                Circle().stroke(EZNTheme.primary, lineWidth: 3)
                Circle()
                    .fill(EZNTheme.primary)
                    .frame(width: 20, height: 20)
                    .overlay(Image(systemName: "checkmark").font(.system(size: 11, weight: .bold)).foregroundStyle(.white))
                    .offset(x: eznSize * 0.32, y: eznSize * 0.32)
            }
        }
        .frame(width: eznSize, height: eznSize)
    }
}
