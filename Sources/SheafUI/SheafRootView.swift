#if os(iOS)
import SwiftUI
import SheafCore

/// Root container wiring Stage 4 Welcome -> Library / Folders / Recently Deleted.
/// Stage 5 wires Camera (VisionKit), PhotosPicker + Crop Editor, and Import PDF into `ScanSourceSheet`.
@MainActor
public struct SheafRootView: View {
    public let isUITesting: Bool

    @AppStorage("sheaf.hasOnboarded") private var hasOnboarded = false
    @State private var showWelcomeInTest = true
    @State private var store: SheafLibraryStore
    @State private var showScanSheet = false
    @State private var scanTargetFolder = ""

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
                            showScanSheet = true
                        },
                        onOpenSettings: {
                            store.showToast("Settings arrives in Stage 7", tone: .info)
                        }
                    )
                }
                .sheet(isPresented: $showScanSheet) {
                    scanSourceSheet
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
                    store.showToast("Camera capture arrives in Stage 5", tone: .info)
                }
                Divider()
                SourceOptionRow(
                    systemImage: SheafSymbols.gallery,
                    title: "Photos",
                    subtitle: "Choose one or more photos"
                ) {
                    showScanSheet = false
                    store.showToast("Photos import arrives in Stage 5", tone: .info)
                }
                Divider()
                SourceOptionRow(
                    systemImage: SheafSymbols.importPDF,
                    title: "Import PDF",
                    subtitle: "Add a PDF from Files"
                ) {
                    showScanSheet = false
                    store.showToast("PDF import arrives in Stage 5", tone: .info)
                }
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
