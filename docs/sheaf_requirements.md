# Sheaf — Complete Requirements, Architecture & Free Local iOS Setup Specification

> **Purpose:** Single source of truth for **Sheaf**, consolidating every decision, technical justification, agreement, trade-off, the **complete FREE local iOS build & deployment plan (Ubuntu 24.04 → iPhone 11, \$0 Apple fee)**, and the full Q&A record from our discovery session.
>
> **Companion design prompt:** `docs/sheaf_figma_design_prompt.md`

---

## 1. Project Context & Core Agreements

| Item | Agreed Specification |
|---|---|
| **App Name** | **Sheaf** *(a bundle of papers — short, minimal, open-source friendly)* |
| **Goal** | Minimal, super-lightweight native iOS Document Scanner for personal daily use, released as an open-source project |
| **Target Device** | **iPhone 11** (`414 × 896 pt`, `@2x`, `828 × 1792 px`, 326 ppi Liquid Retina IPS LCD, `41.5 pt` screen corner radius, `48 pt` top safe area with `227 × 32 pt` notch, `34 pt` bottom safe area) |
| **Target OS** | **iOS 26+** *(iPhone 11 with A13 Bionic is officially supported by iOS 26 and Liquid Glass UI)* |
| **Development Machine** | **Ubuntu 24.04** laptop (no macOS / no Xcode GUI) |
| **Distribution Strategy** | **No App Store release** — personal sideloaded install on own iPhone, **\$0 cost** (no \$99/year Apple Developer Program) |
| **Chosen Free Approach** | **Option A:** Native Swift/SwiftUI iOS app built on Ubuntu 24.04 with **`xtool`** + installed for daily use via **Free Apple ID + SideStore + LocalDevVPN + daily Shortcuts auto-refresh** *(Option B: PWA was rejected because it cannot match native VisionKit scan quality or save PDFs automatically into the Files app)* |
| **Open-Source License** | **MIT** |
| **Source Code Hosting** | New **GitHub** repository for Sheaf *(pending GitHub connection; currently staged locally in `sheaf/docs/`)* |
| **Language & Appearance** | **English only**; follows iPhone **Light / Dark** system setting |
| **Signing Apple ID** | User's **main Apple ID** *(free account; see privacy note in Section 3.4)* |
| **Google Account Type** | **Personal Gmail account** *(avoids Google Workspace admin OAuth blocks)* |

---

## 2. Recommended Tech Stack & Justifications

### 2.1 Language, UI & Target
- **Swift 6 + SwiftUI (iOS 26+):** Pure native code using Apple's built-in frameworks produces the smallest possible binary (**~3–6 MB**), zero extra runtime overhead, native iOS 26 Liquid Glass aesthetics, and full offline stability.
- **Why NOT Flutter or React Native:** Both add 10–20 MB of runtime weight, their iOS document scanner plugins wrap Apple's VisionKit underneath anyway, and they still require macOS or cloud Mac runners to compile for iOS. Since this is iOS-only, native SwiftUI is strictly lighter and cleaner.

### 2.2 Feature-to-Framework Mapping

