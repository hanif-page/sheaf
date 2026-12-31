#if os(iOS)
import SwiftUI
import SheafCore

/// Shared screen for Library root (`02.x`) and Folder detail (`03.x`).
@MainActor
public struct LibraryView: View {
    @Bindable public var store: SheafLibraryStore
    public let folderPath: String
    public let onScanTapped: (String) -> Void
    public let onOpenSettings: () -> Void

    @State private var isSelecting = false
    @State private var selectedPaths: Set<String> = []
    @State private var showNewFolderAlert = false
    @State private var newFolderName = ""
    @State private var newFolderError: String?

    @State private var renameTarget: DocumentItem?
    @State private var renameDraft = ""
    @State private var renameError: String?

    @State private var deleteTarget: DocumentItem?
    @State private var moveTargets: [String]?
    @State private var showTrash = false
    @State private var openedDocument: DocumentItem?

    public init(
        store: SheafLibraryStore,
        folderPath: String = "",
        onScanTapped: @escaping (String) -> Void = { _ in },
        onOpenSettings: @escaping () -> Void = {}
    ) {
        self.store = store
        self.folderPath = folderPath
        self.onScanTapped = onScanTapped
        self.onOpenSettings = onOpenSettings
    }

    private var screenTitle: String {
        folderPath.isEmpty ? "Sheaf" : (folderPath as NSString).lastPathComponent
    }

