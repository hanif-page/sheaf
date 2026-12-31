#if os(iOS)
import SwiftUI
import SheafCore

/// 30-day Recently Deleted bin (`13.1`–`13.6`).
@MainActor
public struct RecentlyDeletedView: View {
    @Bindable public var store: SheafLibraryStore
    @State private var showDeleteAllConfirm = false

    public init(store: SheafLibraryStore) {
        self.store = store
    }

    public var body: some View {
        Group {
            if store.trashItems.isEmpty {
                EmptyState(
                    systemImage: SheafSymbols.trash,
                    title: "No recently deleted items",
                    message: "Deleted items stay here for 30 days before being removed forever."
                )
            } else {
                List {
                    Section {
                        ForEach(store.trashItems) { item in
                            let days = item.daysRemaining()
                            let metadata = days == 1 ? "1 day left" : "\(days) days left"
                            HStack {
                                DocumentRow(
                                    title: item.name,
                                    metadata: metadata,
                                    syncState: .none
                                )
                                .foregroundStyle(days <= 3 ? SheafColors.statusWarning : SheafColors.labelSecondary)
                            }
                            .listRowInsets(EdgeInsets())
                            .swipeActions(edge: .trailing) {
                                Button(role: .destructive) {
                                    store.deleteTrashForever(id: item.id)
                                } label: {
                                    Label("Delete Forever", systemImage: SheafSymbols.trash)
                                }
                                Button {
                                    store.restoreTrashItem(id: item.id)
                                } label: {
                                    Label("Restore", systemImage: SheafSymbols.restore)
                                }
                                .tint(SheafColors.accent)
                            }
                            .contextMenu {
                                Button {
                                    store.restoreTrashItem(id: item.id)
                                } label: {
                                    Label("Restore", systemImage: SheafSymbols.restore)
                                }
                                Button(role: .destructive) {
                                    store.deleteTrashForever(id: item.id)
                                } label: {
                                    Label("Delete Forever", systemImage: SheafSymbols.trash)
                                }
                            }
                        }
                    } header: {
                        Text("Items are deleted forever after 30 days. Copies on Google Drive are not affected.")
                            .textCase(nil)
                    }
                }
                .listStyle(.plain)
            }
        }
        .background(SheafColors.bgPrimary.ignoresSafeArea())
        .navigationTitle("Recently Deleted")
        .toolbar {
            if !store.trashItems.isEmpty {
                ToolbarItemGroup(placement: .topBarTrailing) {
                    Button("Restore All") {
                        store.restoreAllTrash()
                    }
                    Button("Delete All", role: .destructive) {
                        showDeleteAllConfirm = true
                    }
                }
            }
        }
        .confirmationDialog(
            "Delete \(store.trashItems.count) items forever?",
            isPresented: $showDeleteAllConfirm,
            titleVisibility: .visible
        ) {
            Button("Delete All", role: .destructive) {
                store.deleteAllTrashForever()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This can't be undone. Copies on Google Drive are kept.")
        }
    }
}
#endif