| Feature | Framework / Implementation | Justification |
|---|---|---|
| **Camera scanning (single & multi-page)** | **VisionKit** (`VNDocumentCameraViewController`) | Apple's built-in document scanner (same engine as Apple Notes): automatic edge detection, perspective correction, draggable corners, always batch mode, retake, zero external dependencies. |
| **Gallery import (single or multi-photo)** | **PhotosUI** (`PhotosPicker`, multi-select) | Native system picker; requires **no** full photo-library permission prompt. |
| **Gallery auto-crop & corner editing** | **Vision** (`VNDetectDocumentSegmentationRequest`) + **Core Image** (`CIPerspectiveCorrection`) + custom corner-drag UI | Brings automatic document edge detection and user-adjustable corner points to imported gallery photos. |
| **PDF generation & page sizing** | **PDFKit** + **`UIGraphicsPDFRenderer`** | Native, fast, zero dependencies. Supports A4 (`595 × 842 pt`), US Letter, US Legal, A5, A3, Custom `W × H`, and Original (matches image aspect ratio). |
| **Regular vs. High resolution pipeline** | Custom Core Image / UIImage downsampling & JPEG compression pipeline | **Regular (default):** ≈150 DPI, JPEG quality ~0.6 (small files). **High:** ≈300 DPI, JPEG quality ~0.9 (sharp printing/archiving). |
| **Settings & quick scan settings** | SwiftUI `Form` + `@AppStorage` | Zero-overhead persistence for defaults; per-scan overrides passed from a quick-settings sheet before capture. |
| **Direct saving to iPhone Files app** | `Info.plist`: `UIFileSharingEnabled = YES` + `LSSupportsOpeningDocumentsInPlace = YES` | Exposes the app's `Documents/` directory natively at **Files → On My iPhone → Sheaf**. In-app folders are real folders on disk. Requires **no paid Apple entitlement**, so it works on a free Apple ID. |
| **Rename & file operations** | `FileManager` (`moveItem`, `copyItem`, folder management) | Filesystem is the single source of truth — **no database** (Core Data / SQLite / SwiftData not needed). |
| **Drag-to-reorder pages** | SwiftUI `LazyVGrid` + `.draggable` / `.dropDestination` (or native list/grid reorder) + PDFKit page rewrite | Long-press lifts a page; neighboring pages shift automatically with animation; PDF is rewritten in the new order. |
| **Metadata & sync state** | Lightweight JSON sidecar/index + hidden originals directory (outside visible `Documents/` or hidden from Files) | Keeps the app lightweight while tracking Drive sync state, Recently Deleted metadata, and saved page images. |
| **Google Sign-In (optional)** | **`GoogleSignIn-iOS`** via SwiftPM *(only third-party dependency)* | Official SDK; stores OAuth tokens securely in iOS Keychain. |
| **Google Drive uploads & mirror sync** | Direct **Google Drive REST API v3** over **`URLSession`** (multipart & resumable uploads + background upload sessions) | Avoids pulling in Google's heavy generated API client library, keeping binary size minimal. |

### 2.3 Estimated Footprint
- **App size:** ~3–6 MB
- **Third-party dependencies:** **1** (`GoogleSignIn-iOS` and its transitive auth/session packages via SwiftPM)
- **Backend / Database / Tracking:** None

---

## 3. Complete FREE Local iOS Setup Plan (Ubuntu 24.04 + \$0 Apple Fee)

This section documents the **entire end-to-end free workflow** agreed upon for developing on **Ubuntu 24.04** and using Sheaf permanently on an **iPhone 11** without paying \$99/year to Apple.

### 3.1 Why Free Sideloading Has a 7-Day Limit (Apple Platform Rule)
- Every sideloaded iOS app must be signed with an Apple provisioning certificate.
- On a **Free Apple ID**:
  - Certificates expire after **7 days**.
  - Maximum **3 active sideloaded apps** per device.
  - Maximum **10 App IDs** registered per rolling 7-day window.
- When a certificate expires, the app icon stays on the iPhone but **will not launch** until re-signed.
- **Data safety:** Expiring or re-signing/reinstalling over the existing app **never deletes your scanned PDFs** (locally or on Google Drive). **Only manually deleting the app removes its local files.**

### 3.2 Ubuntu 24.04 Development Toolchain (`xtool`)

| Tool | Purpose |
|---|---|
| **Swift toolchain for Linux** (installed via `swiftly`) | Compiles Swift 6 code on Ubuntu 24.04 |
| **`xtool`** (`github.com/xtool-org/xtool`) | Cross-platform Xcode replacement: compiles a SwiftPM project against the iOS SDK, bundles the `.app`/`.ipa`, signs via Apple Developer Services, and deploys over USB |
| **iOS SDK** (extracted from `Xcode.xip` during `xtool setup`) | Provides Darwin/iOS headers & SDK modules needed to cross-compile for arm64 iOS |
| **`libimobiledevice-utils` & `usbmuxd`** | USB communication between Ubuntu 24.04 and the iPhone 11 (verify with `ideviceinfo`) |
| **VS Code + Swift extension** | Code editing, autocomplete, and symbol navigation via SourceKit-LSP & `.bsp/xtool.json` (Build Server Protocol) |
| **Git + GitHub** | Source control (and optional compliant cloud-build fallback) |