    private var isSearching: Bool {
        !store.searchQuery.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private var visibleFolders: [FolderItem] {
        store.folders(in: folderPath)
    }

    private var visibleDocuments: [DocumentItem] {
        store.documents(in: folderPath)
    }

    public var body: some View {
        let base = mainContent
            .background(SheafColors.bgPrimary.ignoresSafeArea())
            .navigationTitle(navigationTitleText)
            .navigationBarTitleDisplayMode(.large)
            .searchable(text: $store.searchQuery, prompt: "Search")
            .onChange(of: store.searchQuery) { _, _ in
                store.updateSearch()
            }
            .onSubmit(of: .search) {
                store.recordRecentSearch(store.searchQuery)
            }
            .toolbar { toolbarContent }
            .navigationDestination(isPresented: $showTrash) {
                RecentlyDeletedView(store: store)
            }
            .navigationDestination(item: $openedDocument) { doc in
                DocumentViewerView(store: store, document: doc)
            }

        return attachAlertsAndSheets(to: base)
    }

    private var navigationTitleText: String {
        if isSelecting {
            return selectedPaths.isEmpty ? "Select Items" : "\(selectedPaths.count) Selected"
        }
        return screenTitle
    }

    private var mainContent: some View {
        ZStack(alignment: .bottom) {
            contentList

            if let toast = store.toast {
                ToastBanner(
                    message: toast.message,
                    tone: toast.tone,
                    actionTitle: toast.actionTitle
                ) {
                    if toast.actionTitle == "Undo" {
                        store.undoLastDelete()
                    } else {
                        store.dismissToast()
                    }
                }
                .padding(.horizontal, SheafSpacing.md)
                .padding(.bottom, isSelecting ? 92 : 102)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }

            bottomBar
        }
    }

    @ViewBuilder
    private var bottomBar: some View {
        if isSelecting {
            FloatingToolbar(items: [
                ToolbarActionItem(title: "Move", systemImage: SheafSymbols.folder, isDisabled: selectedPaths.isEmpty),
                ToolbarActionItem(title: "Duplicate", systemImage: SheafSymbols.duplicate, isDisabled: selectedPaths.isEmpty),
                ToolbarActionItem(title: "Delete", systemImage: SheafSymbols.trash, isDestructive: true, isDisabled: selectedPaths.isEmpty),
            ]) { item in
                handleSelectionAction(item.title)
            }
            .padding(.bottom, SheafSpacing.md)
        } else {
            ScanFAB(
                label: "Scan",
                subtitle: folderPath.isEmpty ? nil : "into \(screenTitle)"
            ) {
                onScanTapped(folderPath)
            }
            .padding(.bottom, SheafSpacing.md)
        }
    }

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        if isSelecting {
            ToolbarItem(placement: .topBarLeading) {
                Button(selectedPaths.count == visibleDocuments.count && !visibleDocuments.isEmpty ? "Deselect All" : "Select All") {
                    if selectedPaths.count == visibleDocuments.count {
                        selectedPaths.removeAll()
                    } else {
                        selectedPaths = Set(visibleDocuments.map(\.relativePath))
                    }
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button("Done") {
                    isSelecting = false
                    selectedPaths.removeAll()
                }
                .fontWeight(.semibold)
            }
        } else {
            ToolbarItemGroup(placement: .topBarTrailing) {
                sortMenu
                moreMenu
            }
        }
    }

    private func attachAlertsAndSheets<V: View>(to view: V) -> some View {
        view
            .sheet(isPresented: Binding(
                get: { moveTargets != nil },
                set: { if !$0 { moveTargets = nil } }
            )) {
                if let paths = moveTargets {
                    MoveToFolderSheet(
                        store: store,
                        itemCount: paths.count,
                        currentFolder: folderPath
                    ) { destination in
                        store.moveItems(paths, toFolder: destination)
                        moveTargets = nil
                        isSelecting = false
                        selectedPaths.removeAll()
                    }
                }
            }
            .alert("New Folder", isPresented: $showNewFolderAlert) {
                TextField("Folder name", text: $newFolderName)
                Button("Cancel", role: .cancel) {
                    newFolderName = ""
                    newFolderError = nil
                }
                Button("Create") {
                    if let error = store.createFolder(named: newFolderName, in: folderPath) {
                        newFolderError = error
                        showNewFolderAlert = true
                    } else {
                        newFolderName = ""
                        newFolderError = nil
                    }
                }
            } message: {
                if let newFolderError {
                    Text(newFolderError)
                }
            }
            .alert("Rename Document", isPresented: Binding(
                get: { renameTarget != nil },
                set: { if !$0 { renameTarget = nil; renameError = nil } }
            )) {
                TextField("Document name", text: $renameDraft)
                Button("Cancel", role: .cancel) {
                    renameTarget = nil
                    renameError = nil
                }
                Button("Save") {
                    guard let target = renameTarget else { return }
                    if let error = store.renameDocument(at: target.relativePath, to: renameDraft) {
                        renameError = error
                    } else {
                        renameTarget = nil
                        renameError = nil
                    }
                }
            } message: {
                if let renameError {
                    Text(renameError)
                }
            }
            .confirmationDialog(
                deleteTarget.map { "Move \"\($0.title)\" to Recently Deleted?" } ?? "Delete document?",
                isPresented: Binding(
                    get: { deleteTarget != nil },
                    set: { if !$0 { deleteTarget = nil } }
                ),
                titleVisibility: .visible
            ) {
                Button("Delete", role: .destructive) {
                    if let target = deleteTarget {
                        store.deleteItem(at: target.relativePath, in: folderPath)
                        deleteTarget = nil
                    }
                }
                Button("Cancel", role: .cancel) {
                    deleteTarget = nil
                }
            } message: {
                Text("You can restore it for 30 days. The copy on Google Drive is kept.")
            }
    }

    @ViewBuilder
    private var contentList: some View {
        if isSearching {
            searchResultsList
        } else if visibleFolders.isEmpty && visibleDocuments.isEmpty {
            EmptyState(
                systemImage: folderPath.isEmpty ? SheafSymbols.scan : SheafSymbols.folder,
                title: folderPath.isEmpty ? "No documents yet" : "\(screenTitle) is empty",
                message: folderPath.isEmpty
                    ? "Tap Scan to turn paper into a PDF. Files appear in the Files app too."
                    : "Scan here or move documents into this folder."
            )
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            List {
                if store.foldersOnTop && !visibleFolders.isEmpty {
                    Section {
                        ForEach(visibleFolders) { folder in
                            NavigationLink {
                                LibraryView(
                                    store: store,
                                    folderPath: folder.relativePath,
                                    onScanTapped: onScanTapped,
                                    onOpenSettings: onOpenSettings
                                )
                            } label: {
                                FolderRow(name: folder.name, itemCount: folder.itemCount)
                            }
                            .accessibilityIdentifier("sheaf.folder.\(folder.name)")
                        }
                    } header: {
                        Text("FOLDERS")
                    }
                }

                if !visibleDocuments.isEmpty {
                    Section {
                        ForEach(visibleDocuments) { doc in
                            documentCell(doc)
                        }
                    } header: {
                        Text("DOCUMENTS")
                    }
                }

                Color.clear
                    .frame(height: 110)
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
            }
            .listStyle(.plain)
            .refreshable {
                store.reload(in: folderPath)
            }
        }
    }

    private var searchResultsList: some View {
        Group {
            if store.searchResults.isEmpty {
                EmptyState(
                    systemImage: SheafSymbols.search,
                    title: "No results for \"\(store.searchQuery)\"",
                    message: "Try a different name."
                )
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List {
                    Section {
                        ForEach(store.searchResults) { doc in
                            documentCell(doc, showFolderPath: true)
                        }
                    } header: {
                        Text("\(store.searchResults.count) \(store.searchResults.count == 1 ? "result" : "results")")
                    }
                }
                .listStyle(.plain)
            }
        }
    }

    private func documentCell(_ doc: DocumentItem, showFolderPath: Bool = false) -> some View {
        let sizeText = store.formatBytes(doc.byteSize)
        let dateText = doc.modifiedAt.formatted(.dateTime.month(.abbreviated).day())
        let meta = showFolderPath && !doc.folderPath.isEmpty
            ? "in \(doc.folderPath) · \(sizeText) · \(dateText)"
            : "\(sizeText) · \(dateText)"

        return DocumentRow(
            title: doc.title,
            metadata: meta,
            syncState: .none,
            isImportedPDF: doc.isImportedPDF,
            isSelecting: isSelecting,
            isSelected: selectedPaths.contains(doc.relativePath),
            isNewlySaved: store.newlySavedPath == doc.relativePath
        )
        .listRowInsets(EdgeInsets())
        .onTapGesture {
            if isSelecting {
                if selectedPaths.contains(doc.relativePath) {
                    selectedPaths.remove(doc.relativePath)
                } else {
                    selectedPaths.insert(doc.relativePath)
                }
            } else {
                openedDocument = doc
            }
        }
        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
            Button(role: .destructive) {
                deleteTarget = doc
            } label: {
                Label("Delete", systemImage: SheafSymbols.trash)
            }
            Button {
                moveTargets = [doc.relativePath]
            } label: {
                Label("Move", systemImage: SheafSymbols.folder)
            }
            .tint(.gray)
        }
        .contextMenu {
            Button {
                renameTarget = doc
                renameDraft = doc.title
                renameError = nil
            } label: {
                Label("Rename", systemImage: SheafSymbols.rename)
            }
            Button {
                store.duplicateDocument(at: doc.relativePath, in: folderPath)
            } label: {
                Label("Duplicate", systemImage: SheafSymbols.duplicate)
            }
            Button {
                moveTargets = [doc.relativePath]
            } label: {
                Label("Move to Folder", systemImage: SheafSymbols.folder)
            }
            Divider()
            Button(role: .destructive) {
                deleteTarget = doc
            } label: {
                Label("Delete", systemImage: SheafSymbols.trash)
            }
        }
    }

