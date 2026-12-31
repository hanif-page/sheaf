#if os(iOS)
import SwiftUI
import SheafCore

/// Split Document sheet (`10.1`–`10.4`) wired to `SheafCore.SplitPlanner`.
@MainActor
public struct SplitDocumentSheet: View {
    @Bindable public var store: SheafLibraryStore
    public let document: DocumentItem
    public let totalPages: Int
    public let preselectedIndices: [Int]

    @Environment(\.dismiss) private var dismiss
    @State private var method: SplitMethod = .everyPage
    @State private var ranges: [SplitRange] = [SplitRange(startPage: 1, endPage: 1)]

    enum SplitMethod: String, CaseIterable, Identifiable {
        case selected = "Selected"
        case everyPage = "Every Page"
        case byRanges = "By Ranges"
        var id: String { rawValue }
    }

    public init(
        store: SheafLibraryStore,
        document: DocumentItem,
        totalPages: Int,
        preselectedIndices: [Int] = []
    ) {
        self.store = store
        self.document = document
        self.totalPages = totalPages
        self.preselectedIndices = preselectedIndices
        if !preselectedIndices.isEmpty {
            _method = State(initialValue: .selected)
        }
        if totalPages >= 2 {
            let mid = max(1, totalPages / 2)
            _ranges = State(initialValue: [
                SplitRange(startPage: 1, endPage: mid),
                SplitRange(startPage: mid + 1, endPage: totalPages),
            ])
        }
    }

    private var validationError: String? {
        switch method {
        case .selected:
            preselectedIndices.isEmpty ? "Select at least one page to split." : nil
        case .everyPage:
            totalPages < 2 ? "Document only has 1 page." : nil
        case .byRanges:
            SplitPlanner.validate(ranges: ranges, totalPages: totalPages)
        }
    }

    public var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker("Method", selection: $method) {
                        ForEach(SplitMethod.allCases) { option in
                            Text(option.rawValue).tag(option)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                switch method {
                case .selected:
                    Section {
                        Text("Create a new PDF with \(preselectedIndices.count) selected \(preselectedIndices.count == 1 ? "page" : "pages").")
                            .font(SheafTypography.subheadline)
                    }
                case .everyPage:
                    Section {
                        Text("Create \(totalPages) single-page documents named \"\(document.title) – p1\" … \"p\(totalPages)\".")
                            .font(SheafTypography.subheadline)
                    }
                case .byRanges:
                    Section("Page Ranges (1–\(totalPages))") {
                        ForEach($ranges) { $range in
                            HStack {
                                Stepper("Start \(range.startPage)", value: $range.startPage, in: 1...max(1, totalPages))
                                Stepper("End \(range.endPage)", value: $range.endPage, in: 1...max(1, totalPages))
                            }
                        }
                        Button("Add Range") {
                            ranges.append(SplitRange(startPage: 1, endPage: totalPages))
                        }
                        .foregroundStyle(SheafColors.accent)
                    }
                }

                if let validationError {
                    Section {
                        Text(validationError)
                            .foregroundStyle(SheafColors.statusDanger)
                            .font(SheafTypography.footnote)
                    }
                }
            }
            .navigationTitle("Split Document")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Split") { performSplit() }
                        .fontWeight(.semibold)
                        .disabled(validationError != nil)
                }
            }
        }
        .presentationDetents([.large])
        .presentationCornerRadius(SheafRadius.sheet)
    }

    private func performSplit() {
        let sourceURL = store.documentStore.url(for: document.relativePath)
        let outputs: [SplitOutput]
        do {
            switch method {
            case .selected:
                outputs = [try SplitPlanner.selectedPages(baseTitle: document.title, totalPages: totalPages, selectedIndices: preselectedIndices)]
            case .everyPage:
                outputs = SplitPlanner.everyPage(baseTitle: document.title, totalPages: totalPages)
            case .byRanges:
                outputs = try SplitPlanner.byRanges(baseTitle: document.title, totalPages: totalPages, ranges: ranges)
            }
        } catch {
            return
        }

        let existing = (try? store.documentStore.listDocuments(in: document.folderPath).map(\.title)) ?? []
        var used = existing
        var created = 0
        for output in outputs {
            if let data = PDFRenderService.extractPages(from: sourceURL, pageIndices: output.pageIndices) {
                let uniqueTitle = FileNameHelper.uniqueName(base: output.title, existingNames: used)
                if (try? store.documentStore.savePDF(data, named: uniqueTitle, in: document.folderPath)) != nil {
                    used.append(uniqueTitle)
                    created += 1
                }
            }
        }
        store.reload(in: document.folderPath)
        store.showToast("Created \(created) \(created == 1 ? "document" : "documents")", tone: .success)
        dismiss()
    }
}