**Development Loop on Ubuntu 24.04:**
1. Initialize/manage project with `Package.swift` + `xtool.yml`.
2. Connect iPhone 11 over USB, tap **Trust** on iPhone, and enable **Developer Mode** (`Settings → Privacy & Security → Developer Mode`).
3. Run `xtool dev` to compile, sign with your Apple ID, and install directly onto the iPhone 11.
4. On first launch, trust the certificate in `Settings → General → VPN & Device Management → [your Apple ID] → Trust`.

**Known Development Trade-Offs (Disclosed & Accepted):**
- ⚠️ **Xcode SDK License:** Apple's Xcode license restricts running the Xcode SDK to Apple hardware. Using extracted SDK files on Linux for personal use is a licensing grey area.
- **No iOS Simulator / no SwiftUI Canvas previews on Linux:** Acceptable because VisionKit camera scanning cannot run in the Simulator anyway and must be tested on the physical iPhone 11.
- **Log-based debugging:** Primary debugging uses logs (`print` / `os.Logger`) rather than Xcode's visual breakpoint debugger.
- **Code-only UI:** No Storyboards or Interface Builder (handled cleanly by SwiftUI).
- **100% License-Compliant Fallback (if ever desired):** Write code on Ubuntu 24.04, push to GitHub, and build `.ipa` on **GitHub Actions macOS runners** (free on public repos; ~\$0.062/min on private repos after the free monthly allowance) or Codemagic, then install via `ideviceinstaller` or SideStore. Trade-off: ~5–10 min build cycle vs. seconds locally with `xtool`.

### 3.3 Free "Always-Usable" Daily Setup on iPhone 11 (SideStore + LocalDevVPN + Shortcuts)

To avoid plugging the iPhone into the Ubuntu laptop every 7 days, daily signing is handled **entirely on the iPhone itself** using **SideStore**.

#### Why LocalDevVPN Is Required (and What It Actually Does)
- iOS only permits a **trusted computer** (not an on-device app) to call the iOS developer installation service.
- During one-time setup, your Ubuntu laptop creates a **pairing file** and gives it to SideStore so SideStore holds a "trusted computer" credential.
- **LocalDevVPN** creates a **local loopback tunnel inside the iPhone**. SideStore's installation request routes through that local loop so iOS sees it arriving like an external trusted computer and approves the re-sign.
- **What LocalDevVPN is NOT:**
  - It does **not** route your internet traffic to any external server.
  - It is **not** a privacy/proxy VPN and does **not** change your IP/location.
  - It does **not** need to stay enabled while using Sheaf — it is only turned on for a few seconds during refresh, then turned off automatically.
- **Catch:** iOS allows only one active VPN at a time, so any regular/work VPN is briefly paused during the few seconds of refresh.

#### One-Time Handoff Setup (Requires Ubuntu Laptop Once Over USB)
1. **Build the release `.ipa`** for Sheaf on Ubuntu 24.04 using `xtool`.
2. **Stop signing Sheaf with `xtool`** once switching to daily use (see critical rule below).
3. Install **SideStore** and **LocalDevVPN** on the iPhone 11.
4. Pair the iPhone 11 with the Ubuntu laptop once over USB to generate and copy the **pairing file** into SideStore.
5. Sign in to SideStore with your Apple ID and install `Sheaf.ipa` inside SideStore.
   - **3-app slot budget:** SideStore (1) + Sheaf (1) = 2 of 3 free slots used (1 slot still spare).
6. **Configure Autonomous Nightly Auto-Refresh (iOS Shortcuts):**
   - Open the built-in **Shortcuts** app → **Automation** → **Create Personal Automation**.
   - Trigger: **Time of Day** — e.g., **3:00 AM Daily** (set **Run Immediately** / turn **Ask Before Running** OFF).
   - Actions:
     1. Connect / enable **LocalDevVPN**.
     2. Run SideStore **"Refresh All Apps"** action (with "Show When Run" disabled).
     3. Disconnect / disable **LocalDevVPN**.
   - Running **daily** provides a **6-day safety margin** before the 7-day certificate expires, and running at 3:00 AM avoids interrupting active use (refreshing restarts the app).

