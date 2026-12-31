#if os(iOS)
import SwiftUI
import PDFKit
import UIKit
import SheafCore

/// Full-bleed Document Viewer (`08.1`–`08.7`) with tap-to-hide chrome,
/// native `PDFView`, Share/AirDrop, Print, Info sheet, Split, and Merge handoff.
@MainActor
public struct DocumentViewerView: View {
    @Bindable public var store: SheafLibraryStore
    public let document: DocumentItem

    @State private var showChrome = true
    @State private var showShareSheet = false
    @State private var showInfoSheet = false
    @State private var showOrganizer = false
    @State private var showSplitSheet = false
    @State private var showMergeSheet = false
    @State private var showRenameAlert = false
    @State private var renameDraft = ""
    @State private var currentPage = 1
    @State private var totalPages = 1

    public init(store: SheafLibraryStore, document: DocumentItem) {
        self.store = store
        self.document = document
        self._renameDraft = State(initialValue: document.title)
    }

    private var fileURL: URL {
        store.documentStore.url(for: document.relativePath)
    }

    public var body: some View {
        ZStack {
            SheafColors.bgCanvas.ignoresSafeArea()

            PDFKitRepresentable(url: fileURL, currentPage: $currentPage, totalPages: $totalPages)
                .ignoresSafeArea(edges: .bottom)
                .onTapGesture {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        showChrome.toggle()
                    }
                }

            if showChrome {
                VStack {
                    if document.isImportedPDF {
                        ToastBanner(
                            message: "Imported PDF · Crop and color changes aren't available.",
                            tone: .info
                        )
                        .padding(.horizontal, SheafSpacing.md)
                        .padding(.top, SheafSpacing.xs)
                    }

                    PageIndicatorPill(current: currentPage, total: max(1, totalPages))
                        .padding(.top, SheafSpacing.xs)

                    Spacer()

                    FloatingToolbar(items: [
                        ToolbarActionItem(title: "Share", systemImage: SheafSymbols.share),
                        ToolbarActionItem(title: "Pages", systemImage: SheafSymbols.pages),
                        ToolbarActionItem(title: "Split", systemImage: SheafSymbols.split),
                        ToolbarActionItem(title: "Print", systemImage: SheafSymbols.print),
                    ]) { item in
                        handleToolbar(item.title)
                    }
                    .padding(.bottom, SheafSpacing.lg)
                }
                .transition(.opacity)
            }
        }
        .navigationTitle(document.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(showChrome ? .visible : .hidden, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button {
                        renameDraft = document.title
                        showRenameAlert = true
                    } label: {
                        Label("Rename", systemImage: SheafSymbols.rename)
                    }
                    Button {
                        store.duplicateDocument(at: document.relativePath, in: document.folderPath)
                    } label: {
                        Label("Duplicate", systemImage: SheafSymbols.duplicate)
                    }
                    Button {
                        showMergeSheet = true
                    } label: {
                        Label("Merge With…", systemImage: SheafSymbols.merge)
                    }
                    Button {
                        showSplitSheet = true
                    } label: {
                        Label("Split…", systemImage: SheafSymbols.split)
                    }
                    Button {
                        showInfoSheet = true
                    } label: {
                        Label("Document Info", systemImage: "info.circle")
                    }
                } label: {
                    Image(systemName: SheafSymbols.more)
                }
            }
        }
        .sheet(isPresented: $showShareSheet) {
            ActivityShareSheet(items: [fileURL])
        }
        .sheet(isPresented: $showInfoSheet) {
            documentInfoSheet
        }
        .sheet(isPresented: $showOrganizer) {
            PageOrganizerView(
                store: store,
                document: document,
                totalPages: max(1, totalPages)
            )
        }
        .sheet(isPresented: $showSplitSheet) {
            SplitDocumentSheet(
                store: store,
                document: document,
                totalPages: max(1, totalPages),
                preselectedIndices: [max(0, currentPage - 1)]
            )
        }
        .sheet(isPresented: $showMergeSheet) {
            MergeDocumentsSheet(store: store, initialDocument: document)
        }
        .alert("Rename Document", isPresented: $showRenameAlert) {
            TextField("Document name", text: $renameDraft)
            Button("Cancel", role: .cancel) {}
            Button("Save") {
                _ = store.renameDocument(at: document.relativePath, to: renameDraft)
            }
        }
    }

    private func handleToolbar(_ action: String) {
        switch action {
        case "Share":
            showShareSheet = true
        case "Pages":
            showOrganizer = true
        case "Split":
            showSplitSheet = true
        case "Print":
            printPDF()
        default:
            break
        }
    }

    private func printPDF() {
        guard UIPrintInteractionController.canPrint(fileURL) else { return }
        let controller = UIPrintInteractionController.shared
        let info = UIPrintInfo(dictionary: nil)
        info.outputType = .general
        info.jobName = document.title
        controller.printInfo = info
        controller.printingItem = fileURL
        controller.present(animated: true)
    }

    private var documentInfoSheet: some View {
        NavigationStack {
            List {
                LabeledContent("Pages", value: "\(totalPages)")
                LabeledContent("File Size", value: store.formatBytes(document.byteSize))
                LabeledContent("Modified", value: document.modifiedAt.formatted(date: .abbreviated, time: .shortened))
                LabeledContent("Location", value: document.folderPath.isEmpty ? "On My iPhone › Sheaf" : "Sheaf › \(document.folderPath)")
                LabeledContent("Source", value: document.isImportedPDF ? "Imported PDF" : "Sheaf Scan")
            }
            .navigationTitle("Document Info")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { showInfoSheet = false }
                }
            }
        }
        .presentationDetents([.medium])
        .presentationCornerRadius(SheafRadius.sheet)
    }
}

private struct PDFKitRepresentable: UIViewRepresentable {
    let url: URL
    @Binding var currentPage: Int
    @Binding var totalPages: Int

    func makeUIView(context: Context) -> PDFView {
        let view = PDFView()
        view.autoScales = true
        view.displayMode = .singlePageContinuous
        view.displayDirection = .vertical
        view.backgroundColor = .clear
        if let doc = PDFDocument(url: url) {
            view.document = doc
            DispatchQueue.main.async {
                totalPages = max(1, doc.pageCount)
                currentPage = 1
            }
        }
        return view
    }

    func updateUIView(_ uiView: PDFView, context: Context) {
        if uiView.document?.documentURL != url, let doc = PDFDocument(url: url) {
            uiView.document = doc
            DispatchQueue.main.async {
                totalPages = max(1, doc.pageCount)
            }
        }
    }
}

public struct ActivityShareSheet: UIViewControllerRepresentable {
    public let items: [Any]

    public init(items: [Any]) {
        self.items = items
    }

    public func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    public func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
#endif
