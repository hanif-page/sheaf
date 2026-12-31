# SideStore Daily Handoff Guide (iPhone 11 · \$0 Apple Fee)

Once you're ready to use **Sheaf** daily on your **iPhone 11** without plugging into Ubuntu every 7 days:

> **Important rule:** Never sign Sheaf simultaneously with both `xtool` and `SideStore` on the same free Apple ID. Pick one at a time.

## 1. Download the Latest Unsigned `.ipa` from GitHub Actions
Trigger the **Build Unsigned IPA** job from GitHub Actions (`CI — Sheaf iOS` → **Run workflow**), or download from your release tag:
```bash
gh workflow run ci-ios-macos.yml
```
Copy `Sheaf-unsigned.ipa` to your iPhone (via Google Drive, AirDrop, or Files).

## 2. One-Time SideStore + LocalDevVPN Setup
1. Install **SideStore** and **LocalDevVPN** on your iPhone 11.
2. Generate your iPhone **pairing file** over USB from Ubuntu once and import it into SideStore.
   *(Your pairing with `idevicepair pair` is already working!)*
3. Sign in to SideStore with your Apple ID and install **`Sheaf-unsigned.ipa`** inside SideStore.
   - Slot usage: SideStore (1) + Sheaf (1) = **2 / 3 free slots**.

## 3. Autonomous Nightly Auto-Refresh (iOS Shortcuts)
1. Open **Shortcuts → Automation → Create Personal Automation**.
2. Trigger: **Time of Day** → **3:00 AM Daily** → **Run Immediately** (Ask Before Running = **OFF**).
3. Add actions:
   1. **Connect / Enable** `LocalDevVPN`
   2. SideStore → **Refresh All Apps** (turn off *Show When Run*)
   3. **Disconnect / Disable** `LocalDevVPN`

This refreshes Sheaf nightly on Wi-Fi with a 6-day safety margin before Apple's 7-day free certificate expires. Your Ubuntu laptop doesn't need to be on.