#### Daily Operation After Setup
- **Ubuntu laptop does NOT need to be on, awake, or nearby.**
- The iPhone 11 only needs an **internet connection (Wi-Fi recommended)** when the nightly Shortcut runs so SideStore can contact Apple's signing servers.
- While the certificate is valid, Sheaf runs with **full native stability, performance, battery life, and offline functionality** identical to an App Store app.
- **Installing future updates to Sheaf:** Build the new `.ipa` on Ubuntu 24.04, copy it to the iPhone (e.g., via Google Drive), and open/install it in SideStore — no USB cable required.

### 3.4 Operational Rules, Caveats & Gotchas (Agreed)
1. **Never mix `xtool` and `SideStore` signing simultaneously** with the same free Apple ID. Signing from both tools can revoke the other tool's certificate and break installed apps. Use `xtool dev` during active development, and switch exclusively to SideStore for daily personal use.
2. **Bundle ID rewriting & Google Sign-In:** SideStore appends/modifies the Bundle ID for free Apple IDs. The iOS OAuth Client ID and reversed URL scheme in Google Cloud Console **must match the final SideStore-signed Bundle ID**, otherwise Google Sign-In will fail.
3. **Apple ID privacy note:** SideStore authenticates with Apple via a community-hosted Anisette server. A secondary Apple ID was recommended; the user explicitly chose to use their **main Apple ID** (can be switched to a secondary ID later if desired).
4. **iOS update caution:** Major/point iOS updates occasionally break SideStore refresh for a few days until SideStore pushes a fix. Hold off on iOS updates for a few days until compatibility is confirmed.
5. **Recovery if refresh fails for >7 days:** Sheaf won't open until you reconnect to the Ubuntu laptop and re-pair/refresh (~5 minutes). **All scanned PDFs stay safe** as long as you do not delete the app.

---

## 4. Functional Requirements

### 4.1 Home Screen & File Organization
- **First screen on launch:** List of scanned PDFs with a prominent floating **Scan** button.
- **Organization:** Flat list by default, with ability to **create folders inside the app** (in-app folders map 1:1 to real subfolders inside `Files → On My iPhone → Sheaf`).
- **Row metadata:** Page thumbnail, file name, **file size**, **page count**, date/time, and Google Drive sync status badge (when Drive sync is enabled).
- **Search:** Search documents by **file name only** (no OCR, keeping the app lightweight).
- **Sort:** Sort by **date**, **name**, or **size** (ascending/descending).
- **External PDF support:** Any PDF manually placed into the `Sheaf` folder via the iPhone **Files** app appears in Sheaf and supports viewing, renaming, page reordering, rotating, deleting, duplicating, merging, and splitting *(no re-crop or color-mode change since there is no original source image)*.
- **Deletion:** Deleting a document moves it to a **Recently Deleted** bin that auto-empties after **30 days** (with Restore and Delete Forever options).
- **Home Screen Quick Action:** Long-pressing the Sheaf app icon offers **"Scan Now"**.

### 4.2 Capturing & Scan Inputs
Tapping **Scan** presents three sources:
1. **Camera:** Apple **VisionKit** (`VNDocumentCameraViewController`), **always in batch mode** (keep capturing pages until tapping Done), automatic edge detection with user-adjustable corner points.
2. **Gallery (Photos):** Multi-select `PhotosPicker` (single or multiple photos) → automatic document edge detection via Vision + interactive corner-point adjustment UI.
3. **Import PDF:** Import an existing PDF from the iPhone **Files** app.

**Quick Scan Settings (per-scan override):**
- Exposes **Page Size** and **Scan Quality (Regular / High)** for that scan session only (with an option to save as defaults).
- **Placement note:** Because Apple's VisionKit camera UI cannot be customized, the quick-settings sheet is shown **right before** the camera opens (and is also accessible on the Review screen).

**Review Screen (before first save):**
- Displays captured/imported page thumbnails in a grid before saving.
- Allows **hold-and-drag reorder**, crop, rotate, color mode per page, delete page, add more pages, inline rename, and change page size/quality, then tap **Save**.