    private var sortMenu: some View {
        Menu {
            Section("Sort By") {
                sortChoice(.date, title: "Date")
                sortChoice(.name, title: "Name")
                sortChoice(.size, title: "Size")
            }
            Section("Order") {
                Button {
                    store.sortOrder = .descending
                    store.reload(in: folderPath)
                } label: {
                    Label(descendingLabel, systemImage: store.sortOrder == .descending ? "checkmark" : "")
                }
                Button {
                    store.sortOrder = .ascending
                    store.reload(in: folderPath)
                } label: {
                    Label(ascendingLabel, systemImage: store.sortOrder == .ascending ? "checkmark" : "")
                }
            }
            Section("Show") {
                Toggle("Folders on Top", isOn: $store.foldersOnTop)
            }
        } label: {
            Image(systemName: SheafSymbols.sort)
        }
        .accessibilityLabel("Sort")
        .accessibilityIdentifier("sheaf.library.sort")
    }

    private func sortChoice(_ option: SortOption, title: String) -> some View {
        Button {
            store.sortOption = option
            store.reload(in: folderPath)
        } label: {
            Label(title, systemImage: store.sortOption == option ? "checkmark" : "")
        }
    }

    private var descendingLabel: String {
        switch store.sortOption {
        case .date: "Newest First"
        case .name: "Z → A"
        case .size: "Largest First"
        }
    }

