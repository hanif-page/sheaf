#if os(iOS)
import SwiftUI

/// Primary full-width pill button (`PrimaryButton`, `2:1253`).
public struct PrimaryButton: View {
    public let title: String
    public var isLoading: Bool
    public var isDisabled: Bool
    public let action: () -> Void

    public init(
        title: String,
        isLoading: Bool = false,
        isDisabled: Bool = false,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.isLoading = isLoading
        self.isDisabled = isDisabled
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            Group {
                if isLoading {
                    ProgressView()
                        .tint(SheafColors.accentOn)
                } else {
                    Text(title)
                        .font(SheafTypography.headline)
                }
            }
            .foregroundStyle(SheafColors.accentOn)
            .frame(maxWidth: .infinity, minHeight: 50)
            .background(SheafColors.accent, in: Capsule())
        }
        .buttonStyle(.plain)
        .opacity(isDisabled ? 0.45 : 1.0)
        .disabled(isDisabled || isLoading)
    }
}

/// Secondary pill button (`SecondaryButton`, `2:1262`).
public struct SecondaryButton: View {
    public let title: String
    public var isDestructive: Bool
    public let action: () -> Void

    public init(title: String, isDestructive: Bool = false, action: @escaping () -> Void) {
        self.title = title
        self.isDestructive = isDestructive
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            Text(title)
                .font(SheafTypography.headline)
                .foregroundStyle(isDestructive ? SheafColors.statusDanger : SheafColors.accent)
                .frame(maxWidth: .infinity, minHeight: 50)
                .background(SheafColors.fillQuaternary, in: Capsule())
        }
        .buttonStyle(.plain)
    }
}

/// Selection chip used for page size and quick picks (`Chip`, `2:1405`).
public struct SheafChip: View {
    public let title: String
    public var isSelected: Bool
    public let action: () -> Void

    public init(_ title: String, isSelected: Bool = false, action: @escaping () -> Void) {
        self.title = title
        self.isSelected = isSelected
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            Text(title)
                .font(SheafTypography.subheadline)
                .foregroundStyle(isSelected ? SheafColors.accentOn : SheafColors.labelPrimary)
                .padding(.horizontal, SheafSpacing.md)
                .frame(height: 32)
                .background(isSelected ? SheafColors.accent : SheafColors.fillQuaternary, in: Capsule())
        }
        .buttonStyle(.plain)
    }
}

public enum ToastTone: Sendable {
    case success
    case info
    case warning
    case error

    var color: Color {
        switch self {
        case .success: SheafColors.statusSuccess
        case .info: SheafColors.statusInfo
        case .warning: SheafColors.statusWarning
        case .error: SheafColors.statusDanger
        }
    }

    var systemImage: String {
        switch self {
        case .success: "checkmark.circle.fill"
        case .info: "info.circle.fill"
        case .warning: "exclamationmark.triangle.fill"
        case .error: "xmark.octagon.fill"
        }
    }
}

/// Floating glass toast / banner (`Toast / Banner`, `2:1544`).
public struct ToastBanner: View {
    public let message: String
    public let tone: ToastTone
    public var actionTitle: String?
    public var action: (() -> Void)?

    public init(
        message: String,
        tone: ToastTone,
        actionTitle: String? = nil,
        action: (() -> Void)? = nil
    ) {
        self.message = message
        self.tone = tone
        self.actionTitle = actionTitle
        self.action = action
    }

    public var body: some View {
        HStack(spacing: SheafSpacing.xs) {
            Image(systemName: tone.systemImage)
                .foregroundStyle(tone.color)
            Text(message)
                .font(SheafTypography.footnote.weight(.medium))
                .foregroundStyle(SheafColors.labelPrimary)
            if let actionTitle, let action {
                Spacer(minLength: SheafSpacing.xs)
                Button(actionTitle, action: action)
                    .font(SheafTypography.footnote.weight(.semibold))
                    .foregroundStyle(SheafColors.accent)
            }
        }
        .padding(.horizontal, SheafSpacing.md)
        .padding(.vertical, 10)
        .sheafGlass(.regular, in: Capsule())
    }
}

/// Centered square progress overlay (`ProgressHUD`, `2:1555`).
public struct ProgressHUD: View {
    public let label: String
    public var progress: Double?

    public init(label: String, progress: Double? = nil) {
        self.label = label
        self.progress = progress
    }

    public var body: some View {
        VStack(spacing: SheafSpacing.sm) {
            if let progress {
                ProgressView(value: progress)
                    .progressViewStyle(.circular)
                    .tint(SheafColors.accent)
            } else {
                ProgressView()
                    .tint(SheafColors.accent)
            }
            Text(label)
                .font(SheafTypography.footnote.weight(.medium))
                .foregroundStyle(SheafColors.labelPrimary)
                .multilineTextAlignment(.center)
        }
        .frame(width: 120, height: 120)
        .sheafGlass(.regular, in: RoundedRectangle(cornerRadius: SheafRadius.lg, style: .continuous))
    }
}
#endif