### 4.3 PDF Output & Naming
| Setting | Supported Options | Default |
|---|---|---|
| **Page Size** | `A4`, `US Letter`, `US Legal`, `A5`, `A3`, `Custom width × height` (mm/in), `Original` (page matches image dimensions/aspect ratio) | **A4** (`595 × 842 pt`) |
| **Image Placement** | Fit inside page with small margins, preserving proportions | Fixed behavior |
| **Scan Quality** | **Regular** (≈150 DPI, smaller files) · **High** (≈300 DPI, sharp for printing/archiving) | **Regular** |
| **Color Mode** | `Color`, `Grayscale`, `Black & White` (sharp text, smallest file), `Auto-enhance` (brighter, cleaner document look) | **Color** |
| **Default File Name** | `Scan YYYY-MM-DD HH.mm` (e.g., `Scan 2026-12-23 10.30`) — always editable during review or anytime later | Date + time |
| **Save Destination** | **Files → On My iPhone → Sheaf** (and matching subfolders) | Local Files app |

### 4.4 Document Viewing & Editing
- **Rename** saved file name (with validation for empty/duplicate/invalid characters).
- **Hold and drag to reorder pages:** Long-press a page tile and drag it into a new position; other pages automatically shift/reflow to make space; PDF is saved in the new order.
- **Rotate** individual page (90° increments).
- **Delete** individual page(s) (must retain at least 1 page).
- **Add more pages** to an existing PDF (from Camera, Gallery, or another PDF).
- **Re-crop / re-adjust corners** of a page later *(see VisionKit trade-off in Section 6)*.
- **Change color mode per page** (or apply to all pages).
- **Duplicate** a document.
- **Merge** two or more PDFs into a new PDF (with document ordering).
- **Split** a PDF into multiple files based on selected pages, every page, or page ranges.
- **Share / AirDrop / Print** directly from the app via native iOS sheets.

### 4.5 Original Page Storage (Hidden Folder)
- Originals are kept in a **hidden folder** (not cluttering the user-visible `Files → On My iPhone → Sheaf` PDF list) so color mode changes, rotations, quality switches (`Regular ↔ High`), and gallery re-crops can be performed later without generational quality loss.

### 4.6 Optional Google Drive Sync
- **Off by default;** controlled via a dedicated toggle in Settings with Google Sign-In (`GoogleSignIn-iOS`).
- **Account:** Personal Gmail account.
- **OAuth Scope:** `https://www.googleapis.com/auth/drive.file` (**non-sensitive scope** — Sheaf can only see/manage files it creates; requires no Google app verification).
- **Critical Google Cloud Console Configuration:**
  - OAuth Consent Screen publishing status **MUST be set to "In production"** (NOT "Testing").
  - In "Testing" mode, Google expires refresh tokens after **7 days**, causing Drive sync to silently fail every week. With only the non-sensitive `drive.file` scope, moving to "In production" does not require verification review.
- **Target Drive Folder:** App creates a folder in `My Drive`; user can **customize/rename this folder in Settings**.
- **Subfolders:** In-app folders are mirrored as **matching subfolders** inside the Drive folder.
- **Sync Behavior (One-way Safe Mirror):**
  - New PDFs, file renames, folder moves, and page edits **update on Google Drive**.
  - **Deleting a file or folder on the iPhone NEVER deletes it on Google Drive.**
- **Cellular Data Control:** Dedicated toggle in Settings, **default = Wi-Fi + Cellular**.
- **Execution Model:** Uploads immediately after saving/editing + automatic retry queue on app launch/foreground + background `URLSession` transfers (iOS does not allow third-party always-on background folder-sync daemons).

### 4.7 Settings Screen
- Default Page Size (including Custom `W × H` with unit toggle)
- Default Scan Quality (`Regular` / `High`)
- Default Color Mode (`Color` / `Grayscale` / `Black & White` / `Auto-enhance`)
- Google Drive Sync: On/Off toggle, connected account details, customizable Drive folder name, Use Cellular Data toggle, Sync Status & "Sync Now", Disconnect account
- Storage: Files location info, Recently Deleted shortcut, Space Used
- About: App version, GitHub source code link, Open-Source Licenses, MIT License

---

## 5. Explicitly Out of Scope (v1)
- OCR / Searchable PDF text extraction
- Full-text search inside PDFs
- Face ID / biometric app lock
- Password-protecting individual PDFs
- Two-way Google Drive sync (Drive → iPhone changes)
- Camera auto-capture on/off toggle in quick settings
- Multi-language localization (English only)

---

## 6. Key Technical Trade-Offs & Implications (Agreed)

