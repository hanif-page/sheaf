#if os(iOS)
import SwiftUI
import SheafCore

/// Page tile for Review and Organizer grids (`PageThumbnail`, `2:1186`).
/// Uses 118 × 166 pt A4 proportion and always stays white paper in Light & Dark modes.
public struct PageThumbnail: View {
    public let pageNumber: Int
    public var image: UIImage?
    public var colorMode: ColorMode
    public var rotationDegrees: Int
    public var isSelected: Bool
    public var isSelecting: Bool
    public var isLifted: Bool
    public var isPlaceholder: Bool

    public init(
        pageNumber: Int,
        image: UIImage? = nil,
        colorMode: ColorMode = .color,
        rotationDegrees: Int = 0,
        isSelected: Bool = false,
        isSelecting: Bool = false,
        isLifted: Bool = false,
        isPlaceholder: Bool = false
    ) {
        self.pageNumber = pageNumber
        self.image = image
        self.colorMode = colorMode
        self.rotationDegrees = rotationDegrees
        self.isSelected = isSelected
        self.isSelecting = isSelecting
        self.isLifted = isLifted
        self.isPlaceholder = isPlaceholder
    }

    public var body: some View {
        VStack(spacing: 6) {
            ZStack {
                if isPlaceholder {
                    RoundedRectangle(cornerRadius: SheafRadius.xs, style: .continuous)
                        .strokeBorder(style: StrokeStyle(lineWidth: 1.5, dash: [5, 4]))
                        .foregroundStyle(SheafColors.accent)
                } else {
                    paperContent
                        .rotationEffect(.degrees(Double(rotationDegrees)))
                        .clipShape(RoundedRectangle(cornerRadius: SheafRadius.xs, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: SheafRadius.xs, style: .continuous)
                                .strokeBorder(isSelected ? SheafColors.accent : Color.clear, lineWidth: 3)
                        )
                        .overlay(alignment: .topLeading) {
                            if colorMode != .color {
                                Text(colorMode.shortLabel)
                                    .font(SheafTypography.caption2)
                                    .foregroundStyle(.white)
                                    .padding(.horizontal, 5)
                                    .padding(.vertical, 2)
                                    .background(Color.black.opacity(0.65), in: Capsule())
                                    .padding(6)
                            }
                        }
                        .overlay(alignment: .topTrailing) {
                            if isSelecting || isSelected {
                                Image(systemName: isSelected ? SheafSymbols.selected : SheafSymbols.unselected)
                                    .font(.system(size: 20))
                                    .foregroundStyle(isSelected ? SheafColors.accent : .white)
                                    .background(Circle().fill(isSelected ? Color.white : Color.black.opacity(0.25)))
                                    .padding(6)
                            }
                        }
                        .shadow(
                            color: isLifted ? Color.black.opacity(0.22) : SheafColors.pageShadow,
                            radius: isLifted ? 16 : 2,
                            x: 0,
                            y: isLifted ? 12 : 1
                        )
                        .scaleEffect(isLifted ? 1.06 : 1.0)
                        .rotationEffect(.degrees(isLifted ? 2 : 0))
                }
            }
            .frame(width: 118, height: 166)

            Text("\(pageNumber)")
                .font(SheafTypography.monoCaption)
                .foregroundStyle(SheafColors.labelSecondary)
        }
    }

    private var paperContent: some View {
        Group {
            if let image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .background(SheafColors.pagePaper)
            } else {
                ZStack {
                    SheafColors.pagePaper
                    VStack(alignment: .leading, spacing: 8) {
                        RoundedRectangle(cornerRadius: 2).fill(Color.black.opacity(0.14)).frame(width: 68, height: 6)
                        RoundedRectangle(cornerRadius: 2).fill(Color.black.opacity(0.08)).frame(width: 86, height: 4)
                        RoundedRectangle(cornerRadius: 2).fill(Color.black.opacity(0.08)).frame(width: 78, height: 4)
                        RoundedRectangle(cornerRadius: 2).fill(Color.black.opacity(0.08)).frame(width: 84, height: 4)
                        Spacer().frame(height: 18)
                        RoundedRectangle(cornerRadius: 3).fill(Color.black.opacity(0.05)).frame(width: 86, height: 34)
                    }
                    .padding(14)
                }
            }
        }
    }
}

/// Dashed "Add" tile at the end of Review/Organizer grids (`AddPageTile`, `2:1197`).
public struct AddPageTile: View {
    public let action: () -> Void

    public init(action: @escaping () -> Void) {
        self.action = action
    }

    public var body: some View {
        VStack(spacing: 6) {
            Button(action: action) {
                VStack(spacing: 6) {
                    Image(systemName: SheafSymbols.plus)
                        .font(.system(size: 24, weight: .medium))
                    Text("Add")
                        .font(SheafTypography.footnote.weight(.medium))
                }
                .foregroundStyle(SheafColors.labelSecondary)
                .frame(width: 118, height: 166)
                .overlay(
                    RoundedRectangle(cornerRadius: SheafRadius.xs, style: .continuous)
                        .strokeBorder(style: StrokeStyle(lineWidth: 1.5, dash: [5, 4]))
                        .foregroundStyle(SheafColors.separator)
                )
            }
            .buttonStyle(.plain)

            Text(" ")
                .font(SheafTypography.monoCaption)
        }
    }
}

/// Color mode picker card (`ColorModeCard`, `2:1458`).
public struct ColorModeCard: View {
    public let mode: ColorMode
    public let isSelected: Bool
    public let action: () -> Void

    public init(mode: ColorMode, isSelected: Bool, action: @escaping () -> Void) {
        self.mode = mode
        self.isSelected = isSelected
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            VStack(spacing: SheafSpacing.xs) {
                ZStack(alignment: .topTrailing) {
                    RoundedRectangle(cornerRadius: SheafRadius.xs, style: .continuous)
                        .fill(SheafColors.pagePaper)
                        .frame(width: 84, height: 112)
                        .overlay(
                            RoundedRectangle(cornerRadius: SheafRadius.xs, style: .continuous)
                                .strokeBorder(isSelected ? SheafColors.accent : SheafColors.separator, lineWidth: isSelected ? 3 : 0.5)
                        )
                        .shadow(color: SheafColors.pageShadow, radius: 2, x: 0, y: 1)

                    if isSelected {
                        Image(systemName: SheafSymbols.selected)
                            .font(.system(size: 18))
                            .foregroundStyle(SheafColors.accent)
                            .background(Circle().fill(Color.white))
                            .padding(6)
                    }
                }
                Text(mode.displayName)
                    .font(SheafTypography.footnote.weight(isSelected ? .semibold : .regular))
                    .foregroundStyle(SheafColors.labelPrimary)
            }
        }
        .buttonStyle(.plain)
    }
}

/// Draggable corner handle for the photo crop editor (`CropHandle`, `2:1576`).
public struct CropHandle: View {
    public var isActive: Bool

    public init(isActive: Bool = false) {
        self.isActive = isActive
    }

    public var body: some View {
        let diameter: CGFloat = isActive ? 20 : 14
        Circle()
            .fill(SheafColors.cropHandle)
            .frame(width: diameter, height: diameter)
            .overlay(Circle().strokeBorder(Color.white, lineWidth: 2))
            .shadow(color: isActive ? SheafColors.cropHandle.opacity(0.6) : .clear, radius: 8)
            .frame(width: 44, height: 44)
    }
}
#endif
