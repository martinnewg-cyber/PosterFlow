import SwiftUI
import UIKit

@MainActor
final class PosterEngine: ObservableObject {
    @Published var selectedPreset: PosterPreset = PosterPresets.all[0]
    @Published var customSymbol: String = "sparkles"
    @Published var colorIntensity: Double = 0.85
    @Published var symbolScale: Double = 1.0
    @Published var renderedImage: UIImage?
    @Published var statusMessage: String = "Готово к настройке"
    @Published var isMinimized: Bool = false
    @Published var showShareSheet: Bool = false

    // Стандартный размер под современные iPhone (высокое разрешение)
    private let targetSize = CGSize(width: 1290, height: 2796)

    init() {
        rebuildPoster()
    }

    func selectPreset(_ preset: PosterPreset) {
        selectedPreset = preset
        customSymbol = preset.symbolName
        rebuildPoster()
        statusMessage = "Выбран пресет: \(preset.title)"
    }

    func rebuildPoster() {
        let size = targetSize
        let colors = selectedPreset.colors.map { $0.opacity(colorIntensity) }
        let symbol = customSymbol.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            ? selectedPreset.symbolName
            : customSymbol
        let scale = symbolScale

        let renderer = UIGraphicsImageRenderer(size: size)
        let image = renderer.image { ctx in
            let rect = CGRect(origin: .zero, size: size)

            // Тёмная база как в Pocket Poster
            UIColor.black.setFill()
            ctx.fill(rect)

            // Мягкие цветовые пятна по краям
            let positions: [CGPoint] = [
                CGPoint(x: size.width * 0.22, y: size.height * 0.25),
                CGPoint(x: size.width * 0.80, y: size.height * 0.35),
                CGPoint(x: size.width * 0.50, y: size.height * 0.78)
            ]

            for (index, color) in colors.enumerated() {
                let center = positions[index % positions.count]
                let radius = size.width * 0.58
                let uiColor = UIColor(color)

                if let gradient = CGGradient(
                    colorsSpace: CGColorSpaceCreateDeviceRGB(),
                    colors: [uiColor.withAlphaComponent(0.55 * colorIntensity).cgColor, UIColor.clear.cgColor] as CFArray,
                    locations: [0.0, 1.0]
                ) {
                    ctx.cgContext.drawRadialGradient(
                        gradient,
                        startCenter: center,
                        startRadius: 10,
                        endCenter: center,
                        endRadius: radius,
                        options: .drawsAfterEndLocation
                    )
                }
            }

            // Центральный символ
            let config = UIImage.SymbolConfiguration(pointSize: 220 * scale, weight: .semibold)
            if let sym = UIImage(systemName: symbol, withConfiguration: config)?
                .withTintColor(.white, renderingMode: .alwaysOriginal) {
                let symSize = sym.size
                let drawRect = CGRect(
                    x: (size.width - symSize.width) / 2,
                    y: (size.height - symSize.height) / 2,
                    width: symSize.width,
                    height: symSize.height
                )
                sym.draw(in: drawRect)
            }
        }

        self.renderedImage = image
    }

    func saveToPhotos() {
        guard let image = renderedImage else {
            statusMessage = "Нет изображения для сохранения"
            return
        }
        UIImageWriteToSavedPhotosAlbum(image, nil, nil, nil)
        statusMessage = "Сохранено в Фото — можно ставить обои"
    }

    func openWallpaperFlow() {
        saveToPhotos()
        showShareSheet = true
        statusMessage = "Открыто меню применения обоев"
    }

    func minimizeWindow() {
        withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
            isMinimized = true
        }
        statusMessage = "Свёрнуто в мини-панель"
    }

    func restoreWindow() {
        withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
            isMinimized = false
        }
        statusMessage = "Развёрнуто"
    }
}
