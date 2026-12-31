#if os(iOS)
import SwiftUI
import UIKit
import VisionKit
import AVFoundation

/// Thin SwiftUI wrapper around Apple's `VNDocumentCameraViewController` (always batch mode).
public struct VisionKitScannerView: UIViewControllerRepresentable {
    public let onScanComplete: ([UIImage]) -> Void
    public let onCancel: () -> Void
    public let onError: (Error) -> Void

    public init(
        onScanComplete: @escaping ([UIImage]) -> Void,
        onCancel: @escaping () -> Void,
        onError: @escaping (Error) -> Void = { _ in }
    ) {
        self.onScanComplete = onScanComplete
        self.onCancel = onCancel
        self.onError = onError
    }

    public static var isSupported: Bool {
        VNDocumentCameraViewController.isSupported
    }

    public func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }

    public func makeUIViewController(context: Context) -> VNDocumentCameraViewController {
        let controller = VNDocumentCameraViewController()
        controller.delegate = context.coordinator
        return controller
    }

    public func updateUIViewController(_ uiViewController: VNDocumentCameraViewController, context: Context) {}

    public final class Coordinator: NSObject, VNDocumentCameraViewControllerDelegate {
        private let parent: VisionKitScannerView

        init(parent: VisionKitScannerView) {
            self.parent = parent
        }

        public func documentCameraViewController(
            _ controller: VNDocumentCameraViewController,
            didFinishWith scan: VNDocumentCameraScan
        ) {
            var images: [UIImage] = []
            images.reserveCapacity(scan.pageCount)
            for idx in 0..<scan.pageCount {
                images.append(scan.imageOfPage(at: idx))
            }
            parent.onScanComplete(images)
        }

        public func documentCameraViewControllerDidCancel(_ controller: VNDocumentCameraViewController) {
            parent.onCancel()
        }

        public func documentCameraViewController(
            _ controller: VNDocumentCameraViewController,
            didFailWithError error: Error
        ) {
            parent.onError(error)
        }
    }
}

/// First-time camera permission primer sheet (`01.3 Camera Permission Primer`).
@MainActor
public struct CameraPermissionPrimerSheet: View {
    public let onContinue: () -> Void
    public let onNotNow: () -> Void

    public init(onContinue: @escaping () -> Void, onNotNow: @escaping () -> Void) {
        self.onContinue = onContinue
        self.onNotNow = onNotNow
    }

    public var body: some View {
        VStack(spacing: SheafSpacing.md) {
            Spacer()
            Image(systemName: SheafSymbols.camera)
                .font(.system(size: 44))
                .foregroundStyle(SheafColors.accent)
            Text("Allow camera access")
                .font(SheafTypography.title3)
                .foregroundStyle(SheafColors.labelPrimary)
            Text("Sheaf uses the camera only to scan documents. Nothing leaves your iPhone unless you turn on Drive sync.")
                .font(SheafTypography.subheadline)
                .foregroundStyle(SheafColors.labelSecondary)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 300)
            Spacer()
            PrimaryButton(title: "Continue", action: onContinue)
            Button("Not Now", action: onNotNow)
                .font(SheafTypography.body)
                .foregroundStyle(SheafColors.accent)
                .padding(.bottom, SheafSpacing.xs)
        }
        .padding(SheafSpacing.lg)
        .presentationDetents([.medium])
        .presentationCornerRadius(SheafRadius.sheet)
    }
}

/// Camera denied fallback sheet (`01.4 Camera Permission Denied`).
@MainActor
public struct CameraPermissionDeniedSheet: View {
    public let onImportPhotos: () -> Void

    public init(onImportPhotos: @escaping () -> Void) {
        self.onImportPhotos = onImportPhotos
    }

    public var body: some View {
        VStack(spacing: SheafSpacing.md) {
            Spacer()
            EmptyState(
                systemImage: "camera.fill",
                title: "Camera access is off",
                message: "Turn it on in Settings to scan with the camera. You can still import from Photos."
            )
            Spacer()
            PrimaryButton(title: "Open Settings") {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            }
            SecondaryButton(title: "Import from Photos", action: onImportPhotos)
        }
        .padding(SheafSpacing.lg)
        .presentationDetents([.medium])
        .presentationCornerRadius(SheafRadius.sheet)
    }
}

public enum CameraAuthorization {
    public static var status: AVAuthorizationStatus {
        AVCaptureDevice.authorizationStatus(for: .video)
    }

    public static func requestAccess() async -> Bool {
        await AVCaptureDevice.requestAccess(for: .video)
    }
}
#endif
