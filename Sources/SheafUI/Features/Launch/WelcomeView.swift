#if os(iOS)
import SwiftUI

/// First-launch welcome screen (`01.2 Welcome`). No account, no paywall.
@MainActor
public struct WelcomeView: View {
    public let onGetStarted: () -> Void

    public init(onGetStarted: @escaping () -> Void) {
        self.onGetStarted = onGetStarted
    }

    public var body: some View {
        VStack(spacing: SheafSpacing.xl) {
            Spacer()

            VStack(spacing: SheafSpacing.sm) {
                Image(systemName: SheafSymbols.scan)
                    .font(.system(size: 64, weight: .light))
                    .foregroundStyle(SheafColors.accent)
                    .frame(width: 88, height: 88)
                    .background(SheafColors.accentSoft, in: RoundedRectangle(cornerRadius: 22, style: .continuous))

                Text("Sheaf")
                    .font(SheafTypography.largeTitle)
                    .foregroundStyle(SheafColors.labelPrimary)
                    .accessibilityIdentifier("sheaf.welcome.title")

                Text("Scan paper into tidy PDFs. Saved right in your Files app.")
                    .font(SheafTypography.body)
                    .foregroundStyle(SheafColors.labelSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, SheafSpacing.md)
            }

            VStack(alignment: .leading, spacing: SheafSpacing.md) {
                featureRow(
                    symbol: SheafSymbols.scan,
                    text: "Scan with your camera or photos"
                )
                featureRow(
                    symbol: SheafSymbols.folder,
                    text: "Saved in Files → On My iPhone → Sheaf"
                )
                featureRow(
                    symbol: SheafSymbols.cloudSynced,
                    text: "Optional Google Drive sync"
                )
            }
            .padding(.horizontal, SheafSpacing.lg)

            Spacer()

            PrimaryButton(title: "Get Started", action: onGetStarted)
                .padding(.horizontal, SheafSpacing.md)
                .padding(.bottom, SheafSpacing.lg)
                .accessibilityIdentifier("sheaf.welcome.getStarted")
        }
        .background(SheafColors.bgPrimary.ignoresSafeArea())
    }

    private func featureRow(symbol: String, text: String) -> some View {
        HStack(spacing: SheafSpacing.md) {
            Image(systemName: symbol)
                .font(.system(size: 20))
                .foregroundStyle(SheafColors.accent)
                .frame(width: 32)
            Text(text)
                .font(SheafTypography.subheadline)
                .foregroundStyle(SheafColors.labelPrimary)
            Spacer()
        }
    }
}
#endif
