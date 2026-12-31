#if os(iOS)
import SwiftUI

/// 44×44 circular glass icon button (`GlassIconButton`, `2:613`).
public struct GlassIconButton: View {
    public let systemImage: String
    public let accessibilityLabel: String
    public var isDisabled: Bool
    public let action: () -> Void

    public init(
        systemImage: String,
        accessibilityLabel: String,
        isDisabled: Bool = false,
        action: @escaping () -> Void
    ) {
        self.systemImage = systemImage
        self.accessibilityLabel = accessibilityLabel
        self.isDisabled = isDisabled
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.system(size: 17, weight: .regular))
                .foregroundStyle(SheafColors.labelPrimary)
                .frame(width: 44, height: 44)
                .sheafGlass(.regular, in: Circle())
        }
        .buttonStyle(.plain)
        .opacity(isDisabled ? 0.4 : 1.0)
        .disabled(isDisabled)
        .accessibilityLabel(accessibilityLabel)
    }
}

/// Primary floating Scan button (`ScanFAB`, `2:657`).
public struct ScanFAB: View {
    public let label: String
    public var subtitle: String?
    public let action: () -> Void

    public init(label: String = "Scan", subtitle: String? = nil, action: @escaping () -> Void) {
        self.label = label
        self.subtitle = subtitle
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            VStack(spacing: 1) {
                HStack(spacing: SheafSpacing.xs) {
                    Image(systemName: SheafSymbols.scan)
                        .font(.system(size: 20, weight: .semibold))
                    Text(label)
                        .font(SheafTypography.headline)
                }
                if let subtitle, !subtitle.isEmpty {
                    Text(subtitle)
                        .font(SheafTypography.caption2)
                        .opacity(0.85)
                }
            }
            .foregroundStyle(SheafColors.accentOn)
            .padding(.horizontal, SheafSpacing.xl)
            .frame(height: subtitle == nil ? 64 : 70)
            .sheafGlass(.tinted, in: Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("sheaf.scan.fab")
    }
}

public struct ToolbarActionItem: Identifiable, Sendable {
    public let id: String
    public let title: String
    public let systemImage: String
    public var isDestructive: Bool
    public var isDisabled: Bool

    public init(
        id: String? = nil,
        title: String,
        systemImage: String,
        isDestructive: Bool = false,
        isDisabled: Bool = false
    ) {
        self.id = id ?? title
        self.title = title
        self.systemImage = systemImage
        self.isDestructive = isDestructive
        self.isDisabled = isDisabled
    }
}

/// Floating glass bottom capsule toolbar (`FloatingToolbar`, `2:1242`).
public struct FloatingToolbar: View {
    public let items: [ToolbarActionItem]
    public var style: SheafGlassStyle
    public let onSelect: (ToolbarActionItem) -> Void

    public init(
        items: [ToolbarActionItem],
        style: SheafGlassStyle = .regular,
        onSelect: @escaping (ToolbarActionItem) -> Void
    ) {
        self.items = items
        self.style = style
        self.onSelect = onSelect
    }

    public var body: some View {
        HStack(spacing: SheafSpacing.md) {
            ForEach(items) { item in
                Button {
                    onSelect(item)
                } label: {
                    VStack(spacing: 3) {
                        Image(systemName: item.systemImage)
                            .font(.system(size: 18, weight: .regular))
                        Text(item.title)
                            .font(SheafTypography.caption2)
                    }
                    .foregroundStyle(
                        item.isDestructive ? SheafColors.statusDanger : SheafColors.labelPrimary
                    )
                    .frame(minWidth: 52, minHeight: 44)
                    .opacity(item.isDisabled ? 0.35 : 1.0)
                }
                .buttonStyle(.plain)
                .disabled(item.isDisabled)
            }
        }
        .padding(.horizontal, SheafSpacing.md)
        .frame(height: 56)
        .sheafGlass(style, in: RoundedRectangle(cornerRadius: SheafRadius.xl, style: .continuous))
    }
}

/// Floating page counter pill (`PageIndicatorPill`, `2:1590`), e.g. `"2 / 5"`.
public struct PageIndicatorPill: View {
    public let current: Int
    public let total: Int

    public init(current: Int, total: Int) {
        self.current = current
        self.total = total
    }

    public var body: some View {
        Text("\(current) / \(total)")
            .font(SheafTypography.footnote.weight(.semibold))
            .monospacedDigit()
            .foregroundStyle(SheafColors.labelPrimary)
            .padding(.horizontal, SheafSpacing.sm)
            .padding(.vertical, 6)
            .sheafGlass(.regular, in: Capsule())
    }
}
#endif
