// Architecture: EventDrivenState
// Layer: Presentation

import SwiftUI
import AVFoundation

struct EZNContentHomeScreen: View {
    @EnvironmentObject private var eznStore: EZNWorkspaceStore
    @EnvironmentObject private var eznMembership: EZNMembershipStore
    @EnvironmentObject private var eznPlayer: EZNContentPlayer
    @State private var eznShowFullPlayer = false
    @State private var eznPendingBook: EZNRecord?
    @State private var eznShowBook = false
    @State private var eznToast: String?

    private var eznBooks: [EZNRecord] { eznStore.eznAll(.contentBook) }
    private var eznSongs: [EZNRecord] { eznStore.eznAll(.contentSong) }

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                eznBanner
                HStack(spacing: 12) {
                    NavigationLink(value: EZNAppRoute.eznContentCategory(1)) {
                        eznDiamond(eznIcon: "book.pages.fill", eznTitle: "经典绘本", eznSubtitle: "趣味阅读，兴趣启蒙", eznColor: Color.eznHex(0x3B7DD8))
                    }
                    .buttonStyle(.plain)
                    NavigationLink(value: EZNAppRoute.eznContentCategory(2)) {
                        eznDiamond(eznIcon: "music.note.list", eznTitle: "经典儿歌", eznSubtitle: "听音乐，磨耳朵", eznColor: Color.eznHex(0xF0993B))
                    }
                    .buttonStyle(.plain)
                }
                eznBookSection
                eznSongSection
            }
            .padding(16)
            .padding(.bottom, eznPlayer.eznCurrentSong == nil ? 16 : 80)
        }
        .background(EZNTheme.pageBackground.ignoresSafeArea())
        .navigationTitle("内容专区")
        .navigationBarTitleDisplayMode(.inline)
        .overlay(alignment: .bottom) {
            if let eznSong = eznPlayer.eznCurrentSong {
                EZNMiniPlayer(eznSong: eznSong) { eznShowFullPlayer = true }
                    .padding(.horizontal, 12)
                    .padding(.bottom, 8)
            }
        }
        .sheet(isPresented: $eznShowFullPlayer) {
            EZNContentPlayerSheet()
        }
        .background(
            NavigationLink(isActive: $eznShowBook) {
                EZNContentBookScreen(eznBookCode: eznPendingBook?.code ?? "")
            } label: { EmptyView() }
            .hidden()
        )
        .eznToast($eznToast)
    }

    private var eznBanner: some View {
        ZStack(alignment: .bottomLeading) {
            LinearGradient(colors: [Color.eznHex(0x2E4F8F), Color.eznHex(0x6F9DE0)], startPoint: .topLeading, endPoint: .bottomTrailing)
            Circle().fill(.white.opacity(0.12)).frame(width: 160).offset(x: 120, y: -50)
            VStack(alignment: .leading, spacing: 6) {
                Text("每天 10 分钟").font(.system(size: 11, weight: .medium)).foregroundStyle(.white.opacity(0.8))
                Text("把英语读进生活里").font(.system(size: 23, weight: .bold)).foregroundStyle(.white)
                Text("精选分级绘本与经典儿歌，陪孩子自然习得").font(.system(size: 11)).foregroundStyle(.white.opacity(0.8))
            }
            .padding(18)
            Image(systemName: "books.vertical.fill").font(.system(size: 48)).foregroundStyle(.white.opacity(0.35)).frame(maxWidth: .infinity, alignment: .trailing).padding(.trailing, 22)
        }
        .frame(height: 135)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private func eznDiamond(eznIcon: String, eznTitle: String, eznSubtitle: String, eznColor: Color) -> some View {
        HStack(spacing: 10) {
            Image(systemName: eznIcon)
                .font(.system(size: 22))
                .foregroundStyle(.white)
                .frame(width: 44, height: 44)
                .background(eznColor)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            VStack(alignment: .leading, spacing: 3) {
                Text(eznTitle).font(.system(size: 14, weight: .semibold))
                Text(eznSubtitle).font(.system(size: 9)).foregroundStyle(EZNTheme.textSecondary)
            }
            Spacer(minLength: 0)
        }
        .padding(12)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .contentShape(Rectangle())
    }

    private var eznBookSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("经典原版绘本").font(.system(size: 15, weight: .semibold))
                Spacer()
                NavigationLink(value: EZNAppRoute.eznContentCategory(1)) {
                    HStack(spacing: 2) {
                        Text("查看全部").font(.system(size: 10))
                        Image(systemName: "chevron.right").font(.system(size: 8))
                    }
                    .foregroundStyle(EZNTheme.textSecondary)
                }
                .buttonStyle(.plain)
            }
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(eznBooks) { eznBook in
                        Button {
                            eznOpenBook(eznBook)
                        } label: {
                            VStack(alignment: .leading, spacing: 6) {
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .fill(LinearGradient(colors: eznBookColors(eznBook), startPoint: .topLeading, endPoint: .bottomTrailing))
                                    .frame(width: 112, height: 138)
                                    .overlay(
                                        VStack(spacing: 5) {
                                            Image(systemName: "book.pages.fill").font(.system(size: 27)).foregroundStyle(.white.opacity(0.9))
                                            Text(eznBook.title).font(.system(size: 10, weight: .semibold)).foregroundStyle(.white).multilineTextAlignment(.center).padding(.horizontal, 5)
                                        }
                                    )
                                    .overlay(alignment: .topTrailing) {
                                        if eznBook.eznValue("vip") == "1" && !eznMembership.eznIsEntitled {
                                            Label("会员", systemImage: "lock.fill").font(.system(size: 8)).foregroundStyle(.white)
                                                .padding(.horizontal, 6).padding(.vertical, 3).background(.black.opacity(0.35)).clipShape(Capsule()).padding(6)
                                        }
                                    }
                                Text(eznBook.subtitle).font(.system(size: 10, weight: .medium))
                                Text(eznBook.tags.first ?? "").font(.system(size: 9)).foregroundStyle(EZNTheme.textSecondary)
                            }
                            .frame(width: 112, alignment: .leading)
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

    private var eznSongSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("经典儿歌").font(.system(size: 15, weight: .semibold))
                Spacer()
                NavigationLink(value: EZNAppRoute.eznContentCategory(2)) {
                    HStack(spacing: 2) {
                        Text("查看全部").font(.system(size: 10))
                        Image(systemName: "chevron.right").font(.system(size: 8))
                    }
                    .foregroundStyle(EZNTheme.textSecondary)
                }
                .buttonStyle(.plain)
            }
            ForEach(eznSongs.prefix(3)) { eznSong in
                Button {
                    eznPlaySong(eznSong)
                } label: {
                    HStack(spacing: 10) {
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(LinearGradient(colors: [EZNTheme.lightWarning, EZNTheme.orange.opacity(0.6)], startPoint: .topLeading, endPoint: .bottomTrailing))
                            .frame(width: 50, height: 50)
                            .overlay(Image(systemName: "music.note").foregroundStyle(.white))
                        VStack(alignment: .leading, spacing: 3) {
                            Text(eznSong.title).font(.system(size: 12, weight: .medium))
                            Text("\(eznSong.subtitle) · \((eznSong.eznValue("plays") ?? "0")) 次播放")
                                .font(.system(size: 9)).foregroundStyle(EZNTheme.textSecondary)
                        }
                        Spacer()
                        if eznSong.eznValue("vip") == "1" && !eznMembership.eznIsEntitled {
                            Image(systemName: "lock.fill").font(.system(size: 11)).foregroundStyle(EZNTheme.textSecondary)
                        }
                        if eznPlayer.eznCurrentSong?.code == eznSong.code {
                            Image(systemName: eznPlayer.eznIsPlaying ? "waveform" : "pause.circle")
                                .foregroundStyle(EZNTheme.orange)
                        } else {
                            Image(systemName: "play.circle.fill").font(.system(size: 20)).foregroundStyle(EZNTheme.primary)
                        }
                    }
                    .padding(10)
                    .background(EZNTheme.pageBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(14)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private func eznBookColors(_ eznBook: EZNRecord) -> [Color] {
        switch eznBook.code {
        case "BK-01": return [Color.eznHex(0x4C9CDB), Color.eznHex(0xA8D3FF)]
        case "BK-02": return [Color.eznHex(0x63B58A), Color.eznHex(0xB6E6C9)]
        case "BK-03": return [Color.eznHex(0x3B4A8F), Color.eznHex(0x8494D6)]
        default: return [Color.eznHex(0x2E8BA7), Color.eznHex(0x93D9E8)]
        }
    }

    private func eznOpenBook(_ eznBook: EZNRecord) {
        let eznAction = {
            eznPendingBook = eznBook
            eznShowBook = true
        }
        if eznBook.eznValue("vip") == "1" {
            eznMembership.eznRequestPremium(eznAction)
        } else {
            eznAction()
        }
    }

    private func eznPlaySong(_ eznSong: EZNRecord) {
        let eznAction = {
            eznPlayer.eznPlay(eznSong, eznQueue: eznSongs.filter { $0.eznValue("vip") != "1" || eznMembership.eznIsEntitled })
            eznShowFullPlayer = true
        }
        if eznSong.eznValue("vip") == "1" {
            eznMembership.eznRequestPremium(eznAction)
        } else {
            eznAction()
        }
    }
}

struct EZNContentCategoryScreen: View {
    let eznCategory: Int
    @EnvironmentObject private var eznStore: EZNWorkspaceStore
    @EnvironmentObject private var eznMembership: EZNMembershipStore
    @EnvironmentObject private var eznPlayer: EZNContentPlayer
    @State private var eznLevel = "L1"
    @State private var eznSongCategory = "全部"
    @State private var eznShowFullPlayer = false
    @State private var eznPendingBook: EZNRecord?
    @State private var eznShowBook = false

    private var eznBooks: [EZNRecord] {
        eznStore.eznAll(.contentBook).filter { eznCategory == 1 && $0.eznValue("level") == eznLevel }
    }
    private var eznSongs: [EZNRecord] {
        let eznAll = eznStore.eznAll(.contentSong)
        return eznSongCategory == "全部" ? eznAll : eznAll.filter { $0.subtitle == eznSongCategory }
    }

    var body: some View {
        VStack(spacing: 0) {
            ZStack(alignment: .bottomLeading) {
                LinearGradient(colors: eznCategory == 1 ? [Color.eznHex(0x3B7DD8), Color.eznHex(0x9BC5FF)] : [Color.eznHex(0xF0993B), Color.eznHex(0xFFD6A0)], startPoint: .topLeading, endPoint: .bottomTrailing)
                VStack(alignment: .leading, spacing: 4) {
                    Text(eznCategory == 1 ? "经典原版绘本" : "经典儿歌").font(.system(size: 23, weight: .bold)).foregroundStyle(.white)
                    Text(eznCategory == 1 ? "趣味绘本，兴趣启蒙" : "听音乐，学英语").font(.system(size: 11)).foregroundStyle(.white.opacity(0.85))
                }
                .padding(16)
            }
            .frame(height: 110)

            if eznCategory == 1 {
                HStack(spacing: 8) {
                    ForEach(["L1", "L2"], id: \.self) { eznOption in
                        Button {
                            eznLevel = eznOption
                        } label: {
                            Text(eznOption)
                                .font(.system(size: 12, weight: eznLevel == eznOption ? .semibold : .regular))
                                .foregroundStyle(eznLevel == eznOption ? EZNTheme.primary : EZNTheme.textSecondary)
                                .padding(.horizontal, 16).padding(.vertical, 7)
                                .background(eznLevel == eznOption ? EZNTheme.paleBlue : .white)
                                .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                    Spacer()
                }
                .padding(.horizontal, 16).padding(.vertical, 10)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(["全部", "经典儿歌", "睡前儿歌"], id: \.self) { eznOption in
                            Button {
                                eznSongCategory = eznOption
                            } label: {
                                Text(eznOption)
                                    .font(.system(size: 11, weight: eznSongCategory == eznOption ? .semibold : .regular))
                                    .foregroundStyle(eznSongCategory == eznOption ? EZNTheme.primary : EZNTheme.textSecondary)
                                    .padding(.horizontal, 12).padding(.vertical, 7)
                                    .background(eznSongCategory == eznOption ? EZNTheme.paleBlue : .white)
                                    .clipShape(Capsule())
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 16).padding(.vertical, 10)
                }
            }

            ScrollView {
                if eznCategory == 1 {
                    LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                        ForEach(eznBooks) { eznBook in
                            Button {
                                eznOpenBook(eznBook)
                            } label: {
                                VStack(alignment: .leading, spacing: 6) {
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .fill(LinearGradient(colors: [Color.eznHex(0x4C9CDB), Color.eznHex(0xA8D3FF)], startPoint: .top, endPoint: .bottom))
                                        .frame(height: 150)
                                        .overlay(Image(systemName: "book.pages.fill").font(.system(size: 34)).foregroundStyle(.white.opacity(0.9)))
                                    Text(eznBook.title).font(.system(size: 12, weight: .medium)).lineLimit(1)
                                    Text(eznBook.subtitle).font(.system(size: 9)).foregroundStyle(EZNTheme.textSecondary)
                                }
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(16)
                } else {
                    VStack(spacing: 10) {
                        ForEach(eznSongs) { eznSong in
                            Button {
                                eznPlaySong(eznSong)
                            } label: {
                                HStack(spacing: 10) {
                                    RoundedRectangle(cornerRadius: 10).fill(LinearGradient(colors: [EZNTheme.lightWarning, EZNTheme.orange.opacity(0.6)], startPoint: .topLeading, endPoint: .bottomTrailing))
                                        .frame(width: 52, height: 52).overlay(Image(systemName: "music.note").foregroundStyle(.white))
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(eznSong.title).font(.system(size: 12, weight: .medium))
                                        Text("\(eznSong.subtitle) · \(eznSong.eznValue("plays") ?? "0") 次播放").font(.system(size: 9)).foregroundStyle(EZNTheme.textSecondary)
                                    }
                                    Spacer()
                                    Image(systemName: "play.circle.fill").font(.system(size: 22)).foregroundStyle(EZNTheme.primary)
                                }
                                .padding(10).background(.white).clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous)).contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(16)
                }
            }
            .padding(.bottom, eznPlayer.eznCurrentSong == nil ? 0 : 72)
        }
        .background(EZNTheme.pageBackground.ignoresSafeArea())
        .navigationTitle(eznCategory == 1 ? "绘本" : "儿歌")
        .navigationBarTitleDisplayMode(.inline)
        .overlay(alignment: .bottom) {
            if let eznSong = eznPlayer.eznCurrentSong {
                EZNMiniPlayer(eznSong: eznSong) { eznShowFullPlayer = true }
                    .padding(.horizontal, 12).padding(.bottom, 8)
            }
        }
        .sheet(isPresented: $eznShowFullPlayer) { EZNContentPlayerSheet() }
        .background(
            NavigationLink(isActive: $eznShowBook) {
                EZNContentBookScreen(eznBookCode: eznPendingBook?.code ?? "")
            } label: { EmptyView() }
            .hidden()
        )
    }

    private func eznOpenBook(_ eznBook: EZNRecord) {
        let eznAction = {
            eznPendingBook = eznBook
            eznShowBook = true
        }
        if eznBook.eznValue("vip") == "1" { eznMembership.eznRequestPremium(eznAction) }
        else { eznAction() }
    }

    private func eznPlaySong(_ eznSong: EZNRecord) {
        let eznAction = {
            eznPlayer.eznPlay(eznSong, eznQueue: eznSongs)
            eznShowFullPlayer = true
        }
        if eznSong.eznValue("vip") == "1" { eznMembership.eznRequestPremium(eznAction) }
        else { eznAction() }
    }
}

struct EZNContentBookScreen: View {
    let eznBookCode: String
    @EnvironmentObject private var eznStore: EZNWorkspaceStore
    @EnvironmentObject private var eznMembership: EZNMembershipStore
    @State private var eznPage = 0
    @State private var eznShowRecorder = false
    @State private var eznSynthesizer = AVSpeechSynthesizer()
    @State private var eznToast: String?

    private var eznBook: EZNRecord? { eznStore.eznRecord(.contentBook, eznBookCode) }

    private var eznPages: [(String, String)] {
        switch eznBookCode {
        case "BK-01":
            return [("The Little Seed", "A little seed sleeps under the soft brown soil."),
                    ("Wake up!", "Spring rain sings. The seed stretches a tiny green hand."),
                    ("Hello, sun!", "The sun smiles and gives the seed a warm hug."),
                    ("Hello, wind!", "The wind dances. Leaves wave like little flags."),
                    ("A new friend", "A ladybug comes to visit the green sprout."),
                    ("Good night", "The seed has become a small plant. It dreams of tomorrow.")]
        case "BK-02":
            return [("A Day at the Park", "Mia and Leo go to the park on a sunny day."),
                    ("Slide", "Up the stairs, down the slide. Whee!"),
                    ("Swing", "Push me higher, please! The swing flies like a bird."),
                    ("New friend", "They meet a friend and share a red ball."),
                    ("Home time", "The sun goes down. What a happy day!")]
        case "BK-03":
            return [("The Moon Boat", "A little bear finds a boat shaped like the moon."),
                    ("Set sail", "The boat sails across a river of stars."),
                    ("Goodnight, owl", "The owl waves from a tall tree."),
                    ("Goodnight, fish", "Silver fish jump and say goodnight."),
                    ("Home", "The moon boat carries the bear back to bed.")]
        default:
            return [("Ocean Friends", "Dive into the blue ocean and meet new friends."),
                    ("Dolphin", "The dolphin jumps high and clicks hello."),
                    ("Sea turtle", "The sea turtle swims slowly through the coral."),
                    ("Little clownfish", "The clownfish hides in a soft anemone."),
                    ("Goodbye", "The ocean hums a quiet song. See you next time.")]
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 14) {
                    if let eznBook {
                        ZStack {
                            LinearGradient(colors: [Color.eznHex(0x4C9CDB), Color.eznHex(0xA8D3FF)], startPoint: .topLeading, endPoint: .bottomTrailing)
                            Circle().fill(.white.opacity(0.16)).frame(width: 150).offset(x: 100, y: -50)
                            VStack(spacing: 8) {
                                Image(systemName: eznPage % 2 == 0 ? "leaf.fill" : "sparkles")
                                    .font(.system(size: 52)).foregroundStyle(.white)
                                Text(eznPages[eznPage].0).font(.system(size: 20, weight: .bold)).foregroundStyle(.white)
                                Text(eznPages[eznPage].1).font(.system(size: 13)).foregroundStyle(.white.opacity(0.9)).multilineTextAlignment(.center).padding(.horizontal, 24)
                            }
                        }
                        .frame(height: 300)
                        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))

                        HStack(spacing: 6) {
                            ForEach(0..<eznPages.count, id: \.self) { eznIndex in
                                Capsule().fill(eznIndex == eznPage ? EZNTheme.primary : EZNTheme.divider)
                                    .frame(width: eznIndex == eznPage ? 18 : 6, height: 6)
                            }
                        }
                        HStack(spacing: 10) {
                            Button("上一页") { if eznPage > 0 { eznPage -= 1 } }
                                .buttonStyle(EZNOutlineButtonStyle())
                                .disabled(eznPage == 0)
                            Button("下一页") { if eznPage < eznPages.count - 1 { eznPage += 1 } }
                                .buttonStyle(EZNPrimaryButtonStyle())
                                .disabled(eznPage == eznPages.count - 1)
                        }
                        HStack(spacing: 10) {
                            Button {
                                eznSpeak()
                            } label: {
                                Label("朗读本页", systemImage: "speaker.wave.2.fill")
                                    .font(.system(size: 13, weight: .medium))
                                    .foregroundStyle(EZNTheme.primary)
                                    .frame(maxWidth: .infinity).frame(height: 44)
                                    .background(EZNTheme.paleBlue).clipShape(RoundedRectangle(cornerRadius: 10))
                            }
                            .buttonStyle(.plain)
                            Button {
                                eznShowRecorder = true
                            } label: {
                                Label("录下朗读", systemImage: "mic.fill")
                                    .font(.system(size: 13, weight: .medium))
                                    .foregroundStyle(.white)
                                    .frame(maxWidth: .infinity).frame(height: 44)
                                    .background(EZNTheme.primary).clipShape(RoundedRectangle(cornerRadius: 10))
                            }
                            .buttonStyle(.plain)
                        }
                        Text(eznBook.detail)
                            .font(.system(size: 11)).foregroundStyle(EZNTheme.textSecondary).lineSpacing(3)
                    }
                }
                .padding(16)
            }
        }
        .background(EZNTheme.pageBackground.ignoresSafeArea())
        .navigationTitle("绘本阅读")
        .navigationBarTitleDisplayMode(.inline)
        .overlay {
            if let eznBook, eznBook.eznValue("vip") == "1" && !eznMembership.eznIsEntitled {
                ZStack {
                    Color.black.opacity(0.55).ignoresSafeArea()
                    VStack(spacing: 14) {
                        Image(systemName: "lock.fill").font(.system(size: 32)).foregroundStyle(EZNTheme.gold)
                        Text("会员专属绘本").font(.system(size: 19, weight: .semibold)).foregroundStyle(.white)
                        Text("开通会员后可阅读全部精选绘本").font(.system(size: 12)).foregroundStyle(.white.opacity(0.8))
                        Button("开通会员") {
                            eznMembership.eznRequestPremium { }
                        }
                        .buttonStyle(EZNPrimaryButtonStyle())
                        .padding(.horizontal, 40)
                    }
                }
            }
        }
        .sheet(isPresented: $eznShowRecorder) {
            EZNRecordingSheet(eznContextTitle: eznPages[eznPage].0, eznContextText: eznPages[eznPage].1)
        }
        .eznToast($eznToast)
    }

    private func eznSpeak() {
        eznSynthesizer.stopSpeaking(at: .immediate)
        let eznUtterance = AVSpeechUtterance(string: "\(eznPages[eznPage].0). \(eznPages[eznPage].1)")
        eznUtterance.voice = AVSpeechSynthesisVoice(language: "en-US")
        eznUtterance.rate = 0.43
        eznSynthesizer.speak(eznUtterance)
    }
}

struct EZNMiniPlayer: View {
    let eznSong: EZNRecord
    let eznExpand: () -> Void
    @EnvironmentObject private var eznPlayer: EZNContentPlayer

    var body: some View {
        HStack(spacing: 10) {
            Button(action: eznExpand) {
                HStack(spacing: 8) {
                    Circle().fill(LinearGradient(colors: [EZNTheme.orange, EZNTheme.warning], startPoint: .top, endPoint: .bottom))
                        .frame(width: 38, height: 38)
                        .overlay(Image(systemName: "music.note").foregroundStyle(.white))
                    VStack(alignment: .leading, spacing: 2) {
                        Text(eznSong.title).font(.system(size: 12, weight: .semibold)).lineLimit(1)
                        Text(eznSong.subtitle).font(.system(size: 9)).foregroundStyle(EZNTheme.textSecondary)
                    }
                    Spacer()
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            Button { eznPlayer.eznPrevious() } label: { Image(systemName: "backward.fill").font(.system(size: 12)) }
                .buttonStyle(.plain)
            Button { eznPlayer.eznToggle() } label: {
                Image(systemName: eznPlayer.eznIsPlaying ? "pause.circle.fill" : "play.circle.fill")
                    .font(.system(size: 28)).foregroundStyle(EZNTheme.orange)
            }
            .buttonStyle(.plain)
            Button { eznPlayer.eznNext() } label: { Image(systemName: "forward.fill").font(.system(size: 12)) }
                .buttonStyle(.plain)
        }
        .foregroundStyle(EZNTheme.textPrimary)
        .padding(10)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .shadow(color: .black.opacity(0.12), radius: 12, y: 5)
    }
}

struct EZNContentPlayerSheet: View {
    @EnvironmentObject private var eznPlayer: EZNContentPlayer
    @Environment(\.dismiss) private var eznDismiss
    @State private var eznSliderValue: Double = 0
    @State private var eznDragging = false

    var body: some View {
        VStack(spacing: 16) {
            Capsule().fill(EZNTheme.divider).frame(width: 36, height: 5).padding(.top, 8)
            HStack {
                Button { eznDismiss() } label: { Image(systemName: "chevron.down").font(.system(size: 15, weight: .semibold)) }
                    .buttonStyle(.plain)
                Spacer()
                Text("正在播放").font(.system(size: 12, weight: .medium)).foregroundStyle(EZNTheme.textSecondary)
                Spacer()
                Button { eznPlayer.eznMode = eznPlayer.eznMode == 0 ? 1 : 0 } label: {
                    Image(systemName: eznPlayer.eznMode == 0 ? "repeat" : "repeat.1").font(.system(size: 15))
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 20)

            if let eznSong = eznPlayer.eznCurrentSong {
                ZStack {
                    Circle().fill(LinearGradient(colors: [Color.eznHex(0xFFE6C7), Color.eznHex(0xF3A36D)], startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(width: 230, height: 230)
                        .overlay(Circle().stroke(.white, lineWidth: 6).padding(10))
                    Circle().fill(EZNTheme.primary.opacity(0.08)).frame(width: 60, height: 60)
                    Image(systemName: "music.note").font(.system(size: 34)).foregroundStyle(EZNTheme.primary)
                }
                Text(eznSong.title).font(.system(size: 21, weight: .bold))
                Text(eznSong.subtitle).font(.system(size: 11)).foregroundStyle(EZNTheme.textSecondary)
                ScrollView {
                    Text(eznSong.detail)
                        .font(.system(size: 13))
                        .foregroundStyle(EZNTheme.textSecondary)
                        .multilineTextAlignment(.center)
                        .lineSpacing(7)
                        .padding(.horizontal, 24)
                }
                .frame(maxHeight: 150)
                VStack(spacing: 4) {
                    Slider(value: Binding(
                        get: { eznDragging ? eznSliderValue : eznPlayer.eznProgress },
                        set: { eznSliderValue = $0 }
                    ), in: 0...1, onEditingChanged: { eznEditing in
                        eznDragging = eznEditing
                        if !eznEditing { eznPlayer.eznSeek(eznSliderValue) }
                    })
                    .tint(EZNTheme.primary)
                    HStack {
                        Text(eznPlayer.eznCurrentTimeText)
                        Spacer()
                        Text(eznPlayer.eznDurationText)
                    }
                    .font(.system(size: 10)).foregroundStyle(EZNTheme.textSecondary)
                }
                .padding(.horizontal, 24)
                HStack(spacing: 34) {
                    Button { eznPlayer.eznPrevious() } label: { Image(systemName: "backward.fill").font(.system(size: 22)) }
                    Button { eznPlayer.eznToggle() } label: {
                        Image(systemName: eznPlayer.eznIsPlaying ? "pause.circle.fill" : "play.circle.fill")
                            .font(.system(size: 58)).foregroundStyle(EZNTheme.primary)
                    }
                    Button { eznPlayer.eznNext() } label: { Image(systemName: "forward.fill").font(.system(size: 22)) }
                }
                .buttonStyle(.plain)
                .foregroundStyle(EZNTheme.textPrimary)
            }
            Spacer()
        }
        .background(LinearGradient(colors: [Color.eznHex(0xFFF8F0), .white], startPoint: .top, endPoint: .bottom).ignoresSafeArea())
        .presentationDetents([.large])
    }
}
