// Architecture: EventDrivenState
// Layer: Presentation

import SwiftUI

struct EZNClusterCityScreen: View {
    @EnvironmentObject private var eznSettings: EZNAppSettings
    @Environment(\.dismiss) private var eznDismiss
    @State private var eznSearch = ""

    private let eznCities: [(String, String)] = [
        ("A", "阿克苏"), ("A", "鞍山"), ("B", "北京"), ("B", "包头"), ("C", "成都"), ("C", "长沙"),
        ("C", "重庆"), ("D", "大连"), ("D", "东莞"), ("F", "福州"), ("G", "广州"), ("G", "贵阳"),
        ("H", "杭州"), ("H", "合肥"), ("J", "济南"), ("J", "嘉兴"), ("K", "昆明"), ("L", "兰州"),
        ("N", "南京"), ("N", "宁波"), ("Q", "青岛"), ("S", "上海"), ("S", "深圳"), ("S", "苏州"),
        ("T", "天津"), ("T", "太原"), ("W", "武汉"), ("W", "无锡"), ("X", "西安"), ("X", "厦门"),
        ("Y", "烟台"), ("Z", "郑州"), ("Z", "珠海")
    ]

    private var eznFiltered: [(String, String)] {
        if eznSearch.eznTrimmed.isEmpty { return eznCities }
        return eznCities.filter { $0.1.contains(eznSearch.eznTrimmed) }
    }

    private var eznGroups: [(String, [(String, String)])] {
        let eznMap = Dictionary(grouping: eznFiltered, by: \.0)
        return eznMap.keys.sorted().map { ($0, eznMap[$0] ?? []) }
    }

    var body: some View {
        ScrollViewReader { eznProxy in
            ZStack(alignment: .trailing) {
                ScrollView {
                    VStack(spacing: 10) {
                        HStack(spacing: 8) {
                            Image(systemName: "magnifyingglass").foregroundStyle(EZNTheme.textSecondary)
                            TextField("搜索城市", text: $eznSearch)
                                .textInputAutocapitalization(.never)
                            if !eznSearch.isEmpty {
                                Button { eznSearch = "" } label: { Image(systemName: "xmark.circle.fill").foregroundStyle(EZNTheme.textSecondary) }
                                    .buttonStyle(.plain)
                            }
                        }
                        .padding(12)
                        .background(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                        ForEach(eznGroups, id: \.0) { eznGroup in
                            VStack(alignment: .leading, spacing: 0) {
                                Text(eznGroup.0)
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundStyle(EZNTheme.primary)
                                    .padding(.horizontal, 12).padding(.vertical, 6)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .background(EZNTheme.paleBlue)
                                ForEach(eznGroup.1, id: \.1) { eznCity in
                                    Button {
                                        eznSettings.eznSelectedCity = eznCity.1
                                        eznDismiss()
                                    } label: {
                                        HStack {
                                            Text(eznCity.1).font(.system(size: 14))
                                            Spacer()
                                            if eznSettings.eznSelectedCity == eznCity.1 {
                                                Image(systemName: "checkmark").foregroundStyle(EZNTheme.primary)
                                            }
                                        }
                                        .padding(.horizontal, 14).frame(height: 46)
                                        .contentShape(Rectangle())
                                    }
                                    .buttonStyle(.plain)
                                    Divider().padding(.leading, 14)
                                }
                            }
                            .background(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                            .id(eznGroup.0)
                        }
                    }
                    .padding(16)
                    .padding(.trailing, 26)
                }
                VStack(spacing: 2) {
                    ForEach(eznGroups.map(\.0), id: \.self) { eznLetter in
                        Button {
                            withAnimation { eznProxy.scrollTo(eznLetter, anchor: .top) }
                        } label: {
                            Text(eznLetter).font(.system(size: 9, weight: .semibold)).foregroundStyle(EZNTheme.primary)
                                .frame(width: 20, height: 18)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.vertical, 6)
                .padding(.trailing, 4)
                .background(.white.opacity(0.8))
                .clipShape(Capsule())
            }
        }
        .background(EZNTheme.pageBackground.ignoresSafeArea())
        .navigationTitle("城市选择")
        .navigationBarTitleDisplayMode(.inline)
    }
}
