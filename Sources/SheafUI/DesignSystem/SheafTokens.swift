#if os(iOS)
import SwiftUI

/// Spacing, radius, typography, SF Symbol names, and iOS 26 glass modifiers
/// matching Figma `01 Foundations` (`2:170`).
public enum SheafSpacing {
    public static let xxs: CGFloat = 4
    public static let xs: CGFloat = 8
    public static let sm: CGFloat = 12
    public static let md: CGFloat = 16
    public static let lg: CGFloat = 20
    public static let xl: CGFloat = 24
    public static let xxl: CGFloat = 32
    public static let xxxl: CGFloat = 40
}

public enum SheafRadius {
    public static let xs: CGFloat = 6
    public static let sm: CGFloat = 10
    public static let md: CGFloat = 14
    public static let lg: CGFloat = 22
    public static let xl: CGFloat = 28
    public static let sheet: CGFloat = 38
    public static let full: CGFloat = 999
}

public enum SheafTypography {
    public static let largeTitle = Font.largeTitle.weight(.bold)
    public static let title1 = Font.title.weight(.bold)
    public static let title2 = Font.title2.weight(.bold)
    public static let title3 = Font.title3.weight(.semibold)
    public static let headline = Font.headline
    public static let body = Font.body
    public static let callout = Font.callout
    public static let subheadline = Font.subheadline
    public static let footnote = Font.footnote
    public static let caption1 = Font.caption
    public static let caption2 = Font.caption2.weight(.medium)
    public static let monoCaption = Font.system(.caption, design: .monospaced)
}

public enum SheafSymbols {
    public static let scan = "doc.viewfinder"
    public static let camera = "camera"
    public static let gallery = "photo.on.rectangle.angled"
    public static let importPDF = "doc.badge.plus"
    public static let folder = "folder"
    public static let folderAdd = "folder.badge.plus"
    public static let search = "magnifyingglass"
    public static let sort = "arrow.up.arrow.down"
    public static let more = "ellipsis.circle"
    public static let selected = "checkmark.circle.fill"
    public static let unselected = "circle"
    public static let share = "square.and.arrow.up"
    public static let print = "printer"
    public static let rename = "pencil"
    public static let duplicate = "plus.square.on.square"
    public static let merge = "arrow.triangle.merge"
    public static let split = "scissors"
    public static let trash = "trash"
    public static let restore = "arrow.uturn.backward"
    public static let rotate = "rotate.right"
    public static let crop = "crop"
    public static let colorMode = "circle.lefthalf.filled"
    public static let pages = "square.grid.2x2"
    public static let settings = "gearshape"
    public static let cloudUploading = "icloud.and.arrow.up"
    public static let cloudSynced = "checkmark.icloud"
    public static let cloudFailed = "exclamationmark.icloud"
    public static let cloudOffline = "icloud.slash"
    public static let pending = "clock.arrow.circlepath"
    public static let close = "xmark"
    public static let chevronRight = "chevron.right"
    public static let chevronLeft = "chevron.left"
    public static let dragHandle = "line.3.horizontal"
    public static let autoEnhance = "wand.and.stars"
    public static let plus = "plus"
    public static let fullImage = "rectangle.dashed"
}

public enum SheafGlassStyle {
    case regular
    case tinted
    case thin
}

public extension View {
    /// Applies Sheaf's translucent surface matching `glass/regular`, `glass/tinted`, or `glass/thin`.
    @ViewBuilder
    func sheafGlass<S: InsettableShape>(_ style: SheafGlassStyle = .regular, in shape: S) -> some View {
        switch style {
        case .regular:
            self
                .background(.ultraThinMaterial, in: shape)
                .overlay(shape.strokeBorder(SheafColors.separator.opacity(0.35), lineWidth: 0.5))
                .shadow(color: SheafColors.pageShadow, radius: 12, x: 0, y: 6)
        case .tinted:
            self
                .background(SheafColors.accent.opacity(0.92), in: shape)
                .overlay(shape.strokeBorder(Color.white.opacity(0.35), lineWidth: 0.5))
                .shadow(color: SheafColors.pageShadow, radius: 12, x: 0, y: 6)
        case .thin:
            self
                .background(.thinMaterial, in: shape)
                .overlay(shape.strokeBorder(Color.white.opacity(0.25), lineWidth: 0.5))
        }
    }
}
#endif