> [!IMPORTANT]
> **Consequences of Choosing Apple's Built-In VisionKit Scanner (`VNDocumentCameraViewController`):**
> 1. **Camera pages cannot be "uncropped" later:** VisionKit only returns the **already-cropped** scan image—not the full uncropped camera frame. Therefore, "Re-crop later" on camera-scanned pages can only **trim further inward**, not restore edges cut off during capture.
> 2. **Camera pages keep full-resolution cropped copies** in the hidden folder, so later **color-mode changes, rotations, page-size changes, and Regular → High re-renders** remain lossless.
> 3. **Gallery-imported photos keep the full original photo** in the hidden folder, so **full re-cropping (including expanding corners back out)** works anytime on gallery pages.
> 4. **External PDFs dropped into Files** have no source image, so **re-crop and color-mode changes are disabled** for them (reorder, rotate, delete, rename, duplicate, merge, split all work).
> 5. **Quick-settings sheet placement:** Because VisionKit's camera screen cannot be modified by third-party code, the per-scan quick-settings sheet (Page Size + Quality) appears **immediately before** the camera opens and is also accessible on the Review screen.

---

## 7. Complete Discovery Q&A Record (All 5 Rounds — Verbatim)

### Round 1 — Core App Setup & Defaults
1. **Q:** Which iPhone model and iOS version do you have? (This sets the minimum iOS version the app targets.)
   - **A:** `iOS 26.x (latest)` *(Device model later confirmed as **iPhone 11**)*
2. **Q:** What should the app be called? (Shown under the icon and as the folder name in the Files app.)
   - **A:** `give me a good unique idea. This setup will be for open source setup.`
3. **Q:** When you open the app, what should you see first?
   - **A:** `(Recommended) List of my scanned PDFs with a big Scan button`
4. **Q:** How should new scans be named by default (you can always rename later)?
   - **A:** `(Recommended) 'Scan 2026-12-23 10.30' (date + time)`
5. **Q:** Which page sizes should be available? (A4 is the default.)
   - **A:** `A4, US Letter, US Legal, A5, A3, Custom width × height, 'Original': page matches the photo's shape, no fixed size`
6. **Q:** How should the scanned image be placed on the page?
   - **A:** `it’s scanned automatically, but the user Could adjust the position of the edge point` *(clarified edge adjustment; page placement answered in Round 2 Q2)*
7. **Q:** Which color modes do you want? (Pick all you want available.)
   - **A:** `Color, Grayscale, Black & White (sharp text, smallest file), Auto-enhance (brighter, cleaner document look)`
8. **Q:** Which default color mode should be used?
   - **A:** `Color`

### Round 2 — Naming, Editing, Folders & Google Drive Behavior
1. **Q:** App name ideas (open-source friendly, short, unusual). Which one do you like? You can also type your own.
   - **A:** `Sheaf: a bundle of papers. Short, minimal, memorable`
2. **Q:** After edges are detected (and adjusted by you), how should the cropped document sit on the A4/Letter page?
   - **A:** `(Recommended) Fit inside the page with small margins, keep proportions`
3. **Q:** Which page/document editing features do you want (besides rename and drag-to-reorder)?
   - **A:** `Rotate a page, Delete a page, Add more pages to an existing PDF (scan or gallery), Re-crop / re-adjust corners of an existing page later, Change color mode per page, Duplicate a document, Merge two PDFs, Split the File, Into Multiple File, based on the splitted pages`
4. **Q:** How should documents be organized?
   - **A:** `(Recommended) Flat list, but I can create folders inside the app`
5. **Q:** Google Drive sync: what should happen?
   - **A:** `(Recommended) Mirror: new files, renames, page edits update Drive; deletes do NOT delete on Drive`
6. **Q:** Which Google Drive folder should files go to?
   - **A:** `(Recommended) App creates a folder in My Drive; I can set its name in Settings`
7. **Q:** Should Drive sync use cellular data?
   - **A:** `(Recommended) Toggle in Settings, default Wi-Fi + cellular`
8. **Q:** What should 'Regular' vs 'High resolution' mean?
   - **A:** `(Recommended) Regular ≈150 DPI (small files), High ≈300 DPI (sharp, for printing/archiving)`

