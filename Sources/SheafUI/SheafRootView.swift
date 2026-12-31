#if os(iOS)
import SwiftUI
import PhotosUI
import UniformTypeIdentifiers
import SheafCore

/// Root application shell wiring Welcome, Library/Folders, Trash, Settings,
/// Capture (VisionKit, PhotosPicker, Import PDF), Crop Editor, and Review.
@MainActor
public struct SheafRootView: View {
    public let isUITesting: Bool

    @AppStorage("sheaf.hasOnboarded") private var hasOnboarded = false
    @State private var showWelcomeInTest = true
    @State private var store: SheafLibraryStore
    @State private var defaultSettings = ScanSettings()
    @State private var sessionSettings = ScanSettings()

    @State private var showSettings = false
    @State private var showScanSheet = false
    @State private var scanTargetFolder = ""
    @State private var quickSettingsSource: CaptureSource?
    @State private var showCameraPrimer = false
    @State private var showCameraDenied = false
    @State private var showVisionKitScanner = false
    @State private var showPhotosPicker = false
    @State private var showPDFImporter = false
    @State private var selectedPhotoItems: [PhotosPickerItem] = []

    @State private var pendingCropPages: [CapturedPage]?
    @State private var pendingReviewPages: [CapturedPage]?
    @State private var isProcessingPhotos = false

    public init(isUITesting: Bool = false) {
        self.isUITesting = isUITesting
        _store = State(initialValue: SheafLibraryStore(isUITesting: isUITesting))
    }

    private var showingWelcome: Bool {
        isUITesting ? showWelcomeInTest : !hasOnboarded
    }

    public var body: some View {
        Group {
            if showingWelcome {
                WelcomeView {
                    if isUITesting {
                        showWelcomeInTest = false
                    } else {
                        hasOnboarded = true
                    }
                }
            } else {
                NavigationStack {
                    LibraryView(
                        store: store,
                        onScanTapped: { folder in
                            scanTargetFolder = folder
                            sessionSettings = defaultSettings
                            showScanSheet = true
                        },
                        onOpenSettings: {
                            showSettings = true
                        }
                    )
                    .navigationDestination(isPresented: $showSettings) {
                        SettingsView(store: store, defaultSettings: $defaultSettings)
                    }
                }
                .overlay {
                    if isProcessingPhotos {
                        ProgressHUD(label: "Detecting edges…")
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .background(SheafColors.scrim.ignoresSafeArea())
                    }
                }
                .sheet(isPresented: $showScanSheet) {
                    scanSourceSheet
                }
                .sheet(item: $quickSettingsSource) { source in
                    QuickScanSettingsSheet(
                        source: source,
                        settings: $sessionSettings,
                        onMakeDefaults: { updated in
                            defaultSettings = updated
                            store.showToast("Saved default scan settings", tone: .success)
                        },
                        onContinue: { updated in
                            sessionSettings = updated
                            launchCapture(source)
                        }
                    )
                }
                .sheet(isPresented: $showCameraPrimer) {
                    CameraPermissionPrimerSheet(
                        onContinue: {
                            showCameraPrimer = false
                            Task {
                                let granted = await CameraAuthorization.requestAccess()
                                if granted {
                                    quickSettingsSource = .camera
                                } else {
                                    showCameraDenied = true
                                }
                            }
                        },
                        onNotNow: {
                            showCameraPrimer = false
                        }
                    )
                }
                .sheet(isPresented: $showCameraDenied) {
                    CameraPermissionDeniedSheet {
                        showCameraDenied = false
                        quickSettingsSource = .photos
                    }
                }
                .fullScreenCover(isPresented: $showVisionKitScanner) {
                    VisionKitScannerView(
                        onScanComplete: { images in
                            showVisionKitScanner = false
                            let pages = images.map {
                                CapturedPage(source: .camera, originalImage: $0, colorMode: sessionSettings.colorMode)
                            }
                            if !pages.isEmpty {
                                pendingReviewPages = pages
                            }
                        },
                        onCancel: {
                            showVisionKitScanner = false
                        },
                        onError: { _ in
                            showVisionKitScanner = false
                            store.showToast("Camera scan failed", tone: .error)
                        }
                    )
                    .ignoresSafeArea()
                }
                .photosPicker(
                    isPresented: $showPhotosPicker,
                    selection: $selectedPhotoItems,
                    matching: .images
                )
                .onChange(of: selectedPhotoItems) { _, newItems in
                    guard !newItems.isEmpty else { return }
                    Task { await processSelectedPhotos(newItems) }
                }
                .fileImporter(
                    isPresented: $showPDFImporter,
                    allowedContentTypes: [.pdf],
                    allowsMultipleSelection: false
                ) { result in
                    handleImportedPDF(result)
                }
                .fullScreenCover(isPresented: Binding(
                    get: { pendingCropPages != nil },
                    set: { if !$0 { pendingCropPages = nil } }
                )) {
                    if let pages = pendingCropPages {
                        CropEditorView(
                            pages: pages,
                            onCancel: { pendingCropPages = nil },
                            onDone: { cropped in
                                pendingCropPages = nil
                                pendingReviewPages = cropped
                            }
                        )
                    }
                }
                .fullScreenCover(isPresented: Binding(
                    get: { pendingReviewPages != nil },
                    set: { if !$0 { pendingReviewPages = nil } }
                )) {
                    if let pages = pendingReviewPages {
                        ReviewView(
                            pages: pages,
                            settings: sessionSettings,
                            targetFolder: scanTargetFolder,
                            onCancel: { pendingReviewPages = nil },
                            onSave: { title, finalPages, finalSettings in
                                saveScannedPDF(title: title, pages: finalPages, settings: finalSettings)
                            }
                        )
                    }
                }
            }
        }
        .tint(SheafColors.accent)
    }

