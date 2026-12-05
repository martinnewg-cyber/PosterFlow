import SwiftUI
import UIKit

struct ContentView: View {
    @EnvironmentObject private var engine: PosterEngine

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(white: 0.06), Color(white: 0.11)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            if engine.isMinimized {
                minimizedBar
            } else {
                mainPosterInterface
            }
        }
        .sheet(isPresented: $engine.showShareSheet) {
            if let image = engine.renderedImage {
                ShareSheet(items: [image])
            }
        }
    }

    private var mainPosterInterface: some View {
        VStack(spacing: 16) {
            // Верхняя панель в стиле Pocket Poster
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("PosterFlow")
                        .font(.title2.bold())
                        .foregroundStyle(.white)
                    Text(engine.statusMessage)
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.65))
                        .lineLimit(1)
                }

                Spacer()

                Button {
                    engine.minimizeWindow()
                } label: {
                    Image(systemName: "arrow.down.right.and.arrow.up.left")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(.white)
                        .padding(10)
                        .background(.white.opacity(0.12), in: Circle())
                }
            }
            .padding(.horizontal)

            // Превью экрана обоев
            ZStack {
                if let img = engine.renderedImage {
                    Image(uiImage: img)
                        .resizable()
                        .scaledToFill()
                } else {
                    Color.black
                }

                // Имитация часов Lock Screen
                VStack(spacing: 4) {
                    Text("09:41")
                        .font(.system(size: 54, weight: .bold, design: .rounded))
                        .foregroundStyle(.white.opacity(0.92))
                    Text("Saturday, Dec 5")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.white.opacity(0.75))
                }
                .offset(y: -110)
            }
            .frame(width: 210, height: 390)
            .clipShape(RoundedRectangle(cornerRadius: 34, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 34, style: .continuous)
                    .stroke(.white.opacity(0.22), lineWidth: 1.5)
            )
            .shadow(color: .black.opacity(0.6), radius: 20, y: 10)

            // Пресеты
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(PosterPresets.all) { preset in
                        let active = preset.id == engine.selectedPreset.id
                        Button {
                            engine.selectPreset(preset)
                        } label: {
                            HStack(spacing: 8) {
                                Circle()
                                    .fill(
                                        LinearGradient(
                                            colors: preset.colors,
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .frame(width: 18, height: 18)

                                Text(preset.title)
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(.white)
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 10)
                            .background(
                                active ? Color.white.opacity(0.22) : Color.white.opacity(0.08),
                                in: Capsule()
                            )
                            .overlay(
                                Capsule().stroke(active ? .white.opacity(0.6) : .clear, lineWidth: 1)
                            )
                        }
                    }
                }
                .padding(.horizontal)
            }

            // Настройки интенсивности и размера символа
            VStack(spacing: 10) {
                HStack {
                    Text("Яркость цветов")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.75))
                    Spacer()
                    Text("\(Int(engine.colorIntensity * 100))%")
                        .font(.caption.monospacedDigit())
                        .foregroundStyle(.white.opacity(0.75))
                }
                Slider(value: $engine.colorIntensity, in: 0.2...1.0)
                    .tint(.purple)
                    .onChange(of: engine.colorIntensity) { _ in
                        engine.rebuildPoster()
                    }

                HStack {
                    Text("Размер символа")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.75))
                    Spacer()
                    Text(String(format: "%.1fx", engine.symbolScale))
                        .font(.caption.monospacedDigit())
                        .foregroundStyle(.white.opacity(0.75))
                }
                Slider(value: $engine.symbolScale, in: 0.6...1.5)
                    .tint(.cyan)
                    .onChange(of: engine.symbolScale) { _ in
                        engine.rebuildPoster()
                    }
            }
            .padding(14)
            .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
            .padding(.horizontal)

            Spacer(minLength: 0)

            // Кнопки действия
            HStack(spacing: 12) {
                Button {
                    engine.saveToPhotos()
                } label: {
                    Label("В Фото", systemImage: "square.and.arrow.down")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(.white.opacity(0.14), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                }

                Button {
                    engine.openWallpaperFlow()
                } label: {
                    Label("Применить", systemImage: "sparkles.rectangle.stack")
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(.black)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(.white, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
            }
            .padding(.horizontal)
            .padding(.bottom, 10)
        }
        .padding(.top, 8)
    }

    private var minimizedBar: some View {
        VStack {
            Spacer()
            HStack(spacing: 12) {
                if let img = engine.renderedImage {
                    Image(uiImage: img)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 36, height: 54)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text("PosterFlow свёрнут")
                        .font(.subheadline.bold())
                        .foregroundStyle(.white)
                    Text(engine.statusMessage)
                        .font(.caption2)
                        .foregroundStyle(.white.opacity(0.7))
                        .lineLimit(1)
                }

                Spacer()

                Button {
                    engine.openWallpaperFlow()
                } label: {
                    Image(systemName: "square.and.arrow.up")
                        .foregroundStyle(.black)
                        .padding(9)
                        .background(.white, in: Circle())
                }

                Button {
                    engine.restoreWindow()
                } label: {
                    Image(systemName: "arrow.up.left.and.arrow.down.right")
                        .foregroundStyle(.white)
                        .padding(9)
                        .background(.white.opacity(0.16), in: Circle())
                }
            }
            .padding(12)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            .padding()
        }
    }
}

private struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
