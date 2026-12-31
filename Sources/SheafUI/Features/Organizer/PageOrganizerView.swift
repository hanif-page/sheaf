#if os(iOS)
import SwiftUI
import SheafCore

/// Page Organizer sheet (`09.1`–`09.8`) supporting reorder, rotate, delete, and PDF rewrite.
@MainActor
public struct PageOrganizerView: View {
    @Bindable public var store: SheafLibraryStore
    public let document: DocumentItem

    @Environment(\.dismiss) private var dismiss
    @State private var pageOrder: [Int]
    @State private var rotations: [Int: Int] = [:]
    @State private var selectedPositions: Set<Int> = []
    @State private var showSplit = false
    @State private var isSaving = false

    public init(store: SheafLibraryStore, document: DocumentItem, totalPages: Int) {
        self.store = store
        self.document = document
        self._pageOrder = State(initialValue: Array(0..<max(1, totalPages)))
    }

    private var fileURL: URL {
        store.documentStore.url(for: document.relativePath)
    }

    public var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                SheafColors.bgCanvas.ignoresSafeArea()

                ScrollView {
                    LazyVGrid(
                        columns: Array(repeating: GridItem(.flexible(), spacing: 14), count: 3),
                        spacing: SheafSpacing.md
                    ) {
                        ForEach(Array(pageOrder.enumerated()), id: \.offset) { pos, originalIdx in
                            let thumb = PDFRenderService.thumbnail(of: fileURL, pageIndex: originalIdx)
                            PageThumbnail(
                                pageNumber: pos + 1,
                                image: thumb,
                                rotationDegrees: rotations[originalIdx] ?? 0,
                                isSelected: selectedPositions.contains(pos),
                                isSelecting: !selectedPositions.isEmpty
                            )
                            .onTapGesture {
                                if selectedPositions.contains(pos) {
                                    selectedPositions.remove(pos)
                                } else {
                                    selectedPositions.insert(pos)
                                }
                            }
                        }
                    }
                    .padding(SheafSpacing.md)
                    .padding(.bottom, 100)
                }

                FloatingToolbar(items: [
                    ToolbarActionItem(title: "Rotate", systemImage: SheafSymbols.rotate, isDisabled: selectedPositions.isEmpty),
                    ToolbarActionItem(title: "Left", systemImage: SheafSymbols.chevronLeft, isDisabled: selectedPositions.count != 1 || selectedPositions.first == 0),
                    ToolbarActionItem(title: "Right", systemImage: SheafSymbols.chevronRight, isDisabled: selectedPositions.count != 1 || selectedPositions.first == pageOrder.count - 1),
                    ToolbarActionItem(title: "Split", systemImage: SheafSymbols.split, isDisabled: selectedPositions.isEmpty),
                    ToolbarActionItem(title: "Delete", systemImage: SheafSymbols.trash, isDestructive: true, isDisabled: selectedPositions.isEmpty || pageOrder.count - selectedPositions.count < 1),
                ]) { item in
                    handleAction(item.title)
                }
                .padding(.bottom, SheafSpacing.lg)

                if isSaving {
                    ProgressHUD(label: "Saving…")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(SheafColors.scrim.ignoresSafeArea())
                }
            }
            .navigationTitle(selectedPositions.isEmpty ? "\(pageOrder.count) Pages" : "\(selectedPositions.count) Selected")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { saveChanges() }
                        .fontWeight(.semibold)
                }
            }
            .sheet(isPresented: $showSplit) {
                SplitDocumentSheet(
                    store: store,
                    document: document,
                    totalPages: pageOrder.count,
                    preselectedIndices: selectedPositions.sorted()
                )
            }
        }
    }

    private func handleAction(_ title: String) {
        switch title {
        case "Rotate":
            for pos in selectedPositions where pageOrder.indices.contains(pos) {
                let idx = pageOrder[pos]
                rotations[idx] = ((rotations[idx] ?? 0) + 90) % 360
            }
        case "Left":
            guard let pos = selectedPositions.first, pos > 0 else { return }
            pageOrder.swapAt(pos, pos - 1)
            selectedPositions = [pos - 1]
        case "Right":
            guard let pos = selectedPositions.first, pos < pageOrder.count - 1 else { return }
            pageOrder.swapAt(pos, pos + 1)
            selectedPositions = [pos + 1]
        case "Split":
            showSplit = true
        case "Delete":
            guard pageOrder.count - selectedPositions.count >= 1 else { return }
            for pos in selectedPositions.sorted(by: >) where pageOrder.indices.contains(pos) {
                pageOrder.remove(at: pos)
            }
            selectedPositions.removeAll()
        default:
            break
        }
    }

    private func saveChanges() {
        isSaving = true
        if let updated = PDFRenderService.rewritePDF(at: fileURL, reorderedIndices: pageOrder, rotations: rotations) {
            try? updated.write(to: fileURL, options: .atomic)
            store.reload(in: document.folderPath)
            store.showToast("Saved page changes", tone: .success)
        }
        isSaving = false
        dismiss()
    }
}
#endif
