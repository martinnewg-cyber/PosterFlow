import SwiftUI
import UIKit

@MainActor
final class PosterEngine: ObservableObject {
    @Published var selectedPreset: PosterPreset = PosterPresets.all[0]
    @Published var customSymbol: String = "sparkles"
    @Published var colorIntensity: Double = 0.85
    @Published var symbolScale: Double = 1.0
    @Published var renderedImage: UIImage?
    @Published var lastSavedPath: String = ""
    @Published var statusMessage: String = "Готово (без App Hash)"
    @Published var isMinimized: Bool = false
    @Published var showShareSheet: Bool = false

    // Разрешение под экран iPhone (14/15/16/17/27)
    private let targetSize = CGSize(width: 1179, height: 2556)

    init() {
        rebuildPoster()
    }

    // Локальная папка контейнера приложения — App Hash не требуется
    private func localContainerURL() -> URL {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        let folder = docs.appendingPathComponent("PosterFlowCache", isDirectory: true)
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        return folder
    }

    func selectPreset(_ preset: PosterPreset) {
        selectedPreset = preset
        customSymbol = preset.symbolName
        rebuildPoster()
        statusMessage = "Пресет: \(preset.title)"
    }

    func rebuildPoster() {
        let size = targetSize
        let colors = selectedPreset.colors
        let symbol = customSymbol.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            ? selectedPreset.symbolName
            : customSymbol
        let scale = symbolScale
        let intensity = colorIntensity

        let renderer = UIGraphicsImageRenderer(size: size)
        let image = renderer.image { ctx in
            let rect = CGRect(origin: .zero, size: size)

            // Чистый тёмный фон без лишнего шума
            UIColor.black.setFill()
            ctx.fill(rect)

            // Цвета по краям/углам, центр остаётся чистым для символа
            let edgePoints: [CGPoint] = [
                CGPoint(x: size.width * 0.16, y: size.height * 0.22),
                CGPoint(x: size.width * 0.86, y: size.height * 0.30),
                CGPoint(x: size.width * 0.50, y: size.height * 0.86)
            ]

            for (idx, color) in colors.enumerated() {
                let center = edgePoints[idx % edgePoints.count]
                let radius = size.width * 0.52
                let uiColor = UIColor(color)

                if let gradient = CGGradient(
                    colorsSpace: CGColorSpaceCreateDeviceRGB(),
                    colors: [
                        uiColor.withAlphaComponent(0.55 * intensity).cgColor,
                        UIColor.clear.cgColor
                    ] as CFArray,
                    locations: [0.0, 1.0]
                ) {
                    ctx.cgContext.drawRadialGradient(
                        gradient,
                        startCenter: center,
                        startRadius: 8,
                        endCenter: center,
                        endRadius: radius,
                        options: .drawsAfterEndLocation
                    )
                }
            }

            // Чистый белый символ строго по центру без лишних свечений и блёсток
            let config = UIImage.SymbolConfiguration(pointSize: 210 * scale, weight: .semibold)
            if let sym = UIImage(systemName: symbol, withConfiguration: config)?
                .withTintColor(.white, renderingMode: .alwaysOriginal) {
                let drawRect = CGRect(
                    x: (size.width - sym.size.width) / 2,
                    y: (size.height - sym.size.height) / 2,
                    width: sym.size.width,
                    height: sym.size.height
                )
                sym.draw(in: drawRect)
            }
        }

        self.renderedImage = image
        writeToLocalContainer(image)
    }

    @discardableResult
    private func writeToLocalContainer(_ image: UIImage) -> URL? {
        guard let pngData = image.pngData() else { return nil }
        let fileURL = localContainerURL().appendingPathComponent("current_poster.png")
        do {
            try pngData.write(to: fileURL, options: .atomic)
            lastSavedPath = fileURL.lastPathComponent
            return fileURL
        } catch {
            statusMessage = "Ошибка записи в контейнер: \(error.localizedDescription)"
            return nil
        }
    }

    func saveToPhotos() {
        guard let image = renderedImage else {
            statusMessage = "Нет изображения"
            return
        }
        writeToLocalContainer(image)
        UIImageWriteToSavedPhotosAlbum(image, nil, nil, nil)
        statusMessage = "Сохранено в контейнер и Фото"
    }

    // Быстрый цикл подготовки + вызов системного листа применения обоев
    func applyViaSystemSheet(minimizeAfter: Bool = false) {
        saveToPhotos()
        showShareSheet = true
        statusMessage = "Выбери «Использовать как обои»"
        if minimizeAfter {
            minimizeWindow()
        }
    }

    func minimizeWindow() {
        withAnimation(.spring(response: 0.32, dampingFraction: 0.82)) {
            isMinimized = true
        }
    }

    func restoreWindow() {
        withAnimation(.spring(response: 0.32, dampingFraction: 0.82)) {
            isMinimized = false
        }
    }
}
