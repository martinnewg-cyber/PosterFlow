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
            title: "Pocket Dark",
            subtitle: "Clean dark + edge accents",
            colors: [.indigo, .purple, .cyan],
            symbolName: "sparkles"
        ),
        PosterPreset(
            title: "Cobalt Edge",
            subtitle: "Deep navy + electric blue",
            colors: [.blue, .cyan, .indigo],
            symbolName: "bolt.fill"
        ),
        PosterPreset(
            title: "Crimson Rim",
            subtitle: "Dark base + warm red/orange",
            colors: [.red, .orange, .pink],
            symbolName: "flame.fill"
        ),
        PosterPreset(
            title: "Mint Core",
            subtitle: "Dark slate + emerald accent",
            colors: [.teal, .mint, .green],
            symbolName: "circle.grid.cross"
        )
    ]
}
