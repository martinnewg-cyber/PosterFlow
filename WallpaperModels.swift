import SwiftUI

struct PosterPreset: Identifiable, Hashable {
    let id = UUID()
    let title: String
    let subtitle: String
    let colors: [Color]
    let symbolName: String
}

enum PosterPresets {
    static let all: [PosterPreset] = [
        PosterPreset(
            title: "Neon Core",
            subtitle: "Deep dark + vivid accents",
            colors: [.purple, .pink, .cyan],
            symbolName: "sparkles"
        ),
        PosterPreset(
            title: "Midnight Cobalt",
            subtitle: "Clean dark + electric blue",
            colors: [.indigo, .blue, .teal],
            symbolName: "bolt.fill"
        ),
        PosterPreset(
            title: "Solar Flare",
            subtitle: "Warm glow + contrast center",
            colors: [.orange, .red, .pink],
            symbolName: "flame.fill"
        ),
        PosterPreset(
            title: "Emerald Pulse",
            subtitle: "Dark slate + mint accent",
            colors: [.teal, .green, .mint],
            symbolName: "waveform.path.ecg"
        )
    ]
}
