#if os(iOS)
import SwiftUI
import SheafCore

/// Interactive Stage 3 preview screen showcasing all Figma-sliced Sheaf foundations
/// and components in Light & Dark modes. Replaced by the real Library view in Stage 4.
@MainActor
public struct DesignSystemPreviewView: View {
    @State private var selectedSection: PreviewSection = .library
    @State private var selectedChip: String = "A4"
    @State private var selectedColorMode: ColorMode = .color
    @State private var showDarkPreview = false
    @State private var showScanSheet = false

    public enum PreviewSection: String, CaseIterable, Identifiable {
        case library = "Library"
        case pages = "Pages"
        case controls = "Controls"
        public var id: String { rawValue }
    }

    public init() {}

    public var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                (selectedSection == .pages ? SheafColors.bgCanvas : SheafColors.bgPrimary)
                    .ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: SheafSpacing.md) {
                        Picker("Section", selection: $selectedSection) {
                            ForEach(PreviewSection.allCases) { section in
                                Text(section.rawValue).tag(section)
                            }
                        }
                        .pickerStyle(.segmented)
                        .padding(.horizontal, SheafSpacing.md)
                        .accessibilityIdentifier("sheaf.preview.sectionPicker")

                        switch selectedSection {
                        case .library:
                            librarySection
                        case .pages:
                            pagesSection
                        case .controls:
                            controlsSection
                        }
                    }
                    .padding(.top, SheafSpacing.xs)
                    .padding(.bottom, 110)
                }

                ScanFAB {
                    showScanSheet = true
                }
                .padding(.bottom, SheafSpacing.lg)
            }
            .navigationTitle("Sheaf")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showDarkPreview.toggle()
                    } label: {
                        Image(systemName: showDarkPreview ? "sun.max.fill" : "moon.fill")
                    }
                    .accessibilityLabel("Toggle appearance")
                    .accessibilityIdentifier("sheaf.preview.themeToggle")
                }
            }
            .sheet(isPresented: $showScanSheet) {
                scanSourceSheet
            }
        }
        .tint(SheafColors.accent)
        .preferredColorScheme(showDarkPreview ? .dark : .light)
    }

    private var librarySection: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionHeader("Folders")
                .padding(.horizontal, SheafSpacing.md)

            VStack(spacing: 0) {
                FolderRow(name: "Receipts", itemCount: 12)
                Divider()
                FolderRow(name: "Tax 2026", itemCount: 4)
                Divider()
                FolderRow(name: "Home & Rental", itemCount: 3)
            }
            .padding(.horizontal, SheafSpacing.md)

            SectionHeader("Documents")
                .padding(.horizontal, SheafSpacing.md)
                .padding(.top, SheafSpacing.md)

            DocumentRow(
                title: "Scan 2026-12-23 10.30",
                metadata: "3 pages · 1.2 MB · Today 10:30",
                syncState: .uploading(progress: 0.6),
                isNewlySaved: true
            )
            Divider().padding(.leading, 80)
            DocumentRow(
                title: "Electricity Bill – December",
                metadata: "2 pages · 640 KB · Yesterday",
                syncState: .synced
            )
            Divider().padding(.leading, 80)
            DocumentRow(
                title: "Rental Agreement 2027",
                metadata: "14 pages · 6.8 MB · Dec 15",
                syncState: .pending
            )
            Divider().padding(.leading, 80)
            DocumentRow(
                title: "Medical Lab Results",
                metadata: "4 pages · 1.9 MB · Dec 9",
                syncState: .failed
            )
            Divider().padding(.leading, 80)
            DocumentRow(
                title: "Warranty – Washing Machine",
                metadata: "6 pages · 2.3 MB · Nov 30",
                syncState: .synced,
                isImportedPDF: true
            )
        }
    }

    private var pagesSection: some View {
        VStack(spacing: SheafSpacing.lg) {
            PageIndicatorPill(current: 1, total: 3)

            LazyVGrid(
                columns: Array(repeating: GridItem(.flexible(), spacing: 14), count: 3),
                spacing: SheafSpacing.md
            ) {
                PageThumbnail(pageNumber: 1, isSelected: true, isSelecting: true)
                PageThumbnail(pageNumber: 2, colorMode: .blackAndWhite, isSelecting: true)
                PageThumbnail(pageNumber: 3, isPlaceholder: true)
                PageThumbnail(pageNumber: 4, colorMode: .autoEnhance, isLifted: true)
                AddPageTile {}
            }
            .padding(.horizontal, SheafSpacing.md)

            FloatingToolbar(items: [
                ToolbarActionItem(title: "Crop", systemImage: SheafSymbols.crop),
                ToolbarActionItem(title: "Rotate", systemImage: SheafSymbols.rotate),
                ToolbarActionItem(title: "Color", systemImage: SheafSymbols.colorMode),
                ToolbarActionItem(title: "Delete", systemImage: SheafSymbols.trash, isDestructive: true),
            ]) { _ in }
            .padding(.top, SheafSpacing.xs)
        }
    }

    private var controlsSection: some View {
        VStack(alignment: .leading, spacing: SheafSpacing.md) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: SheafSpacing.xs) {
                    ForEach(["A4", "Letter", "Legal", "A5", "A3", "Original"], id: \.self) { size in
                        SheafChip(size, isSelected: selectedChip == size) {
                            selectedChip = size
                        }
                    }
                }
                .padding(.horizontal, SheafSpacing.md)
            }

            HStack(spacing: SheafSpacing.sm) {
                ForEach([ColorMode.color, .grayscale, .blackAndWhite, .autoEnhance], id: \.self) { mode in
                    ColorModeCard(mode: mode, isSelected: selectedColorMode == mode) {
                        selectedColorMode = mode
                    }
                }
            }
            .frame(maxWidth: .infinity)

            VStack(spacing: SheafSpacing.sm) {
                PrimaryButton(title: "Save PDF") {}
                SecondaryButton(title: "Cancel") {}
                ToastBanner(message: "Saved to Files", tone: .success, actionTitle: "Open") {}
            }
            .padding(.horizontal, SheafSpacing.md)
        }
    }

    private var scanSourceSheet: some View {
        NavigationStack {
            VStack(spacing: SheafSpacing.xs) {
                SourceOptionRow(
                    systemImage: SheafSymbols.camera,
                    title: "Camera",
                    subtitle: "Scan pages with auto edge detection"
                ) { showScanSheet = false }
                Divider()
                SourceOptionRow(
                    systemImage: SheafSymbols.gallery,
                    title: "Photos",
                    subtitle: "Choose one or more photos"
                ) { showScanSheet = false }
                Divider()
                SourceOptionRow(
                    systemImage: SheafSymbols.importPDF,
                    title: "Import PDF",
                    subtitle: "Add a PDF from Files"
                ) { showScanSheet = false }
                Spacer()
            }
            .padding(.horizontal, SheafSpacing.md)
            .navigationTitle("New Scan")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button {
                        showScanSheet = false
                    } label: {
                        Image(systemName: SheafSymbols.close)
                    }
                    .accessibilityIdentifier("sheaf.scanSheet.close")
                }
            }
        }
        .presentationDetents([.medium])
        .presentationCornerRadius(SheafRadius.sheet)
    }
}
#endif
