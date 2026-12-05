import Foundation
import SwiftUI

enum TargetPosterSlot: String, CaseIterable, Identifiable {
    case collections = "CollectionsPoster"
    case mercury = "MercuryPoster"
    case photos = "PhotosPosterProvider"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .collections: return "Collections"
        case .mercury: return "Mercury"
        case .photos: return "Photos"
        }
    }

    var accentColors: [Color] {
        switch self {
        case .collections:
            return [Color(red: 0.25, green: 0.45, blue: 0.98), Color(red: 0.55, green: 0.22, blue: 0.92)]
        case .mercury:
            return [Color(red: 0.12, green: 0.72, blue: 0.68), Color(red: 0.14, green: 0.36, blue: 0.78)]
        case .photos:
            return [Color(red: 0.95, green: 0.45, blue: 0.22), Color(red: 0.85, green: 0.18, blue: 0.48)]
        }
    }
}

struct WallpaperItem: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let sourceURL: URL
    let fileExtension: String
    let sizeBytes: Int64
    var targetSlot: TargetPosterSlot
    var isApplied: Bool = false

    var formattedSize: String {
        ByteCountFormatter.string(fromByteCount: sizeBytes, countStyle: .file)
    }
}

struct LogEntry: Identifiable {
    let id = UUID()
    let timestamp: String
    let message: String
}