    private var scanSourceSheet: some View {
        NavigationStack {
            VStack(spacing: SheafSpacing.xs) {
                SourceOptionRow(
                    systemImage: SheafSymbols.camera,
                    title: "Camera",
                    subtitle: "Scan pages with auto edge detection"
                ) {
                    showScanSheet = false
                    handleCameraChosen()
                }
                Divider()
                SourceOptionRow(
                    systemImage: SheafSymbols.gallery,
                    title: "Photos",
                    subtitle: "Choose one or more photos"
                ) {
                    showScanSheet = false
                    quickSettingsSource = .photos
                }
                Divider()
                SourceOptionRow(
                    systemImage: SheafSymbols.importPDF,
                    title: "Import PDF",
                    subtitle: "Add a PDF from Files"
                ) {
                    showScanSheet = false
                    showPDFImporter = true
                }
                Spacer()
                HStack {
                    Text(defaultSettings.summary)
                        .font(SheafTypography.footnote)
                        .foregroundStyle(SheafColors.labelSecondary)
                    Spacer()
                    Button("Change") {
                        showScanSheet = false
                        quickSettingsSource = .photos
                    }
                    .font(SheafTypography.footnote.weight(.semibold))
                    .foregroundStyle(SheafColors.accent)
                }
                .padding(.bottom, SheafSpacing.md)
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

    private func handleCameraChosen() {
        switch CameraAuthorization.status {
        case .notDetermined:
            showCameraPrimer = true
        case .denied, .restricted:
            showCameraDenied = true
        case .authorized:
            quickSettingsSource = .camera
        @unknown default:
            showCameraPrimer = true
        }
    }

    private func launchCapture(_ source: CaptureSource) {
        switch source {
        case .camera:
            if VisionKitScannerView.isSupported {
                showVisionKitScanner = true
            } else {
                store.showToast("Camera scanner requires a physical iPhone", tone: .warning)
            }
        case .photos:
            showPhotosPicker = true
        case .importPDF:
            showPDFImporter = true
        }
    }

    private func processSelectedPhotos(_ items: [PhotosPickerItem]) async {
        isProcessingPhotos = true
        var pages: [CapturedPage] = []
        for item in items {
            if let data = try? await item.loadTransferable(type: Data.self),
               let image = UIImage(data: data) {
                let quad = ImageProcessingService.detectDocumentQuad(in: image) ?? .fullImage
                pages.append(
                    CapturedPage(
                        source: .gallery,
                        originalImage: image,
                        quad: quad,
                        colorMode: sessionSettings.colorMode
                    )
                )
            }
        }
        selectedPhotoItems = []
        isProcessingPhotos = false
        if !pages.isEmpty {
            pendingCropPages = pages
        }
    }

    private func handleImportedPDF(_ result: Result<[URL], Error>) {
        guard case .success(let urls) = result, let url = urls.first else { return }
        let secured = url.startAccessingSecurityScopedResource()
        defer { if secured { url.stopAccessingSecurityScopedResource() } }
        guard let data = try? Data(contentsOf: url) else {
            store.showToast("Could not read PDF", tone: .error)
            return
        }
        let baseName = url.deletingPathExtension().lastPathComponent
        let existing = (try? store.documentStore.listDocuments(in: scanTargetFolder).map(\.title)) ?? []
        let uniqueTitle = FileNameHelper.uniqueName(base: baseName, existingNames: existing)
        if let saved = try? store.documentStore.savePDF(data, named: uniqueTitle, in: scanTargetFolder) {
            store.newlySavedPath = saved.relativePath
            store.reload(in: scanTargetFolder)
            store.showToast("Imported \"\(saved.title)\"", tone: .success)
        }
    }

    private func saveScannedPDF(title: String, pages: [CapturedPage], settings: ScanSettings) {
        let data = PDFRenderService.renderPDF(pages: pages, settings: settings)
        let existing = (try? store.documentStore.listDocuments(in: scanTargetFolder).map(\.title)) ?? []
        let cleaned = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let finalBase = cleaned.isEmpty ? FileNameHelper.defaultScanName() : cleaned
        let uniqueTitle = FileNameHelper.uniqueName(base: finalBase, existingNames: existing)

        if let saved = try? store.documentStore.savePDF(data, named: uniqueTitle, in: scanTargetFolder) {
            store.newlySavedPath = saved.relativePath
            store.reload(in: scanTargetFolder)
            store.showToast("Saved to Files", tone: .success)
        }
        pendingReviewPages = nil
    }
}
#endif
