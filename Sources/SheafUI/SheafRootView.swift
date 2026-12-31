#if os(iOS)
import SwiftUI
import SheafCore

/// Root container view — currently hosts the Stage 3 Design System preview.
/// Stage 4 replaces this with the real Launch / Welcome / Library navigation stack.
@MainActor
public struct SheafRootView: View {
    public let isUITesting: Bool

    public init(isUITesting: Bool = false) {
        self.isUITesting = isUITesting
    }

    public var body: some View {
        DesignSystemPreviewView()
    }
}
#endif
