#if os(iOS)
import SwiftUI
import SheafCore

/// Full-screen dark corner-drag crop editor (`06.3`, `06.4`, `06.5`, `07.9`).
@MainActor
public struct CropEditorView: View {
    @State private var pages: [CapturedPage]
    @State private var currentIndex: Int = 0
    @State private var activeCorner: Corner?
    @State private var noEdgesWarning = false

    public let onCancel: () -> Void
    public let onDone: ([CapturedPage]) -> Void

    private enum Corner {
        case topLeft, topRight, bottomRight, bottomLeft
    }

    public init(
        pages: [CapturedPage],
        onCancel: @escaping () -> Void,
        onDone: @escaping ([CapturedPage]) -> Void
    ) {
        self._pages = State(initialValue: pages)
        self.onCancel = onCancel
        self.onDone = onDone
    }

    private var isLastPage: Bool {
        currentIndex >= pages.count - 1
    }

    public var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()

                if pages.indices.contains(currentIndex) {
                    VStack(spacing: SheafSpacing.md) {
                        Spacer()

                        cropCanvas(for: currentIndex)
                            .padding(.horizontal, SheafSpacing.md)

                        if pages[currentIndex].source == .camera {
                            Text("Camera scans can be trimmed further")
                                .font(SheafTypography.footnote)
                                .foregroundStyle(Color.white.opacity(0.65))
                        }

                        if pages.count > 1 {
                            HStack(spacing: 6) {
                                ForEach(pages.indices, id: \.self) { idx in
                                    Circle()
                                        .fill(idx == currentIndex ? SheafColors.cropHandle : Color.white.opacity(0.35))
                                        .frame(width: 7, height: 7)
                                }
                            }
                        }

                        Spacer()

                        FloatingToolbar(
                            items: [
                                ToolbarActionItem(title: "Auto", systemImage: SheafSymbols.autoEnhance),
                                ToolbarActionItem(title: "Full Image", systemImage: SheafSymbols.fullImage),
                                ToolbarActionItem(title: "Rotate", systemImage: SheafSymbols.rotate),
                                ToolbarActionItem(title: "Reset", systemImage: SheafSymbols.restore),
                            ],
                            style: .thin
                        ) { item in
                            handleToolbar(item.title)
                        }
                        .padding(.bottom, SheafSpacing.lg)
                    }

                    if noEdgesWarning {
                        VStack {
                            ToastBanner(
                                message: "No edges found. Drag the corners to crop.",
                                tone: .warning
                            )
                            .padding(.top, SheafSpacing.md)
                            Spacer()
                        }
                    }
                }
            }
            .navigationTitle("Page \(currentIndex + 1) of \(max(1, pages.count))")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", action: onCancel)
                        .foregroundStyle(.white)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(isLastPage ? "Done" : "Next") {
                        applyCropToCurrent()
                        if isLastPage {
                            onDone(pages)
                        } else {
                            currentIndex += 1
                            noEdgesWarning = pages[currentIndex].quad.isFullImage
                        }
                    }
                    .fontWeight(.semibold)
                    .foregroundStyle(SheafColors.cropHandle)
                }
            }
        }
        .preferredColorScheme(.dark)
        .onAppear {
            if pages.indices.contains(currentIndex) {
                noEdgesWarning = pages[currentIndex].source == .gallery && pages[currentIndex].quad.isFullImage
            }
        }
    }

    private func cropCanvas(for index: Int) -> some View {
        let page = pages[index]
        return GeometryReader { geo in
            let imageSize = fittedImageSize(for: page.originalImage.size, in: geo.size)
            let origin = CGPoint(
                x: (geo.size.width - imageSize.width) / 2,
                y: (geo.size.height - imageSize.height) / 2
            )
            let rect = CGRect(origin: origin, size: imageSize)
            let quad = page.quad

            let tl = point(quad.topLeft, in: rect)
            let tr = point(quad.topRight, in: rect)
            let br = point(quad.bottomRight, in: rect)
            let bl = point(quad.bottomLeft, in: rect)

            ZStack {
                Image(uiImage: page.originalImage)
                    .resizable()
                    .scaledToFit()
                    .frame(width: imageSize.width, height: imageSize.height)
                    .position(x: rect.midX, y: rect.midY)

                Path { path in
                    path.move(to: tl)
                    path.addLine(to: tr)
                    path.addLine(to: br)
                    path.addLine(to: bl)
                    path.closeSubpath()
                }
                .stroke(SheafColors.cropHandle, lineWidth: 2)

                cornerHandle(.topLeft, at: tl, in: rect)
                cornerHandle(.topRight, at: tr, in: rect)
                cornerHandle(.bottomRight, at: br, in: rect)
                cornerHandle(.bottomLeft, at: bl, in: rect)
            }
        }
        .aspectRatio(3 / 4, contentMode: .fit)
    }

    private func cornerHandle(_ corner: Corner, at position: CGPoint, in rect: CGRect) -> some View {
        CropHandle(isActive: activeCorner == corner)
            .position(position)
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        activeCorner = corner
                        let nx = min(1, max(0, (value.location.x - rect.minX) / max(1, rect.width)))
                        let ny = min(1, max(0, (value.location.y - rect.minY) / max(1, rect.height)))
                        updateCorner(corner, to: CGPoint(x: nx, y: ny))
                    }
                    .onEnded { _ in
                        activeCorner = nil
                    }
            )
    }

    private func updateCorner(_ corner: Corner, to point: CGPoint) {
        switch corner {
        case .topLeft: pages[currentIndex].quad.topLeft = point
        case .topRight: pages[currentIndex].quad.topRight = point
        case .bottomRight: pages[currentIndex].quad.bottomRight = point
        case .bottomLeft: pages[currentIndex].quad.bottomLeft = point
        }
        noEdgesWarning = false
    }

    private func handleToolbar(_ title: String) {
        switch title {
        case "Auto":
            if let detected = ImageProcessingService.detectDocumentQuad(in: pages[currentIndex].originalImage) {
                pages[currentIndex].quad = detected
                noEdgesWarning = false
            } else {
                noEdgesWarning = true
            }
        case "Full Image":
            pages[currentIndex].quad = .fullImage
        case "Rotate":
            pages[currentIndex].originalImage = ImageProcessingService.rotate(pages[currentIndex].originalImage, degrees: 90)
            pages[currentIndex].quad = .fullImage
        case "Reset":
            pages[currentIndex].quad = .fullImage
            pages[currentIndex].rotationDegrees = 0
        default:
            break
        }
    }

    private func applyCropToCurrent() {
        let page = pages[currentIndex]
        let corrected = ImageProcessingService.perspectiveCorrect(page.originalImage, quad: page.quad)
        pages[currentIndex].croppedImage = ImageProcessingService.applyColorMode(page.colorMode, to: corrected)
    }

    private func point(_ normalized: CGPoint, in rect: CGRect) -> CGPoint {
        CGPoint(
            x: rect.minX + normalized.x * rect.width,
            y: rect.minY + normalized.y * rect.height
        )
    }

    private func fittedImageSize(for imageSize: CGSize, in bounds: CGSize) -> CGSize {
        guard imageSize.width > 0, imageSize.height > 0 else { return bounds }
        let scale = min(bounds.width / imageSize.width, bounds.height / imageSize.height)
        return CGSize(width: imageSize.width * scale, height: imageSize.height * scale)
    }
}
#endif
