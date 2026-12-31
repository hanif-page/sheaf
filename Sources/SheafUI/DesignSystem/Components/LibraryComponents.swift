#if os(iOS)
import SwiftUI

public enum SyncBadgeState: Equatable, Sendable {
    case none
    case synced
    case uploading(progress: Double)
    case pending
    case failed
    case off
}

/// Compact 18 pt cloud status icon (`SyncBadge`, `2:983`).
public struct SyncBadge: View {
    public let state: SyncBadgeState

    public init(state: SyncBadgeState) {
        self.state = state
    }

    public var body: some View {
        switch state {
        case .none, .off:
            EmptyView()
        case .synced:
            Image(systemName: SheafSymbols.cloudSynced)
                .font(.system(size: 16))
                .foregroundStyle(SheafColors.statusSuccess)
                .accessibilityLabel("Synced")
        case .uploading:
            Image(systemName: SheafSymbols.cloudUploading)
                .font(.system(size: 16))
                .foregroundStyle(SheafColors.statusInfo)
                .accessibilityLabel("Uploading")
        case .pending:
            Image(systemName: SheafSymbols.pending)
                .font(.system(size: 16))
                .foregroundStyle(SheafColors.statusWarning)
                .accessibilityLabel("Pending sync")
        case .failed:
            Image(systemName: SheafSymbols.cloudFailed)
                .font(.system(size: 16))
                .foregroundStyle(SheafColors.statusDanger)
                .accessibilityLabel("Sync failed")
        }
    }
}

/// Uppercase section header (`SectionHeader`, `2:988`).
public struct SectionHeader: View {
    public let title: String
    public var trailingActionTitle: String?
    public var trailingAction: (() -> Void)?

    public init(
        _ title: String,
        trailingActionTitle: String? = nil,
        trailingAction: (() -> Void)? = nil
    ) {
        self.title = title
        self.trailingActionTitle = trailingActionTitle
        self.trailingAction = trailingAction
    }

    public var body: some View {
        HStack {
            Text(title.uppercased())
                .font(SheafTypography.footnote)
                .foregroundStyle(SheafColors.labelSecondary)
            Spacer()
            if let trailingActionTitle, let trailingAction {
                Button(trailingActionTitle, action: trailingAction)
                    .font(SheafTypography.footnote)
                    .foregroundStyle(SheafColors.accent)
            }
        }
        .padding(.vertical, SheafSpacing.xxs)
    }
}

/// Library document list row (`DocumentRow`, `2:904`).
public struct DocumentRow: View {
    public let title: String
    public let metadata: String
    public var syncState: SyncBadgeState
    public var isImportedPDF: Bool
    public var isSelecting: Bool
    public var isSelected: Bool
    public var isNewlySaved: Bool
    public var thumbnail: UIImage?

    public init(
        title: String,
        metadata: String,
        syncState: SyncBadgeState = .none,
        isImportedPDF: Bool = false,
        isSelecting: Bool = false,
        isSelected: Bool = false,
        isNewlySaved: Bool = false,
        thumbnail: UIImage? = nil
    ) {
        self.title = title
        self.metadata = metadata
        self.syncState = syncState
        self.isImportedPDF = isImportedPDF
        self.isSelecting = isSelecting
        self.isSelected = isSelected
        self.isNewlySaved = isNewlySaved
        self.thumbnail = thumbnail
    }

    public var body: some View {
        HStack(spacing: SheafSpacing.sm) {
            if isSelecting {
                Image(systemName: isSelected ? SheafSymbols.selected : SheafSymbols.unselected)
                    .font(.system(size: 22))
                    .foregroundStyle(isSelected ? SheafColors.accent : SheafColors.labelTertiary)
            }

            thumbnailView

            VStack(alignment: .leading, spacing: SheafSpacing.xxs) {
                HStack(spacing: 6) {
                    Text(title)
                        .font(SheafTypography.headline)
                        .foregroundStyle(SheafColors.labelPrimary)
                        .lineLimit(1)
                        .truncationMode(.middle)
                    if isImportedPDF {
                        Text("PDF")
                            .font(SheafTypography.caption2)
                            .foregroundStyle(SheafColors.labelSecondary)
                            .padding(.horizontal, 5)
                            .padding(.vertical, 2)
                            .background(SheafColors.fillQuaternary, in: RoundedRectangle(cornerRadius: 4))
                    }
                }
                Text(metadata)
                    .font(SheafTypography.footnote)
                    .foregroundStyle(SheafColors.labelSecondary)
                    .lineLimit(1)
            }

            Spacer(minLength: SheafSpacing.xs)
            SyncBadge(state: syncState)
        }
        .frame(minHeight: 84)
        .padding(.horizontal, SheafSpacing.md)
        .background(isSelected || isNewlySaved ? SheafColors.accentSoft : Color.clear)
        .contentShape(Rectangle())
    }

