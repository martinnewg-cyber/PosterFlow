import SwiftUI

struct PosterPreset: Identifiable, Hashable {
    let id = UUID()
    let title: String
    let subtitle: String
    let edgeColors: [Color]
    let centerSymbol: String
    let badgeText: String
}

struct VideoStudyItem: Identifiable, Hashable {
    let id = UUID()
    let title: String
    let tag: String
    let durationLabel: String
    let notes: String
    let accentColor: Color
}

enum PosterCatalog {
    static let presets: [PosterPreset] = [
        PosterPreset(
            title: "Pocket Core",
            subtitle: "Deep black + clean edge hues",
            edgeColors: [.indigo, .purple, .cyan],
            centerSymbol: "sparkles",
            badgeText: "iOS 27 • NO HASH"
        ),
        PosterPreset(
            title: "Cobalt Frame",
            subtitle: "Dark base + electric blue rim",
            edgeColors: [.blue, .cyan, .teal],
            centerSymbol: "bolt.fill",
            badgeText: "LOCK READY"
        ),
        PosterPreset(
            title: "Solar Edge",
            subtitle: "Warm rim lights + crisp center",
            edgeColors: [.orange, .red, .pink],
            centerSymbol: "flame.fill",
            badgeText: "HIGH CONTRAST"
        ),
        PosterPreset(
            title: "Mint Lab",
            subtitle: "Dark slate + mint & green accents",
            edgeColors: [.mint, .teal, .green],
            centerSymbol: "waveform.path.ecg",
            badgeText: "STUDY MODE"
        )
    ]

    static let videoStudies: [VideoStudyItem] = [
        VideoStudyItem(
            title: "Разбор таймингов экрана блокировки",
            tag: "LOCKSCREEN",
            durationLabel: "00:18",
            notes: "Проверка читаемости часов и виджетов поверх тёмного центра без лишнего свечения.",
            accentColor: .cyan
        ),
        VideoStudyItem(
            title: "Поведение краёв при смене обоев",
            tag: "EDGE GLOW",
            durationLabel: "00:24",
            notes: "Сравнение плавности перехода градиентов по краям экрана при переключении пресетов.",
            accentColor: .purple
        ),
        VideoStudyItem(
            title: "Скролл и свёрнутый режим",
            tag: "MINI BAR",
            durationLabel: "00:15",
            notes: "Проверка плавности свёрнутой панели и быстрого возврата в студию.",
            accentColor: .mint
        )
    ]
}
