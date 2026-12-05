import SwiftUI
import UIKit

struct ContentView: View {
    @EnvironmentObject private var engine: PosterEngine

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            if engine.isMinimized {
                minimizedOverlay
            } else {
                posterStudioView
            }
        }
        .sheet(isPresented: $engine.showShareSheet) {
            if let img = engine.renderedImage {
                ActivityShareSheet(items: [img])
            }
        }
    }

    private var posterStudioView: some View {
        VStack(spacing: 14) {
            // Шапка в стиле Pocket Poster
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

                // Кнопка быстрого сворачивания
                Button {
                    engine.minimizeWindow()
                } label: {
                    Image(systemName: "arrow.down.right.and.arrow.up.left")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(.white)
                        .padding(10)
                        .background(.white.opacity(0.12), in: Circle())
                }
            }
            .padding(.horizontal)

            // Превью экрана блокировки
            ZStack {
                if let img = engine.renderedImage {
                    Image(uiImage: img)
                        .resizable()
                        .scaledToFill()
                } else {
                    Color.black
                }

                VStack(spacing: 2) {
                    Text("09:41")
                        .font(.system(size: 52, weight: .bold, design: .rounded))
                        .foregroundStyle(.white.opacity(0.92))
                    Text("Dec 5")
                        .font(.footnote.weight(.medium))
                        .foregroundStyle(.white.opacity(0.75))
                }
                .offset(y: -115)
            }
            .frame(width: 205, height: 380)
            .clipShape(RoundedRectangle(cornerRadius: 34, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 34, style: .continuous)
                    .stroke(.white.opacity(0.22), lineWidth: 1.5)
            )

            // Выбор пресета
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(PosterPresets.all) { preset in
                        let isSelected = preset.id == engine.selectedPreset.id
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
                                    .frame(width: 16, height: 16)

                                Text(preset.title)
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(.white)
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 9)
                            .background(
                                isSelected ? Color.white.opacity(0.22) : Color.white.opacity(0.08),
                                in: Capsule()
                            )
                            .overlay(
                                Capsule().stroke(isSelected ? .white.opacity(0.65) : .clear, lineWidth: 1)
                            )
                        }
                    }
                }
                .padding(.horizontal)
            }

            // Насыщенность и размер символа
            VStack(spacing: 10) {
                HStack {
                    Text("Насыщенность")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.75))
                    Spacer()
                    Text("\(Int(engine.colorIntensity * 100))%")
                        .font(.caption.monospacedDigit())
                        .foregroundStyle(.white.opacity(0.75))
                }
                Slider(value: $engine.colorIntensity, in: 0.2...1.0)
                    .tint(.white)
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
                    .tint(.white)
                    .onChange(of: engine.symbolScale) { _ in
                        engine.rebuildPoster()
                    }
            }
            .padding(14)
            .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
            .padding(.horizontal)

            Spacer(minLength: 0)

            // Действия: сохранить + применить со сворачиванием
            HStack(spacing: 12) {
                Button {
                    engine.saveToPhotos()
                } label: {
                    Label("Сохранить", systemImage: "square.and.arrow.down")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(.white.opacity(0.14), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                }

                Button {
                    engine.applyViaSystemSheet(minimizeAfter: true)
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

    private var minimizedOverlay: some View {
        VStack {
            Spacer()
            HStack(spacing: 12) {
                if let img = engine.renderedImage {
                    Image(uiImage: img)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 34, height: 52)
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
                    engine.showShareSheet = true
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

private struct ActivityShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