    private var ascendingLabel: String {
        switch store.sortOption {
        case .date: "Oldest First"
        case .name: "A → Z"
        case .size: "Smallest First"
        }
    }

    private var moreMenu: some View {
        Menu {
            Button {
                isSelecting = true
            } label: {
                Label("Select", systemImage: SheafSymbols.selected)
            }
            Button {
                newFolderName = ""
                newFolderError = nil
                showNewFolderAlert = true
            } label: {
                Label("New Folder", systemImage: SheafSymbols.folderAdd)
            }
            Button {
                showTrash = true
            } label: {
                let count = store.trashItems.count
                Label(count > 0 ? "Recently Deleted (\(count))" : "Recently Deleted", systemImage: SheafSymbols.trash)
            }
            Divider()
            Button(action: onOpenSettings) {
                Label("Settings", systemImage: SheafSymbols.settings)
            }
        } label: {
            Image(systemName: SheafSymbols.more)
        }
        .accessibilityLabel("More")
        .accessibilityIdentifier("sheaf.library.more")
    }

    private func handleSelectionAction(_ title: String) {
        let paths = Array(selectedPaths)
        guard !paths.isEmpty else { return }
        switch title {
        case "Move":
            moveTargets = paths
        case "Duplicate":
            for path in paths {
                store.duplicateDocument(at: path, in: folderPath)
            }
            isSelecting = false
            selectedPaths.removeAll()
        case "Delete":
            for path in paths {
                store.deleteItem(at: path, in: folderPath)
            }
            isSelecting = false
            selectedPaths.removeAll()
        default:
            break
        }
    }
}

/// Move to Folder sheet (`03.3 Move to Folder Sheet`).
@MainActor
struct MoveToFolderSheet: View {
    @Bindable var store: SheafLibraryStore
    let itemCount: Int
    let currentFolder: String
    let onSelect: (String) -> Void

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Button {
                    onSelect("")
                } label: {
                    HStack(spacing: SheafSpacing.sm) {
                        Image(systemName: "tray")
                            .foregroundStyle(SheafColors.accent)
                            .frame(width: 28)
                        Text("Sheaf (Top Level)")
                            .foregroundStyle(SheafColors.labelPrimary)
                        Spacer()
                        if currentFolder.isEmpty {
                            Text("Current")
                                .font(SheafTypography.caption1)
                                .foregroundStyle(SheafColors.labelSecondary)
                        }
                    }
                }
                .disabled(currentFolder.isEmpty)

                ForEach(store.allDestinationFolders()) { folder in
                    let isCurrent = folder.relativePath == currentFolder
                    Button {
                        onSelect(folder.relativePath)
                    } label: {
                        HStack {
                            FolderRow(name: folder.name, itemCount: folder.itemCount)
                            if isCurrent {
                                Text("Current")
                                    .font(SheafTypography.caption1)
                                    .foregroundStyle(SheafColors.labelSecondary)
                            }
                        }
                    }
                    .disabled(isCurrent)
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Move \(itemCount) \(itemCount == 1 ? "Item" : "Items")")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
        .presentationDetents([.large])
        .presentationCornerRadius(SheafRadius.sheet)
    }
}
#endif
