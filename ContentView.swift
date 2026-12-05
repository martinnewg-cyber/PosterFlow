import SwiftUI
import UniformTypeIdentifiers

struct ContentView: View {
    @StateObject private var engine = PosterEngine()
    @State private var showImporter = false
    @State private var showSettings = false

    private var activePreviewItem: WallpaperItem? {
        if let id = engine.selectedPreviewID,
           let found = engine.items.first(where: { $0.id == id }) {
            return found
        }
        return engine.items.first
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        lockScreenPreviewCard
                        actionButtonsBar
                        presetsCollectionSection
                        consoleCard
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 28)
                }
            }
            .navigationTitle("Pocket Poster")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    statusPill
                }
                ToolbarItem(placement: .topBarTrailing) {
                    HStack(spacing: 12) {
                        Button {
                            showSettings = true
                        } label: {
                            Image(systemName: "gearshape.fill")
                                .foregroundStyle(.white.opacity(0.85))
                        }

                        Button {
                            showImporter = true
                        } label: {
                            Image(systemName: "plus.circle.fill")
                                .font(.title3)
                                .foregroundStyle(.blue)
                        }
                    }
                }
            }
            .fileImporter(
                isPresented: $showImporter,
                allowedContentTypes: [.data, .zip, .archive, .item],
                allowsMultipleSelection: false
            ) { result in
                if case .success(let urls) = result, let url = urls.first {
                    engine.importWallpaper(from: url)
                }
            }
            .sheet(isPresented: $showSettings) {
                SettingsSheet(engine: engine)
            }
        }
        .preferredColorScheme(.dark)
    }

    private var statusPill: some View {
        HStack(spacing: 6) {
            Circle()
                .fill(engine.isWritable ? Color.green : Color.orange)
                .frame(width: 8, height: 8)
            Text(engine.isWritable ? "Ready" : "Locked")
                .font(.caption.bold())
                .foregroundStyle(.white.opacity(0.9))
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(Color.white.opacity(0.1), in: Capsule())
    }

    // Карточка-превью в стиле iPhone Lock Screen (как в Pocket Poster)
    private var lockScreenPreviewCard: some View {
        let colors = activePreviewItem?.targetSlot.accentColors ?? [
            Color(red: 0.16, green: 0.24, blue: 0.48),
            Color(red: 0.08, green: 0.09, blue: 0.16)
        ]

        return VStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 34, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: colors,
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 34, style: .continuous)
                            .stroke(Color.white.opacity(0.22), lineWidth: 1.5)
                    )

                VStack(spacing: 6) {
                    // Dynamic Island / вырез
                    Capsule()
                        .fill(Color.black)
                        .frame(width: 72, height: 20)
                        .padding(.top, 12)

                    Text("Суббота, 5 декабря")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.85))
                        .padding(.top, 8)

                    Text("09:41")
                        .font(.system(size: 56, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)

                    Spacer()

                    if let item = activePreviewItem {
                        VStack(spacing: 4) {
                            Text(item.name)
                                .font(.subheadline.bold())
                                .foregroundStyle(.white)
                                .lineLimit(1)
                            Text("\(item.targetSlot.title) • .\(item.fileExtension)")
                                .font(.caption2)
                                .foregroundStyle(.white.opacity(0.75))
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(.ultraThinMaterial, in: Capsule())
                    } else {
                        Text("Нет выбранного пакета")
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.7))
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(.ultraThinMaterial, in: Capsule())
                    }

                    // Нижние кнопки фонарика и камеры
                    HStack {
                        Circle()
                            .fill(.ultraThinMaterial)
                            .frame(width: 34, height: 34)
                            .overlay(
                                Image(systemName: "flashlight.off.fill")
                                    .font(.caption)
                                    .foregroundStyle(.white)
                            )
                        Spacer()
                        Capsule()
                            .fill(Color.white.opacity(0.85))
                            .frame(width: 84, height: 4)
                        Spacer()
                        Circle()
                            .fill(.ultraThinMaterial)
                            .frame(width: 34, height: 34)
                            .overlay(
                                Image(systemName: "camera.fill")
                                    .font(.caption)
                                    .foregroundStyle(.white)
                            )
                    }
                    .padding(.horizontal, 18)
                    .padding(.bottom, 12)
                }
            }
            .frame(width: 210, height: 370)
            .shadow(color: colors.first?.opacity(0.35) ?? .clear, radius: 22, y: 10)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
    }

    private var actionButtonsBar: some View {
        HStack(spacing: 12) {
            Button {
                showImporter = true
            } label: {
                Label("Выбрать .tendies", systemImage: "folder.badge.plus")
                    .font(.subheadline.bold())
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
            }
            .buttonStyle(.borderedProminent)
            .tint(.blue)

            Button {
                if let current = activePreviewItem {
                    engine.applyWallpaper(itemID: current.id)
                }
            } label: {
                Label("Применить", systemImage: "checkmark.circle.fill")
                    .font(.subheadline.bold())
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
            }
            .buttonStyle(.borderedProminent)
            .tint(.green)
            .disabled(activePreviewItem == nil)
        }
    }

    private var presetsCollectionSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Мои пакеты")
                    .font(.title3.bold())
                    .foregroundStyle(.white)
                Spacer()
                if engine.lastBackupURL != nil {
                    Button {
                        engine.restoreLastBackup()
                    } label: {
                        Label("Сброс", systemImage: "arrow.uturn.backward")
                            .font(.caption.bold())
                    }
                    .buttonStyle(.bordered)
                    .tint(.orange)
                }
            }

            if engine.items.isEmpty {
                VStack(spacing: 10) {
                    Image(systemName: "sparkles.rectangle.stack")
                        .font(.system(size: 34))
                        .foregroundStyle(.blue)
                    Text("Загрузи файл .tendies или .zip")
                        .font(.subheadline.bold())
                        .foregroundStyle(.white)
                    Text("App Hash не требуется — выбери файл обоев, слот PosterBoard и нажми «Применить».")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(24)
                .background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
            } else {
                ForEach(engine.items) { item in
                    presetCard(item: item)
                }
            }
        }
    }

    private func presetCard(item: WallpaperItem) -> some View {
        let isSelected = activePreviewItem?.id == item.id

        return VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: item.targetSlot.accentColors,
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 46, height: 64)
                    .overlay(
                        Text("09:41")
                            .font(.system(size: 10, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                    )

                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Text(item.name)
                            .font(.headline)
                            .foregroundStyle(.white)
                            .lineLimit(1)
                        if item.isApplied {
                            Text("ACTIVE")
                                .font(.system(size: 9, weight: .heavy))
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Color.green.opacity(0.25), in: Capsule())
                                .foregroundStyle(.green)
                        }
                    }
                    Text("\(item.fileExtension.uppercased()) • \(item.formattedSize)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Button {
                    engine.deleteItem(item)
                } label: {
                    Image(systemName: "trash")
                        .font(.subheadline)
                        .foregroundStyle(.red.opacity(0.85))
                        .padding(8)
                        .background(Color.white.opacity(0.07), in: Circle())
                }
            }

            Picker("Слот", selection: Binding(
                get: { item.targetSlot },
                set: { newValue in
                    if let idx = engine.items.firstIndex(where: { $0.id == item.id }) {
                        engine.items[idx].targetSlot = newValue
                        engine.selectedPreviewID = item.id
                    }
                }
            )) {
                ForEach(TargetPosterSlot.allCases) { slot in
                    Text(slot.title).tag(slot)
                }
            }
            .pickerStyle(.segmented)
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Color.white.opacity(isSelected ? 0.1 : 0.06))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(isSelected ? Color.blue.opacity(0.7) : Color.clear, lineWidth: 1.5)
        )
        .onTapGesture {
            engine.selectedPreviewID = item.id
        }
    }

    private var consoleCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Журнал")
                .font(.footnote.bold())
                .foregroundStyle(.secondary)

            VStack(alignment: .leading, spacing: 5) {
                ForEach(engine.logs.prefix(8)) { entry in
                    Text("[\(entry.timestamp)] \(entry.message)")
                        .font(.system(.caption2, design: .monospaced))
                        .foregroundStyle(.white.opacity(0.75))
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .padding(12)
            .background(Color.white.opacity(0.05), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
    }
}

private struct SettingsSheet: View {
    @ObservedObject var engine: PosterEngine
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section("Путь контейнера PosterBoard") {
                    TextField("/var/mobile/...", text: $engine.targetBasePath)
                        .font(.system(.footnote, design: .monospaced))
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                    Button("Проверить доступ") {
                        engine.refreshAccessStatus()
                    }
                }

                Section("О программе") {
                    LabeledContent("Режим", value: "Без App Hash")
                    LabeledContent("Форматы", value: ".tendies, .zip")
                }
            }
            .navigationTitle("Настройки")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Готово") {
                        engine.refreshAccessStatus()
                        dismiss()
                    }
                }
            }
        }
    }
}