/// Merge Documents sheet (`11.1`–`11.4`) wired to `SheafCore.MergePlanner`.
@MainActor
public struct MergeDocumentsSheet: View {
    @Bindable public var store: SheafLibraryStore
    public let initialDocument: DocumentItem

    @Environment(\.dismiss) private var dismiss
    @State private var selectedPaths: [String]
    @State private var outputTitle: String = MergePlanner.defaultMergedTitle()
    @State private var deleteOriginals = false

    public init(store: SheafLibraryStore, initialDocument: DocumentItem) {
        self.store = store
        self.initialDocument = initialDocument
        _selectedPaths = State(initialValue: [initialDocument.relativePath])
    }

    private var candidateDocuments: [DocumentItem] {
        store.documents(in: initialDocument.folderPath)
    }

    public var body: some View {
        NavigationStack {
            Form {
                Section("Output Name") {
                    TextField("Merged document name", text: $outputTitle)
                    Toggle("Delete originals after merging", isOn: $deleteOriginals)
                }

                Section("Select Documents (in order)") {
                    ForEach(candidateDocuments) { doc in
                        let orderIndex = selectedPaths.firstIndex(of: doc.relativePath)
                        Button {
                            if let idx = orderIndex {
                                if doc.relativePath != initialDocument.relativePath {
                                    selectedPaths.remove(at: idx)
                                }
                            } else {
                                selectedPaths.append(doc.relativePath)
                            }
                        } label: {
                            HStack {
                                if let orderIndex {
                                    Text("\(orderIndex + 1)")
                                        .font(SheafTypography.footnote.weight(.bold))
                                        .foregroundStyle(SheafColors.accentOn)
                                        .frame(width: 24, height: 24)
                                        .background(SheafColors.accent, in: Circle())
                                } else {
                                    Image(systemName: SheafSymbols.unselected)
                                        .foregroundStyle(SheafColors.labelTertiary)
                                        .frame(width: 24, height: 24)
                                }
                                Text(doc.title)
                                    .foregroundStyle(SheafColors.labelPrimary)
                                Spacer()
                            }
                        }
                    }
                }
            }
            .navigationTitle("Merge With…")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Merge") { performMerge() }
                        .fontWeight(.semibold)
                        .disabled(selectedPaths.count < 2)
                }
            }
        }
        .presentationDetents([.large])
        .presentationCornerRadius(SheafRadius.sheet)
    }

    private func performMerge() {
        let urls = selectedPaths.map { store.documentStore.url(for: $0) }
        guard let mergedData = PDFRenderService.mergePDFs(urls: urls) else { return }
        let existing = (try? store.documentStore.listDocuments(in: initialDocument.folderPath).map(\.title)) ?? []
        let uniqueTitle = FileNameHelper.uniqueName(base: outputTitle, existingNames: existing)
        if let created = try? store.documentStore.savePDF(mergedData, named: uniqueTitle, in: initialDocument.folderPath) {
            if deleteOriginals {
                for path in selectedPaths {
                    _ = try? store.trashStore.moveToTrash(relativePath: path)
                }
            }
            store.newlySavedPath = created.relativePath
            store.reload(in: initialDocument.folderPath)
            store.showToast("Merged \(selectedPaths.count) documents", tone: .success)
        }
        dismiss()
    }
}
#endif
