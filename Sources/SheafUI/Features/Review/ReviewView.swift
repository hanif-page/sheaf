#if os(iOS)
import SwiftUI
import SheafCore

/// Pre-save Review screen (`07.1`–`07.13`) with tap-to-edit, rotate, color mode,
/// re-crop, delete guard, add more pages, and save to PDF.
@MainActor
public struct ReviewView: View {
    @State private var pages: [CapturedPage]
    @State private var settings: ScanSettings
    @State private var title: String
    @State private var selectedPageID: UUID?
    @State private var showColorSheet = false
    @State private var showCropSheet = false
    @State private var showSettingsSheet = false
    @State private var showDiscardAlert = false
    @State private var isSaving = false

    public let targetFolder: String
    public let onCancel: () -> Void
    public let onSave: (String, [CapturedPage], ScanSettings) -> Void

    public init(
        pages: [CapturedPage],
        settings: ScanSettings,
        targetFolder: String = "",
        initialTitle: String = FileNameHelper.defaultScanName(),
        onCancel: @escaping () -> Void,
        onSave: @escaping (String, [CapturedPage], ScanSettings) -> Void
    ) {
        self._pages = State(initialValue: pages)
        self._settings = State(initialValue: settings)
        self._title = State(initialValue: initialTitle)
        self.targetFolder = targetFolder
        self.onCancel = onCancel
        self.onSave = onSave
    }

    private var selectedIndex: Int? {
        guard let selectedPageID else { return nil }
        return pages.firstIndex { $0.id == selectedPageID }
    }

    public var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                SheafColors.bgCanvas.ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: SheafSpacing.md) {
                        HStack(spacing: SheafSpacing.xs) {
                            SheafChip(settings.pageSize.displayName, isSelected: true) {
                                showSettingsSheet = true
                            }
                            SheafChip(settings.quality.displayName) {
                                showSettingsSheet = true
                            }
                            Spacer()
                        }
                        .padding(.horizontal, SheafSpacing.md)

                        LazyVGrid(
                            columns: Array(repeating: GridItem(.flexible(), spacing: 14), count: 3),
                            spacing: SheafSpacing.md
                        ) {
                            ForEach(Array(pages.enumerated()), id: \.element.id) { index, page in
                                PageThumbnail(
                                    pageNumber: index + 1,
                                    image: page.croppedImage,
                                    colorMode: page.colorMode,
                                    rotationDegrees: page.rotationDegrees,
                                    isSelected: selectedPageID == page.id
                                )
                                .onTapGesture {
                                    selectedPageID = selectedPageID == page.id ? nil : page.id
                                }
                            }
                        }
                        .padding(.horizontal, SheafSpacing.md)
                        .padding(.bottom, 120)
                    }
                    .padding(.top, SheafSpacing.sm)
                }

                VStack(spacing: SheafSpacing.xs) {
                    if selectedIndex == nil {
                        Text("Tap a page to edit")
                            .font(SheafTypography.caption1)
                            .foregroundStyle(SheafColors.labelSecondary)
                    }
                    FloatingToolbar(items: [
                        ToolbarActionItem(
                            title: "Crop",
                            systemImage: SheafSymbols.crop,
                            isDisabled: selectedIndex == nil || !(pages[selectedIndex!].source.canTrimCrop)
                        ),
                        ToolbarActionItem(
                            title: "Rotate",
                            systemImage: SheafSymbols.rotate,
                            isDisabled: selectedIndex == nil
                        ),
                        ToolbarActionItem(
                            title: "Color",
                            systemImage: SheafSymbols.colorMode,
                            isDisabled: selectedIndex == nil || !(pages[selectedIndex!].source.canChangeColorMode)
                        ),
                        ToolbarActionItem(
                            title: "Delete",
                            systemImage: SheafSymbols.trash,
                            isDestructive: true,
                            isDisabled: selectedIndex == nil || pages.count <= 1
                        ),
                    ]) { item in
                        handleToolbar(item.title)
                    }
                }
                .padding(.bottom, SheafSpacing.lg)

                if isSaving {
                    ProgressHUD(label: "Saving PDF…")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(SheafColors.scrim.ignoresSafeArea())
                }
            }
            .navigationTitle($title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { showDiscardAlert = true }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        isSaving = true
                        onSave(title, pages, settings)
                    }
                    .fontWeight(.semibold)
                    .disabled(pages.isEmpty || isSaving)
                    .accessibilityIdentifier("sheaf.review.save")
                }
            }
            .alert("Discard this scan?", isPresented: $showDiscardAlert) {
                Button("Keep Editing", role: .cancel) {}
                Button("Discard", role: .destructive, action: onCancel)
            } message: {
                Text("\(pages.count) \(pages.count == 1 ? "page" : "pages") will be lost.")
            }
            .sheet(isPresented: $showColorSheet) {
                if let idx = selectedIndex {
                    colorModeSheet(pageIndex: idx)
                }
            }
            .sheet(isPresented: $showSettingsSheet) {
                QuickScanSettingsSheet(
                    source: .camera,
                    settings: $settings,
                    onMakeDefaults: { _ in },
                    onContinue: { updated in settings = updated }
                )
            }
            .fullScreenCover(isPresented: $showCropSheet) {
                if let idx = selectedIndex {
                    CropEditorView(
                        pages: [pages[idx]],
                        onCancel: { showCropSheet = false },
                        onDone: { updated in
                            if let first = updated.first {
                                pages[idx] = first
                            }
                            showCropSheet = false
                        }
                    )
                }
            }
        }
    }

    private func handleToolbar(_ action: String) {
        guard let idx = selectedIndex else { return }
        switch action {
        case "Crop":
            showCropSheet = true
        case "Rotate":
            pages[idx].rotationDegrees = (pages[idx].rotationDegrees + 90) % 360
        case "Color":
            showColorSheet = true
        case "Delete":
            guard pages.count > 1 else { return }
            pages.remove(at: idx)
            selectedPageID = nil
        default:
            break
        }
    }

    private func colorModeSheet(pageIndex: Int) -> some View {
        NavigationStack {
            VStack(spacing: SheafSpacing.lg) {
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: SheafSpacing.md) {
                    ForEach(ColorMode.allCases, id: \.self) { mode in
                        ColorModeCard(mode: mode, isSelected: pages[pageIndex].colorMode == mode) {
                            pages[pageIndex].colorMode = mode
                        }
                    }
                }
                .padding(.top, SheafSpacing.md)

                Button("Apply to all pages") {
                    let chosen = pages[pageIndex].colorMode
                    for i in pages.indices where pages[i].source.canChangeColorMode {
                        pages[i].colorMode = chosen
                    }
                    showColorSheet = false
                }
                .font(SheafTypography.subheadline)
                .foregroundStyle(SheafColors.accent)

                Spacer()
            }
            .padding(.horizontal, SheafSpacing.md)
            .navigationTitle("Color Mode")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { showColorSheet = false }
                }
            }
        }
        .presentationDetents([.medium])
        .presentationCornerRadius(SheafRadius.sheet)
    }
}
#endif
