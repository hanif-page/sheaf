import Foundation

public enum ScanQuality: String, Codable, CaseIterable, Hashable, Sendable {
    case regular
    case high

    public var displayName: String {
        switch self {
        case .regular: "Regular"
        case .high: "High"
        }
    }

    public var targetDPI: Int {
        switch self {
        case .regular: 150
        case .high: 300
        }
    }

    public var jpegQuality: Double {
        switch self {
        case .regular: 0.6
        case .high: 0.9
        }
    }
}

public enum ColorMode: String, Codable, CaseIterable, Hashable, Sendable {
    case color
    case grayscale
    case blackAndWhite
    case autoEnhance

    public var displayName: String {
        switch self {
        case .color: "Color"
        case .grayscale: "Grayscale"
        case .blackAndWhite: "Black & White"
        case .autoEnhance: "Auto-enhance"
        }
    }

    public var shortLabel: String {
        switch self {
        case .color: "Color"
        case .grayscale: "Gray"
        case .blackAndWhite: "B&W"
        case .autoEnhance: "Auto"
        }
    }
}

public enum PageSource: String, Codable, Hashable, Sendable {
    case camera
    case gallery
    case importedPDF

    public var canFullRecrop: Bool { self == .gallery }
    public var canTrimCrop: Bool { self == .camera || self == .gallery }
    public var canChangeColorMode: Bool { self != .importedPDF }
}

public enum SortOption: String, Codable, CaseIterable, Hashable, Sendable {
    case date
    case name
    case size
}

public enum SortOrder: String, Codable, CaseIterable, Hashable, Sendable {
    case ascending
    case descending
}

public struct ScanSettings: Codable, Equatable, Sendable {
    public var pageSize: PageSize
    public var quality: ScanQuality
    public var colorMode: ColorMode

    public init(
        pageSize: PageSize = .a4,
        quality: ScanQuality = .regular,
        colorMode: ColorMode = .color
    ) {
        self.pageSize = pageSize
        self.quality = quality
        self.colorMode = colorMode
    }

    public var summary: String {
        "\(pageSize.displayName) · \(quality.displayName) · \(colorMode.displayName)"
    }
}

public struct PageItem: Codable, Equatable, Identifiable, Sendable {
    public let id: UUID
    public var source: PageSource
    public var rotationDegrees: Int
    public var colorMode: ColorMode

    public init(
        id: UUID = UUID(),
        source: PageSource,
        rotationDegrees: Int = 0,
        colorMode: ColorMode = .color
    ) {
        self.id = id
        self.source = source
        self.rotationDegrees = ((rotationDegrees % 360) + 360) % 360
        self.colorMode = colorMode
    }
}

public struct DocumentItem: Codable, Equatable, Hashable, Identifiable, Sendable {
    public let id: String
    public var title: String
    public var relativePath: String
    public var folderPath: String
    public var pageCount: Int
    public var byteSize: Int64
    public var modifiedAt: Date
    public var isImportedPDF: Bool

    public init(
        id: String? = nil,
        title: String,
        relativePath: String,
        folderPath: String = "",
        pageCount: Int = 0,
        byteSize: Int64 = 0,
        modifiedAt: Date = Date(),
        isImportedPDF: Bool = false
    ) {
        self.id = id ?? relativePath
        self.title = title
        self.relativePath = relativePath
        self.folderPath = folderPath
        self.pageCount = pageCount
        self.byteSize = byteSize
        self.modifiedAt = modifiedAt
        self.isImportedPDF = isImportedPDF
    }
}

public struct FolderItem: Codable, Equatable, Hashable, Identifiable, Sendable {
    public let id: String
    public var name: String
    public var relativePath: String
    public var itemCount: Int

    public init(
        id: String? = nil,
        name: String,
        relativePath: String,
        itemCount: Int = 0
    ) {
        self.id = id ?? relativePath
        self.name = name
        self.relativePath = relativePath
        self.itemCount = itemCount
    }
}