    private var thumbnailView: some View {
        Group {
            if let thumbnail {
                Image(uiImage: thumbnail)
                    .resizable()
                    .scaledToFill()
            } else {
                ZStack {
                    SheafColors.pagePaper
                    VStack(alignment: .leading, spacing: 5) {
                        RoundedRectangle(cornerRadius: 1).fill(Color.black.opacity(0.14)).frame(width: 28, height: 3)
                        RoundedRectangle(cornerRadius: 1).fill(Color.black.opacity(0.08)).frame(width: 34, height: 2)
                        RoundedRectangle(cornerRadius: 1).fill(Color.black.opacity(0.08)).frame(width: 30, height: 2)
                        RoundedRectangle(cornerRadius: 1).fill(Color.black.opacity(0.08)).frame(width: 24, height: 2)
                    }
                }
            }
        }
        .frame(width: 52, height: 68)
        .clipShape(RoundedRectangle(cornerRadius: SheafRadius.xs, style: .continuous))
        .shadow(color: SheafColors.pageShadow, radius: 2, x: 0, y: 1)
    }
}

/// Library folder row (`FolderRow`, `2:958`).
public struct FolderRow: View {
    public let name: String
    public let itemCount: Int

    public init(name: String, itemCount: Int) {
        self.name = name
        self.itemCount = itemCount
    }

    public var body: some View {
        HStack(spacing: SheafSpacing.sm) {
            Image(systemName: SheafSymbols.folder)
                .font(.system(size: 20))
                .foregroundStyle(SheafColors.accent)
                .frame(width: 28)
            Text(name)
                .font(SheafTypography.body)
                .foregroundStyle(SheafColors.labelPrimary)
                .lineLimit(1)
            Spacer()
            Text("\(itemCount)")
                .font(SheafTypography.subheadline)
                .foregroundStyle(SheafColors.labelSecondary)
            Image(systemName: SheafSymbols.chevronRight)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(SheafColors.labelTertiary)
        }
        .frame(minHeight: 60)
        .contentShape(Rectangle())
    }
}

/// Centered empty state (`EmptyState`, `2:1569`).
public struct EmptyState: View {
    public let systemImage: String
    public let title: String
    public let message: String
    public var actionTitle: String?
    public var action: (() -> Void)?

    public init(
        systemImage: String,
        title: String,
        message: String,
        actionTitle: String? = nil,
        action: (() -> Void)? = nil
    ) {
        self.systemImage = systemImage
        self.title = title
        self.message = message
        self.actionTitle = actionTitle
        self.action = action
    }

    public var body: some View {
        VStack(spacing: SheafSpacing.sm) {
            Image(systemName: systemImage)
                .font(.system(size: 56))
                .foregroundStyle(SheafColors.labelTertiary)
            Text(title)
                .font(SheafTypography.title3)
                .foregroundStyle(SheafColors.labelPrimary)
                .multilineTextAlignment(.center)
            Text(message)
                .font(SheafTypography.subheadline)
                .foregroundStyle(SheafColors.labelSecondary)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 280)
            if let actionTitle, let action {
                PrimaryButton(title: actionTitle, action: action)
                    .padding(.top, SheafSpacing.xs)
                    .frame(maxWidth: 240)
            }
        }
        .padding(SheafSpacing.xl)
    }
}

/// Scan source sheet row (`SourceOptionRow`, `2:1479`).
public struct SourceOptionRow: View {
    public let systemImage: String
    public let title: String
    public let subtitle: String
    public let action: () -> Void

    public init(
        systemImage: String,
        title: String,
        subtitle: String,
        action: @escaping () -> Void
    ) {
        self.systemImage = systemImage
        self.title = title
        self.subtitle = subtitle
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            HStack(spacing: SheafSpacing.md) {
                Image(systemName: systemImage)
                    .font(.system(size: 20, weight: .medium))
                    .foregroundStyle(SheafColors.accent)
                    .frame(width: 48, height: 48)
                    .background(SheafColors.accentSoft, in: RoundedRectangle(cornerRadius: SheafRadius.md, style: .continuous))

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(SheafTypography.headline)
                        .foregroundStyle(SheafColors.labelPrimary)
                    Text(subtitle)
                        .font(SheafTypography.subheadline)
                        .foregroundStyle(SheafColors.labelSecondary)
                }
                Spacer()
                Image(systemName: SheafSymbols.chevronRight)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(SheafColors.labelTertiary)
            }
            .frame(minHeight: 72)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
#endif
