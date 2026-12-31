#if os(iOS)
import SwiftUI
import SheafCore

/// Root container view placeholder replaced incrementally across Stages 3–7.
@MainActor
public struct SheafRootView: View {
    public let isUITesting: Bool

    public init(isUITesting: Bool = false) {
        self.isUITesting = isUITesting
    }

    public var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                Image(systemName: "doc.viewfinder")
                    .font(.system(size: 56))
                    .foregroundStyle(.secondary)
                    .accessibilityIdentifier("sheaf.root.icon")
                Text(SheafCoreInfo.appName)
                    .font(.largeTitle.bold())
                    .accessibilityIdentifier("sheaf.root.title")
                Text(isUITesting ? "UI Testing Mode Active" : "iOS 26 native setup ready.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .accessibilityIdentifier("sheaf.root.subtitle")
            }
            .padding(24)
        }
    }
}
#endif