### Round 3 — Storage, Extra Features, Licensing & Accounts
1. **Q:** To re-crop or change a page's color mode later, the app must keep the original photo of each page. Keep them?
   - **A:** `(Recommended) Yes: keep originals in a hidden folder (re-crop works, uses more storage)`
2. **Q:** Should in-app folders be mirrored as subfolders on Google Drive?
   - **A:** `(Recommended) Yes: in-app folders become matching subfolders on Drive`
3. **Q:** Which extra features do you want?
   - **A:** `Search documents by name (and by text if OCR is on), Share / AirDrop / Print from the app, Home screen quick action 'Scan now', Sort list by date / name / size, Show file size and page count`
4. **Q:** App language?
   - **A:** `English only`
5. **Q:** Appearance?
   - **A:** `(Recommended) Follow the iPhone's light/dark setting`
6. **Q:** Open-source license?
   - **A:** `(Recommended) MIT`
7. **Q:** Which kind of Google account will you sync with? (Workspace admins can block personal OAuth apps.)
   - **A:** `Personal Gmail account`
8. **Q:** Apple ID for signing with xtool / SideStore?
   - **A:** `I'll use my main Apple ID`

### Round 4 — Search, Quick Settings, Review Flow, External PDFs & Repo
1. **Q:** You picked search 'by name (and by text if OCR is on)' but didn't pick searchable PDF/OCR. Which do you want?
   - **A:** `Name only (keep the app lighter)`
2. **Q:** Which options should the quick-settings button on the scan screen show (for that scan only)?
   - **A:** `Page size, Scan quality (Regular / High)`
3. **Q:** After capturing pages, what happens before saving?
   - **A:** `(Recommended) Review screen: see thumbnails, reorder, crop, rotate, delete, then tap Save`
4. **Q:** If you put other PDFs into the Sheaf folder through the Files app, should Sheaf show and edit them?
   - **A:** `(Recommended) Yes: show them in the list and allow reorder/rename/rotate/delete/merge/split (no re-crop, since there's no original photo)`
5. **Q:** Deleting a document:
   - **A:** `(Recommended) 'Recently Deleted' bin, auto-empties after 30 days`
6. **Q:** Where should the source code live?
   - **A:** `(Recommended) Create a new GitHub repo for Sheaf when we start (I'll connect GitHub)`

### Round 5 — Scanner Engine & Capture Inputs
1. **Q:** Important technical trade-off: Apple's ready-made scanner (VisionKit, the one in Notes) does NOT give back the original uncropped photo, so the 're-crop later' feature you asked for is impossible with it. Which scanner engine?
   - **A:** `Apple's built-in VisionKit scanner (less code, but re-cropping saved pages later is NOT possible)`
2. **Q:** Camera capture mode:
   - **A:** `Always batch mode: keep capturing until I tap Done`
3. **Q:** What should the Scan button offer?
   - **A:** `(Recommended) Show both: Camera, Gallery (multi-select), Import PDF from Files`

### Post-Discovery Clarifications
- **Target phone confirmed:** **iPhone 11** (`414 × 896 pt`, `@2x`, notched display) — Figma design prompt updated accordingly.
- **Documentation layout:** All generated specs live in `sheaf/docs/` (`sheaf_requirements.md`, `sheaf_figma_design_prompt.md`).

---

## 8. Open Prerequisites Before Implementation Begins
1. **GitHub repository:** Connect GitHub (or create a repo on GitHub) so `sheaf/` can be pushed and cloned onto the Ubuntu 24.04 laptop.
2. **Ubuntu 24.04 toolchain setup:** Install Swift (`swiftly`), `xtool`, `libimobiledevice-utils`, `usbmuxd`, and run `xtool setup` with the iOS SDK (`Xcode.xip`).
3. **Google Cloud Console OAuth setup (when building Drive sync):** Create a personal GCP project, enable Google Drive API, configure OAuth Consent Screen with `drive.file` scope, publish status set to **"In production"**, and create an iOS OAuth Client ID matching the final signed Bundle ID.
4. **SideStore one-time setup (when transitioning from dev to daily use):** Install SideStore + LocalDevVPN, create pairing file via USB from Ubuntu, install `Sheaf.ipa` via SideStore, and configure the nightly iOS Shortcuts refresh automation.
