#if os(iOS)
import SwiftUI
import SheafUI

@main
struct SheafApp: App {
    var body: some Scene {
        WindowGroup {
            SheafRootView()
        }
    }
}
#endif
