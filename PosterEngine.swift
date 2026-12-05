import Foundation
import SwiftUI

@MainActor
final class PosterEngine: ObservableObject {
    @Published var items: [WallpaperItem] = []
    @Published var logs: [LogEntry] = []
    @Published var targetBasePath: String = ""
    @Published var isWritable: Bool = false
    @Published var lastBackupURL: URL?
    @Published var selectedPreviewID: UUID?

    private let fm = FileManager.default

    init() {
        let docs = fm.urls(for: .documentDirectory, in: .userDomainMask).first!
        self.targetBasePath = docs.appendingPathComponent("PosterTarget", isDirectory: true).path
        ensureDirectories()
        refreshAccessStatus()
        log("PosterFlow готов к работе (режим без App Hash)")
    }

    private func ensureDirectories() {
        let baseURL = URL(fileURLWithPath: targetBasePath, isDirectory: true)
        for url in [baseURL, stagingDirectory(), backupDirectory()] {
            if !fm.fileExists(atPath: url.path) {
                try? fm.createDirectory(at: url, withIntermediateDirectories: true)
            }
        }
    }

    private func stagingDirectory() -> URL {
        fm.urls(for: .documentDirectory, in: .userDomainMask).first!
            .appendingPathComponent("StagedPacks", isDirectory: true)
    }

    private func backupDirectory() -> URL {
        fm.urls(for: .documentDirectory, in: .userDomainMask).first!
            .appendingPathComponent("Backups", isDirectory: true)
    }

    func refreshAccessStatus() {
        ensureDirectories()
        isWritable = fm.isWritableFile(atPath: targetBasePath)
        log(isWritable ? "Контейнер доступен для записи" : "Нет прав записи по выбранному пути")
    }

    func importWallpaper(from pickedURL: URL) {
        let didAccess = pickedURL.startAccessingSecurityScopedResource()
        defer {
            if didAccess { pickedURL.stopAccessingSecurityScopedResource() }
        }

        do {
            ensureDirectories()
            let cleanName = pickedURL.deletingPathExtension().lastPathComponent
            let ext = pickedURL.pathExtension.isEmpty ? "tendies" : pickedURL.pathExtension.lowercased()
            let stagedURL = stagingDirectory().appendingPathComponent("\(UUID().uuidString)_\(pickedURL.lastPathComponent)")

            if fm.fileExists(atPath: stagedURL.path) {
                try fm.removeItem(at: stagedURL)
            }
            try fm.copyItem(at: pickedURL, to: stagedURL)

            let attrs = try fm.attributesOfItem(atPath: stagedURL.path)
            let size = (attrs[.size] as? NSNumber)?.int64Value ?? 0

            let item = WallpaperItem(
                name: cleanName,
                sourceURL: stagedURL,
                fileExtension: ext,
                sizeBytes: size,
                targetSlot: .collections
            )
            items.insert(item, at: 0)
            selectedPreviewID = item.id
            log("Добавлен пресет «\(cleanName).\(ext)» (\(item.formattedSize))")
        } catch {
            log("Ошибка импорта: \(error.localizedDescription)")
        }
    }

    func applyWallpaper(itemID: UUID) {
        guard let index = items.firstIndex(where: { $0.id == itemID }) else { return }
        refreshAccessStatus()
        guard isWritable else {
            log("Отмена: нет прав записи в целевую директорию")
            return
        }

        let item = items[index]
        let slotURL = URL(fileURLWithPath: targetBasePath, isDirectory: true)
            .appendingPathComponent(item.targetSlot.rawValue, isDirectory: true)

        do {
            try fm.createDirectory(at: slotURL, withIntermediateDirectories: true)

            let stamp = ISO8601DateFormatter().string(from: Date()).replacingOccurrences(of: ":", with: "-")
            let backupTarget = backupDirectory().appendingPathComponent("\(item.targetSlot.rawValue)_\(stamp)", isDirectory: true)
            try fm.copyItem(at: slotURL, to: backupTarget)
            lastBackupURL = backupTarget
            log("Бэкап сохранён: \(backupTarget.lastPathComponent)")

            let destinationFile = slotURL.appendingPathComponent(item.sourceURL.lastPathComponent)
            if fm.fileExists(atPath: destinationFile.path) {
                try fm.removeItem(at: destinationFile)
            }
            try fm.copyItem(at: item.sourceURL, to: destinationFile)

            for i in items.indices { items[i].isApplied = false }
            items[index].isApplied = true
            selectedPreviewID = item.id
            log("Применён «\(item.name)» в \(item.targetSlot.title)")
        } catch {
            log("Ошибка применения: \(error.localizedDescription)")
        }
    }

    func restoreLastBackup() {
        guard let backupURL = lastBackupURL, fm.fileExists(atPath: backupURL.path) else {
            log("Нет доступного бэкапа")
            return
        }

        let slotName = backupURL.lastPathComponent.components(separatedBy: "_").first ?? TargetPosterSlot.collections.rawValue
        let slotURL = URL(fileURLWithPath: targetBasePath, isDirectory: true)
            .appendingPathComponent(slotName, isDirectory: true)

        do {
            if fm.fileExists(atPath: slotURL.path) {
                try fm.removeItem(at: slotURL)
            }
            try fm.copyItem(at: backupURL, to: slotURL)
            for i in items.indices { items[i].isApplied = false }
            log("Откат выполнен из \(backupURL.lastPathComponent)")
        } catch {
            log("Ошибка отката: \(error.localizedDescription)")
        }
    }

    func deleteItem(_ item: WallpaperItem) {
        try? fm.removeItem(at: item.sourceURL)
        items.removeAll { $0.id == item.id }
        if selectedPreviewID == item.id {
            selectedPreviewID = items.first?.id
        }
        log("Удалён «\(item.name)»")
    }

    func log(_ message: String) {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm:ss"
        logs.insert(LogEntry(timestamp: formatter.string(from: Date()), message: message), at: 0)
    }
}