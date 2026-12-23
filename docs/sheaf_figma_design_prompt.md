# Sheaf: Complete Figma Design Prompt (iPhone 11 · iOS 26)

> **How to use:** paste this whole file into your Figma Agent. If it has a length limit, paste it in order, one **PART** at a time (PART 0 + 1 first, then 2, 3, 4, 5). Every part refers back to the tokens and components defined earlier.

---

## PART 0: Brief & Global Rules

You are designing **Sheaf**, a minimal, super-lightweight native **iPhone document scanner** for **iPhone 11 running iOS 26**. It scans paper documents (with the camera, or from photos in the gallery) into PDFs. The PDFs are saved straight into the iPhone **Files** app, with optional Google Drive mirror sync. It's open source (MIT). The name means "a bundle of papers".

**Design principles**
1. **Calm and minimal:** one accent color, plenty of white space, no decoration. The documents are the visual content.
2. **Native iOS 26:** follow Apple's Human Interface Guidelines and the iOS 26 **Liquid Glass** style: floating translucent glass toolbars and buttons, large titles, standard sheets, alerts and context menus. Nothing should feel like a web app.
3. **Scanning is one tap away:** the Scan button is always visible on the library screens.
4. **Direct manipulation:** long-press and drag pages to reorder them, swipe rows, drag corner handles.
5. **Accessible:** WCAG AA contrast, touch targets at least 44×44 pt, sensible Dynamic Type sizes, and SF Symbols with labels where the meaning isn't obvious.

**Global rules for the Figma file**
- Frame size: **iPhone 11, 414 × 896 pt** (`@2x` scale, `828 × 1792 px`, 326 ppi Liquid Retina IPS LCD, screen corner radius **41.5 pt**). Safe area: top **48 pt** (status bar + **227 × 32 pt notch** — no Dynamic Island), bottom **34 pt** (home indicator), left/right **0 pt**.
- Use **Auto Layout** for everything, and **Figma Variables** with two modes: **Light** and **Dark**. Build every screen in Light, then duplicate the key screens in Dark (listed in PART 3). Note: keep `@2x` pixel-snapped dimensions (`0.5 pt` = 1 physical px hairlines; avoid odd `.33`/`.67` subpixels).
- Font: **SF Pro** (Text / Display / Rounded where noted). Icons: **SF Symbols** (names given below; use a matching outline icon if SF Symbols isn't available).
- Spacing uses a **4-pt grid**. Screen side margins are **16 pt**.
- Frame names follow `[ID] Screen / State`, e.g. `03.2 Library / Populated`.
- All sample data is realistic (listed in PART 3.0). Never use lorem ipsum.
- Every interactive element must be a **component instance**, so the prototype links work.

**Figma file pages (create in this order)**
1. `00 Cover`: app name, icon, one-line description, version "Design v1.0, Dec 2026".
2. `01 Foundations`: colors, type, spacing, radii, elevation and glass materials, icons.
3. `02 Components`: all components with variants.
4. `03 Screens: Light`: every screen and state, grouped in sections by flow.
5. `04 Screens: Dark`: dark versions of the key screens.
6. `05 System UI References`: iOS screens Sheaf doesn't design but launches (camera scanner, photo picker, share sheet, Google sign-in, Files app). Mark these with a grey "SYSTEM UI · reference only" tag.
7. `06 Prototype`: the flows wired together, with flow starting points.

---

## PART 1: Foundations (Design Tokens)

### 1.1 Color variables (collection `Sheaf/Color`, modes Light / Dark)

| Token | Light | Dark | Use |
|---|---|---|---|
| `bg/primary` | `#FFFFFF` | `#000000` | Screen background |
| `bg/secondary` | `#F2F2F7` | `#1C1C1E` | Grouped background (Settings), sheet background |
| `bg/tertiary` | `#FFFFFF` | `#2C2C2E` | Cards / cells on a grouped background |
| `bg/canvas` | `#ECEAE6` | `#121212` | Area behind PDF pages (warm paper-grey) |
| `fill/quaternary` | `#7474801A` | `#7676802E` | Search field, chips, segmented-control track |
| `label/primary` | `#000000` | `#FFFFFF` | Main text |
| `label/secondary` | `#3C3C4399` | `#EBEBF599` | Metadata (size, pages, date) |
| `label/tertiary` | `#3C3C434D` | `#EBEBF54D` | Placeholders, disabled |
| `separator` | `#3C3C4349` | `#54545899` | Hairlines, 0.5 pt |
| `accent/default` | `#A0661A` | `#E0A84A` | **"Wheat"**, the Sheaf brand accent: tint, primary buttons, selection |
| `accent/on` | `#FFFFFF` | `#1A1205` | Text/icons on an accent fill |
| `accent/soft` | `#A0661A1F` | `#E0A84A29` | Selected-cell tint, highlight of a newly saved row |
| `status/success` | `#248A3D` | `#30D158` | Synced |
| `status/warning` | `#C93400` | `#FF9F0A` | Pending / offline |
| `status/danger` | `#D70015` | `#FF453A` | Delete, errors |
| `status/info` | `#0040DD` | `#409CFF` | Uploading |
| `page/paper` | `#FFFFFF` | `#FFFFFF` | Document thumbnails stay white in both modes |
| `page/shadow` | `#0000001F` | `#00000066` | Thumbnail shadow |
| `scrim` | `#00000066` | `#00000099` | Behind sheets and alerts |
| `crop/handle` | `#E0A84A` | `#E0A84A` | Crop corner handles + edge lines (both modes) |
| `crop/mask` | `#00000080` | `#000000A6` | Darkened area outside the crop |

### 1.2 Glass materials (iOS 26 Liquid Glass)
Create these as **effect + fill styles**:
- `glass/regular`: background blur 30, fill `bg/primary` at 55% opacity, inner 0.5 pt white stroke at 40% (Light) / 15% (Dark), shadow `0 8 24 #00000014`. Used for floating toolbars, nav bar buttons, and the floating Scan button container.
- `glass/tinted`: like `glass/regular`, but the fill is `accent/default` at 85%. Used for the **primary floating Scan button**.
- `glass/thin`: blur 20, 35% fill. Used for overlays on the camera and photos (crop screen toolbar).

### 1.3 Typography (text styles `Sheaf/Type`, SF Pro, iOS default Large size)
| Style | Size / Line | Weight |
|---|---|---|
| Large Title | 34 / 41 | Bold |
| Title 1 | 28 / 34 | Bold |
| Title 2 | 22 / 28 | Bold |
| Title 3 | 20 / 25 | Semibold |
| Headline | 17 / 22 | Semibold |
| Body | 17 / 22 | Regular |
| Callout | 16 / 21 | Regular |
| Subheadline | 15 / 20 | Regular |
| Footnote | 13 / 18 | Regular |
| Caption 1 | 12 / 16 | Regular |
| Caption 2 | 11 / 13 | Medium |
| Mono Caption | 12 / 16 | SF Mono Regular (page numbers, file sizes in pickers) |

### 1.4 Spacing, radius, elevation
- Spacing tokens: `4, 8, 12, 16, 20, 24, 32, 40`.
- Radius tokens: `xs 6` (thumbnail corners), `sm 10` (chips, small buttons), `md 14` (cards, text fields), `lg 22` (sheets' inner cards), `xl 28` (floating toolbar capsule), `full 999` (pills, round buttons). Sheets use a concentric iOS 26 corner radius of **38** (matching iPhone 11's `41.5 pt` display corners).
- Elevation: `e1` = page thumbnail shadow `0 1 3 page/shadow`. `e2` = lifted page while dragging: `0 12 32 #00000033`, scale 1.06. `e3` = floating glass bars (see glass styles).

### 1.5 Iconography (SF Symbols, Regular weight, size 17–22)
`doc.viewfinder` (scan), `camera`, `photo.on.rectangle.angled` (gallery), `doc.badge.plus` (import PDF), `folder`, `folder.badge.plus`, `magnifyingglass`, `arrow.up.arrow.down` (sort), `ellipsis.circle` (more), `checkmark.circle.fill` (selected), `circle` (unselected), `square.and.arrow.up` (share), `printer`, `pencil` (rename), `plus.square.on.square` (duplicate), `arrow.triangle.merge` (merge), `scissors` (split), `folder.badge.gearshape` → use `folder` + arrow for "Move", `trash`, `arrow.uturn.backward` (restore/undo), `rotate.right`, `crop`, `circle.lefthalf.filled` (color mode), `square.grid.2x2` (pages), `gearshape` (settings), `icloud.and.arrow.up` (uploading), `checkmark.icloud` (synced), `exclamationmark.icloud` (failed), `icloud.slash` (offline / sync off), `clock.arrow.circlepath` (pending), `wifi`, `antenna.radiowaves.left.and.right` (cellular), `xmark`, `chevron.right`, `chevron.left`, `line.3.horizontal` (drag handle), `wand.and.stars` (auto-enhance).

### 1.6 App icon
Create a 1024 × 1024 iOS app icon in three variants: **Default (light), Dark, and Tinted (monochrome)**, as iOS 26 requires.
- Concept: **three stacked, slightly fanned paper sheets** (a "sheaf"), with the top sheet showing a single folded corner. Above it, a thin wheat-colored scan line crosses the sheets horizontally.
- Light: warm off-white background `#F7F3EC`, sheets white with soft shadows, scan line `#A0661A`.
- Dark: background `#15110B`, sheets `#2A241A`, scan line `#E0A84A`.
- Minimal, flat with subtle depth, no text. Also show it at 60 pt and 120 pt on an iPhone 11 home-screen mockup.

---

## PART 2: Components (page `02 Components`)

Build each item as a component set with the listed **variants** and **properties**.

1. **StatusBar**: iPhone 11 notched status bar (**48 pt** tall, centered **227 × 32 pt** notch; no Dynamic Island). Time "9:41" centered in the left ear, signal / Wi-Fi / battery in the right ear. Variants: `Light/Dark`, `OnCamera` (white text on black).
2. **HomeIndicator**: Light / Dark (34 pt bottom safe-area container, 134 × 5 pt pill).
3. **NavBar**
   - `Type`: LargeTitle | Inline | Transparent (over camera/PDF).
   - Slots: leading glass button (optional), title, trailing glass buttons (0–3).
   - LargeTitle has an optional embedded **SearchField** below the title.
   - iOS 26 style: no solid bar. Buttons sit in **round 44 pt glass circles** (`glass/regular`), or a glass capsule when several are grouped.
4. **GlassIconButton**: 44 × 44 circle, `glass/regular`. States: Default, Pressed (scale 0.94), Disabled (40% opacity). Prop: icon.
5. **SearchField**: height 36, radius `sm`, fill `fill/quaternary`, magnifyingglass icon, placeholder "Search". States: Idle, Focused (with "Cancel" text button to the right), Typing (clear ✕ button).
6. **ScanFAB** (floating Scan button): glass capsule 64 high, `glass/tinted`, icon `doc.viewfinder` + label "Scan" (Headline, `accent/on`), centered at the bottom 24 pt above the home indicator. States: Default, Pressed, Hidden (slides down, used in select mode).
7. **DocumentRow** (library list cell, height 84)
   - Left: **Thumbnail** 52 × 68 (first page, white paper, radius `xs`, `e1` shadow).
   - Middle: title (Headline, 1 line, truncates in the middle) + metadata line (Footnote, `label/secondary`): "3 pages · 1.2 MB · Today 10:30".
   - Right: **SyncBadge** (optional) + chevron hidden (iOS 26 rows don't show a chevron in this list).
   - Variants `State`: Default | Pressed | Selected (select mode: leading checkmark.circle.fill in accent, row tinted `accent/soft`) | Unselected-in-select-mode (leading empty circle) | NewlySaved (background `accent/soft`, fading out) | Swiped-Left (reveals **Delete** red 74 pt and **Move** grey 74 pt actions) | Swiped-Right (reveals **Share** in accent).
   - `Sync`: None | Synced | Uploading (with circular progress) | Pending | Failed | Off.
   - `Source`: Scanned | Imported (small "PDF" Caption 2 tag after the title for external PDFs).
8. **FolderRow** (height 60): `folder` icon in accent, folder name (Body), item count (Subheadline secondary) right-aligned + chevron.right. States: Default, Pressed, Selected, Swiped-Left (Rename, Delete).
9. **SyncBadge**: 18 pt icon only. Synced = `checkmark.icloud` success; Uploading = `icloud.and.arrow.up` info + 2 pt progress ring; Pending = `clock.arrow.circlepath` warning; Failed = `exclamationmark.icloud` danger; Off = hidden.
10. **SectionHeader**: Footnote uppercase `label/secondary`, e.g. "FOLDERS", "DOCUMENTS". Optional trailing action text.
11. **PageThumbnail** (organizer/review grid tile)
    - Size: 3 columns on 414 pt width (`16 pt` side margins, `14 pt` column gaps) → **118 × 166 pt** (A4 ratio 1:1.414, even `@2x`-friendly size), radius `xs`, `e1`.
    - Page number label under it (Mono Caption, centered): "1".
    - Variants: Default | Pressed | **Lifted** (scale 1.06, `e2`, slight 2° tilt) | **Placeholder** (dashed 1.5 pt accent outline, empty, shows where the lifted page will drop) | Selected (accent 3 pt outline + checkmark.circle.fill badge top-right) | Unselected-in-select-mode (empty circle badge) | Processing (shimmer overlay + small spinner) | Rotated90 (content rotated).
    - Optional badge top-left: color-mode chip ("B&W", "Gray", "Auto") when it differs from Color.
12. **AddPageTile**: same size as PageThumbnail, dashed `separator` outline, `plus` icon + "Add" label. Pressed state.
13. **FloatingToolbar** (iOS 26 glass capsule at the bottom, height 56, radius `xl`, `glass/regular`, 16 pt side insets): 3–6 **ToolbarItem**s (icon + Caption 2 label underneath). Item states: Default, Pressed, Disabled, Destructive (red).
14. **PrimaryButton**: height 50, radius `full`, fill `accent/default`, label Headline `accent/on`. States: Default, Pressed, Disabled, Loading (spinner instead of label).
15. **SecondaryButton**: same size, fill `fill/quaternary`, label `accent/default`. **DestructiveButton**: label `status/danger`.
16. **TextButton**: Body/Headline in accent, no fill.
17. **SegmentedControl**: 2–4 segments, height 32, track `fill/quaternary`, selected knob `bg/tertiary` + shadow. Variants by number of segments and selected index.
18. **Toggle**: iOS switch, On = `accent/default`. States On/Off/Disabled.
19. **SettingsCell** (inset grouped, height 44+): types `Navigation` (title + value + chevron), `Toggle`, `Value` (title + secondary value), `Button` (accent or red centered text), `Account` (32 pt avatar + name + email, height 64), `TextField` (title + right-aligned editable text). Positions: Top | Middle | Bottom | Single (correct corner radius `md` and separators).
20. **Chip**: height 32, radius `full`, `fill/quaternary`, Subheadline text, optional leading icon. States: Default, Selected (accent fill, `accent/on` text). Used for page size / quality / color quick picks.
21. **ColorModeCard**: 84 × 112 preview of the same page rendered in the mode + label under it ("Color", "Grayscale", "B&W", "Auto"). States: Default, Selected (3 pt accent outline + checkmark).
22. **SourceOptionRow** (scan source sheet): 48 pt rounded square icon tile (`accent/soft` background, accent icon), title (Headline) + subtitle (Subheadline secondary), height 72. Pressed state.
23. **Sheet**: iOS 26 sheet with 38 radius, grabber, detents `Medium` (50%) and `Large`. Header: optional leading "Cancel", centered title (Headline), trailing "Done" (Headline accent).
24. **Alert**: iOS 26 alert (rounded 34, glass background). Variants: 2-button horizontal, 2-button with destructive, with TextField, 3-button vertical.
25. **ActionSheet / Context Menu**: iOS context menu with preview. Menu rows: icon right-aligned, destructive in red, separators between groups.
26. **Toast / Banner**: glass capsule floating at the top under the nav bar, or above the FloatingToolbar; icon + text + optional action text button ("Undo", "Retry"). Variants: Success, Info, Warning, Error.
27. **ProgressHUD**: centered 120 × 120 glass square with circular progress + label ("Saving…", "Processing 2 of 5"). Determinate / indeterminate.
28. **EmptyState**: SF Symbol 56 pt in `label/tertiary`, Title 3 headline, Subheadline body (max 280 pt wide, centered), optional PrimaryButton.
29. **CropHandle**: 28 pt touch area, visible 14 pt circle `crop/handle` with a 2 pt white stroke. Variants: Corner, Edge-midpoint (pill 24 × 6), Active (enlarged 20 pt with a glow).
30. **Loupe**: 96 pt circle magnifier, 2 pt white stroke + crosshair, appears above the finger while a corner is being dragged.
31. **PageIndicatorPill**: glass capsule "2 / 5" (Footnote semibold), shown in the PDF viewer.
32. **UnitStepperField**: numeric text field + unit suffix ("210 mm"), used for custom page size.

---

## PART 3: Screens & States (page `03 Screens: Light`)

### 3.0 Sample data (use everywhere)
**Folders:** "Receipts" (12 items), "Tax 2026" (4 items), "Home & Rental" (3 items).
**Documents (Library root, newest first):**
| Title | Pages | Size | Date | Sync |
|---|---|---|---|---|
| Scan 2026-12-23 10.30 | 3 | 1.2 MB | Today 10:30 | Uploading 60% |
| Electricity Bill – December | 2 | 640 KB | Yesterday | Synced |
| Passport Copy | 1 | 410 KB | Dec 19 | Synced |
| Rental Agreement 2027 | 14 | 6.8 MB | Dec 15 | Pending |
| Medical Lab Results | 4 | 1.9 MB | Dec 9 | Failed |
| Warranty – Washing Machine.pdf | 6 | 2.3 MB | Nov 30 | Synced (Imported) |
| Scan 2026-11-21 08.12 | 1 | 290 KB | Nov 21 | Synced |

Page thumbnails show realistic documents: invoices with tables, a passport data page (blurred personal data), a typed contract, receipts with narrow paper. Use neutral placeholder images of paper documents, not stock photos of people.

---

### Section A: Launch & First Run
- **01.1 Launch Screen**: `bg/primary`, centered app icon glyph (sheets + scan line) at 96 pt, no text. Dark version too.
- **01.2 Welcome (first launch only)**: centered icon 88 pt, Large Title "Sheaf", Body secondary "Scan paper into tidy PDFs. Saved right in your Files app." Three feature lines with icons: `doc.viewfinder` "Scan with your camera or photos", `folder` "Saved in Files → On My iPhone → Sheaf", `icloud` "Optional Google Drive sync". PrimaryButton "Get Started" pinned to the bottom. No account, no paywall.
- **01.3 Camera Permission Primer** (shown the first time Camera is chosen): sheet (Medium). Icon `camera` 44 pt accent, Title 3 "Allow camera access", Subheadline "Sheaf uses the camera only to scan documents. Nothing leaves your iPhone unless you turn on Drive sync." PrimaryButton "Continue", TextButton "Not Now".
- **01.4 Camera Permission Denied**: EmptyState inside a sheet: `camera.fill` with a slash, "Camera access is off", "Turn it on in Settings to scan with the camera. You can still import from Photos.", PrimaryButton "Open Settings", SecondaryButton "Import from Photos".

### Section B: Library (Home)
Layout: NavBar LargeTitle "Sheaf". Trailing glass buttons: `arrow.up.arrow.down` (sort menu), `ellipsis.circle` (menu: Select, New Folder, Recently Deleted, Settings). SearchField under the title. Content: section "FOLDERS" (FolderRows) then "DOCUMENTS" (DocumentRows). **ScanFAB** floats at the bottom center.

- **02.1 Library / Empty**: EmptyState centered: `doc.viewfinder`, "No documents yet", "Tap Scan to turn paper into a PDF. Files appear in the Files app too." Plus a small Footnote hint arrow pointing to the ScanFAB. Search hidden.
- **02.2 Library / Populated**: the sample data, all folders and documents, mixed sync badges.
- **02.3 Library / Scrolled**: large title collapsed to the inline title "Sheaf" in a glass nav area. List scrolled to show the lower documents. ScanFAB still visible.
- **02.4 Library / Newly Saved**: same as Populated, with a new top row "Scan 2026-12-23 10.42" in the `NewlySaved` state + Toast Success "Saved to Files" with action "Open".
- **02.5 Library / Sort Menu Open**: iOS menu from the sort button: section "Sort By": ✓ Date, Name, Size. Section "Order": ✓ Newest First, Oldest First (labels change to "A → Z / Z → A" for Name and "Largest / Smallest" for Size). Section "Show": ✓ Folders on Top.
- **02.6 Library / More Menu Open**: menu rows: Select (`checkmark.circle`), New Folder (`folder.badge.plus`), Recently Deleted (`trash`) with a count "3", Settings (`gearshape`).
- **02.7 Library / Search Focused**: search field focused with "Cancel"; the large title collapses; keyboard up; "RECENT SEARCHES" list ("bill", "passport"), each with a clear ✕.
- **02.8 Library / Search Results**: query "bill": results "Electricity Bill – December" with the match bolded, and "Water Bill – November" inside folder "Home & Rental" (metadata shows a folder path "in Home & Rental"). Results count Footnote "2 results".
- **02.9 Library / Search No Results**: query "invoice 2025": EmptyState `magnifyingglass` "No results for "invoice 2025"", "Try a different name."
- **02.10 Library / Context Menu (long-press a document)**: blurred background, lifted preview of the first page (large), menu: Open, Rename (`pencil`), Share (`square.and.arrow.up`), Print, Duplicate, Move to Folder, Merge With…, separator, Delete (red).
- **02.11 Library / Swipe Actions**: one row swiped left (Move, Delete), another shown swiped right (Share).
- **02.12 Library / Select Mode / None Selected**: nav: leading "Select All", title "Select Items", trailing "Done". All rows show empty circles. ScanFAB hidden. FloatingToolbar at the bottom, all disabled: Share, Move, Merge, Duplicate, Delete.
- **02.13 Library / Select Mode / 3 Selected**: title "3 Selected", 3 rows selected (accent tint), toolbar enabled (Merge enabled only when ≥2 documents are selected and no folders).
- **02.14 Library / Rename Alert**: Alert "Rename Document", TextField pre-filled "Scan 2026-12-23 10.30" with all text selected, keyboard up, buttons "Cancel" / "Save" (bold).
- **02.15 Library / Rename Error**: same alert, name "Passport Copy" → red Footnote under the field "A document with this name already exists." Save disabled. (Second variant: empty name → "Name can't be empty." Third variant: contains "/" → "Names can't contain / or :".)
- **02.16 Library / New Folder Alert**: Alert "New Folder", TextField placeholder "Folder name", "Cancel" / "Create".
- **02.17 Library / Delete Confirmation**: action sheet "Move "Medical Lab Results" to Recently Deleted? You can restore it for 30 days. The copy on Google Drive is kept." Buttons: "Delete" (red), "Cancel".
- **02.18 Library / Undo Delete Toast**: row removed, Toast Info "Moved to Recently Deleted" + "Undo" action, at the bottom above the ScanFAB.
- **02.19 Library / Offline Banner**: thin warning Toast at the top "Offline · 2 files will sync when you're back online".
- **02.20 Library / Sync Failed Banner**: error Toast "1 file couldn't sync" + action "Retry".

### Section C: Folder
- **03.1 Folder / Populated**: NavBar LargeTitle "Receipts", back button "Sheaf" (glass chevron), same trailing buttons + SearchField, 12 DocumentRows of receipts ("Grocery 2026-12-20", "Fuel Dec 18", etc.), ScanFAB (scans saved into this folder; show a small Caption under the FAB label: "into Receipts").
- **03.2 Folder / Empty**: EmptyState `folder` "Receipts is empty", "Scan here or move documents into this folder."
- **03.3 Move to Folder Sheet**: Sheet (Large), title "Move 3 Items", Cancel / (no Done). List: "Sheaf (Top Level)" with `tray` icon, then the folders, with the current folder disabled + "Current" tag. Bottom row "New Folder…" in accent. Tapping a folder moves immediately.
- **03.4 Folder Rename / Delete Alerts**: Rename (TextField) and Delete ("Delete folder "Receipts" and its 12 documents? They'll move to Recently Deleted.").

### Section D: Start a Scan
- **04.1 Scan Source Sheet**: Sheet (Medium) titled "New Scan" with a ✕ glass button. Three SourceOptionRows:
  1. `camera` **Camera**: "Scan pages with auto edge detection"
  2. `photo.on.rectangle.angled` **Photos**: "Choose one or more photos"
  3. `doc.badge.plus` **Import PDF**: "Add a PDF from Files"
  Under them, a Footnote with an inline summary of the defaults: "A4 · Regular · Color" and a TextButton "Change" (opens 04.2).
- **04.2 Quick Scan Settings Sheet** (shown after choosing Camera or Photos; also reachable from "Change"): Sheet (Medium) title "Scan Settings", Footnote under the title "For this scan only".
  - "Page Size" label + horizontally scrolling Chips: **A4** (selected), Letter, Legal, A5, A3, Original, Custom…
  - "Quality" label + SegmentedControl: **Regular** | High. Helper Footnote: Regular "≈150 DPI · smaller files" / High "≈300 DPI · best for printing".
  - PrimaryButton "Start Scanning" (Camera) or "Choose Photos" (Photos).
  - TextButton "Make these my defaults" (Footnote).
- **04.3 Quick Scan Settings / Custom Size**: the "Custom…" chip selected expands an inline row: two UnitStepperFields "Width 210" "Height 297" + unit SegmentedControl "mm | in". Validation (second variant): "Width must be between 50 and 600 mm" in red.
- **04.4 Quick Scan Settings / High Selected**: High selected; helper text changes.

### Section E: Camera Scan (system VisionKit; reference frames go on page `05`, wired into the flow)
Make these as faithful **reference mockups** of Apple's document camera, tagged "SYSTEM UI":
- **05.1 VisionKit / Searching**: full-screen camera feed of a desk with a paper invoice, top bar "Cancel" (left), flash/auto/filters icons. Bottom: shutter button, "Auto" mode label, empty thumbnail slot, "Save" disabled.
- **05.2 VisionKit / Document Detected**: translucent blue quadrilateral overlay on the invoice, label "Hold steady".
- **05.3 VisionKit / Captured 2 Pages**: thumbnail stack bottom-left with "2", "Save (2)" enabled bottom-right.
- **05.4 VisionKit / Adjust Corners**: captured image with 4 round corner handles + magnifier, "Retake" / "Keep Scan" at the bottom.
After "Save" in VisionKit → go to the Review screen (Section G).

### Section F: Photos Import
- **06.1 Photos Picker** (SYSTEM UI reference): iOS photo picker grid, 3 photos selected with numbered badges 1–3, "Add (3)" at the top right.
- **06.2 Processing Photos**: dark scrim over the Library + ProgressHUD "Detecting edges… 2 of 3".
- **06.3 Adjust Corners (Sheaf crop editor)**: full-screen dark (`#000` in both modes), status bar OnCamera.
  - Top: transparent NavBar: leading "Cancel", title "Page 1 of 3" (Headline, white), trailing "Next" (accent, bold). On the last page it says "Done".
  - Center: photo of a receipt on a wooden table, crop quadrilateral drawn with a 2 pt `crop/handle` line, 4 corner CropHandles + 4 edge-midpoint handles, the outside area masked with `crop/mask`.
  - Bottom FloatingToolbar (glass/thin): "Auto" (`wand.and.stars`: re-run detection), "Full Image" (`rectangle.dashed`), "Rotate" (`rotate.right`), "Reset".
  - Page dots under the photo: ● ○ ○.
- **06.4 Adjust Corners / Dragging Corner**: the top-left handle is Active, with the Loupe 80 pt above the finger showing a magnified corner with a crosshair; the edge lines follow.
- **06.5 Adjust Corners / No Edges Found**: the quadrilateral defaults to the full image + Toast Warning "No edges found. Drag the corners to crop."
- **06.6 Import PDF Picker** (SYSTEM UI reference): iOS Files document browser, "Browse" tab, a PDF selected, "Open".

### Section G: Review (before first save)
Layout: NavBar Inline. Leading "Cancel" (text), center **editable title** "Scan 2026-12-23 10.42" (Headline with a small `pencil` icon; tap → inline rename), trailing PrimaryButton-small "Save" (accent capsule, 34 high). Under the nav: a row of 2 Chips showing the current settings "A4" and "Regular" (tapping opens 04.2 as "Document Settings"). Content: 3-column grid of PageThumbnails + AddPageTile at the end. Bottom FloatingToolbar for the selected page: **Crop**, **Rotate**, **Color**, **Delete**.

- **07.1 Review / 3 Pages**: pages 1–3, none selected; toolbar items disabled except a hint Caption "Tap a page to edit · Hold to reorder" above the toolbar.
- **07.2 Review / Page Selected**: page 2 Selected; toolbar enabled.
- **07.3 Review / Reorder: Lifted**: page 3 in the **Lifted** state under a finger (show a translucent finger-touch circle), the original slot showing a **Placeholder**.
- **07.4 Review / Reorder: Dragging Between**: page 3 hovering between pages 1 and 2; page 2 visibly shifted right into slot 3 (pages reflow), Placeholder now in slot 2. Annotate with an arrow: "Other pages move automatically".
- **07.5 Review / Reorder: Dropped**: new order 1, 3→2, 2→3; page numbers updated; a subtle "settle" highlight.
- **07.6 Review / Add Pages Menu**: menu from AddPageTile: "Scan More" (`camera`), "Add from Photos" (`photo`), "Add from PDF" (`doc`).
- **07.7 Review / Rotate**: page 2 rotated 90° with a short rotation arrow annotation.
- **07.8 Review / Color Mode Sheet**: Sheet (Medium) "Color Mode", 4 ColorModeCards (Color ✓, Grayscale, B&W, Auto) of page 2, a toggle row "Apply to all pages", Done.
- **07.9 Review / Crop (camera page)**: same crop editor as 06.3, but for a camera page; Footnote note in the toolbar area: "Camera scans can be trimmed further".
- **07.10 Review / Delete Page Confirm**: action sheet "Delete page 2?" Delete (red) / Cancel. (When only 1 page is left, Delete is disabled with the Footnote "A document needs at least one page.")
- **07.11 Review / Discard Alert** (tap Cancel): Alert "Discard this scan?", "3 pages will be lost." Buttons: "Keep Editing", "Discard" (red).
- **07.12 Review / Saving**: ProgressHUD "Saving PDF…" with determinate progress.
- **07.13 Review / Inline Rename**: title turned into a text field with keyboard, Return key "Done".

### Section H: Document Viewer
Layout: full-bleed `bg/canvas`, vertical scroll of PDF pages (white, `e1`, 16 pt gaps, fit width minus 24 pt). Transparent NavBar: back glass chevron, **title** center (tap → rename), trailing `ellipsis.circle`. PageIndicatorPill floats top-center under the nav while scrolling. Bottom FloatingToolbar: **Share**, **Pages** (`square.grid.2x2`), **Add** (`plus`), **Print**.

- **08.1 Viewer / Default**: "Rental Agreement 2027", page 1 visible, pill "1 / 14", SyncBadge Pending next to the title (small).
- **08.2 Viewer / Chrome Hidden** (single tap): nav + toolbar hidden, only the pages; the status bar stays.
- **08.3 Viewer / Zoomed**: page zoomed 2×, pill hidden.
- **08.4 Viewer / More Menu**: Rename, Duplicate, Move to Folder, Merge With…, Split…, Document Settings (page size/quality), Show in Files, separator, Delete (red).
- **08.5 Viewer / Info Sheet** ("Document Settings"): Sheet (Medium) with SettingsCells: Page Size "A4" ›, Quality "Regular" ›, Pages "14", File Size "6.8 MB", Created "Dec 15, 2026 14:02", Location "On My iPhone › Sheaf", Google Drive "Pending upload" (warning color). Footer Footnote: "Changing page size or quality re-renders the PDF."
- **08.6 Viewer / Imported PDF**: "Warranty – Washing Machine.pdf" with a small Footnote banner under the nav: "Imported PDF · Crop and color changes aren't available."

### Section I: Page Organizer (edit an existing document)
Same grid language as Review. NavBar Inline: leading "Select", title "14 Pages", trailing "Done" (bold accent). Bottom FloatingToolbar (when pages are selected): **Rotate**, **Color**, **Crop**, **Split**, **Delete**.

- **09.1 Organizer / Default**: 3-column grid of 14 PageThumbnails, scrollable, AddPageTile at the end, hint Caption "Hold and drag to reorder".
- **09.2 Organizer / Lifted**: page 5 lifted (haptic indicator icon annotation "light haptic").
- **09.3 Organizer / Dragging with Auto-scroll**: page 5 dragged near the bottom edge; annotation "Grid auto-scrolls near edges"; pages 9–11 shifting.
- **09.4 Organizer / Dropped + Undo Toast**: Toast "Page moved" + "Undo".
- **09.5 Organizer / Select Mode / 3 Selected**: title "3 Selected", leading "Select All", pages 2, 3 and 7 selected; toolbar enabled. You can drag a multi-selection (show a stacked "3" badge on the lifted group in a variant **09.5b**).
- **09.6 Organizer / Delete Pages Confirm**: "Delete 3 pages?" + Delete (red) / Cancel.
- **09.7 Organizer / Imported PDF**: Crop and Color toolbar items Disabled with a tooltip "Not available for imported PDFs".
- **09.8 Organizer / Saving Changes**: tapping Done shows ProgressHUD "Saving…", then returns to the viewer.

### Section J: Split
- **10.1 Split Sheet / Method**: Sheet (Large) "Split Document", Cancel / "Split" (disabled until valid). SegmentedControl: **Selected Pages** | Every Page | By Ranges.
  - Selected Pages: Body "Move the 3 selected pages (2, 3, 7) into a new document." Toggle "Remove them from the original" (On).
- **10.2 Split / Every Page**: Body "Create 14 single-page documents." Preview list of the resulting names: "Rental Agreement 2027 – p1" … "– p14" (shows 4 rows, then "+10 more").
- **10.3 Split / By Ranges**: a list of range rows: "Pages 1–4", "Pages 5–9", "Pages 10–14", each with a mini thumbnail strip, an editable name field and a delete ✕; "Add Range" TextButton; validation Footnote (variant): "Ranges overlap: page 9".
- **10.4 Split / Result**: Toast Success "Created 3 documents"; Library shows them highlighted (NewlySaved).

### Section K: Merge
- **11.1 Merge / Choose Documents**: Sheet (Large) "Merge With…", the current document pinned at the top as "1", then a library list in select mode; selected items get order numbers 2, 3. Trailing "Next".
- **11.2 Merge / Order & Name**: list of the chosen documents with drag handles (`line.3.horizontal`) to reorder, each with a thumbnail and page count; a name TextField "Merged 2026-12-23"; Toggle "Delete originals after merging" (Off); PrimaryButton "Merge (23 pages)".
- **11.3 Merge / Merging**: ProgressHUD "Merging…".
- **11.4 Merge / Done**: the viewer opens the merged document + Toast "Merged 3 documents".

### Section L: Share & Print (SYSTEM UI references)
- **12.1 Share Sheet**: iOS 26 share sheet with the PDF preview header "Passport Copy.pdf · 410 KB", AirDrop row, apps row, actions: Save to Files, Print, Copy.
- **12.2 Print Options**: iOS print sheet reference.

### Section M: Recently Deleted
- **13.1 Recently Deleted / Populated**: NavBar LargeTitle "Recently Deleted", trailing "Select". Footnote header: "Items are deleted forever after 30 days. Copies on Google Drive are not affected." DocumentRows with the metadata replaced by "28 days left" (warning color when ≤3 days: "2 days left").
- **13.2 Recently Deleted / Empty**: EmptyState `trash` "No recently deleted items".
- **13.3 Recently Deleted / Item Menu**: context menu: Restore (`arrow.uturn.backward`), Delete Forever (red).
- **13.4 Recently Deleted / Select Mode**: toolbar: "Restore All" / "Delete All" (red) → **13.5** confirmation "Delete 3 items forever? This can't be undone."

### Section N: Settings
NavBar LargeTitle "Settings", leading back. `bg/secondary` inset-grouped list.

- **14.1 Settings / Main (Drive disconnected)**
  - **SCANNING**: Default Page Size "A4" ›, Default Quality "Regular" ›, Default Color Mode "Color" ›.
  - **NAMING**: New Document Name "Scan + date & time" (Value, non-editable for v1; Footnote preview "Scan 2026-12-23 10.42").
  - **GOOGLE DRIVE**: Toggle "Sync to Google Drive" (Off). Footnote: "Mirror your Sheaf folder to Google Drive. Deleting on iPhone never deletes on Drive."
  - **STORAGE**: "Files Location" value "On My iPhone › Sheaf"; "Recently Deleted" › with count; "Space Used" "48.3 MB".
  - **ABOUT**: Version "1.0 (1)", "Source Code on GitHub" ›, "Open-Source Licenses" ›, "MIT License".
- **14.2 Settings / Page Size Picker**: list with a checkmark: A4 (210 × 297 mm) ✓, US Letter (8.5 × 11 in), US Legal (8.5 × 14 in), A5 (148 × 210 mm), A3 (297 × 420 mm), Original (matches the scan), Custom… (shows a Width/Height form with a unit segmented control when selected).
- **14.3 Settings / Quality Picker**: Regular ✓ (Footnote "≈150 DPI · about 150–300 KB per page"), High ("≈300 DPI · about 0.6–1.2 MB per page").
- **14.4 Settings / Color Mode Picker**: 4 ColorModeCards in a 2×2 grid, Color selected.
- **14.5 Settings / Drive: Connecting**: toggle On, a row with a spinner "Connecting to Google…".
- **14.6 Settings / Drive: Connected**
  - Account cell: avatar "AR", "Alex Rivera", "alex.rivera@gmail.com".
  - Drive Folder "Sheaf Scans" › (TextField cell to rename).
  - Toggle "Use Cellular Data" (On).
  - Status row: `checkmark.icloud` green "Up to date · Last synced 10:31".
  - Button row "Sync Now" (accent).
  - Button row "Disconnect Google Account" (red).
  - Footnote: "Sheaf can only see files it created in your Drive."
- **14.7 Settings / Drive: Syncing**: status row "Uploading 2 of 5…" with a linear progress bar.
- **14.8 Settings / Drive: Error**: status row `exclamationmark.icloud` red "Sign-in expired", Button "Reconnect" (accent). Second variant: "Drive storage full".
- **14.9 Settings / Drive Folder Name Edit**: TextField cell active "Sheaf Scans", Footnote "Existing files will move to the renamed folder."
- **14.10 Settings / Disconnect Confirm**: action sheet "Disconnect Google Drive? Files already on Drive stay there." Disconnect (red) / Cancel.
- **14.11 Settings / Licenses**: list "GoogleSignIn-iOS (Apache 2.0)", "AppAuth-iOS (Apache 2.0)", "GTMAppAuth (Apache 2.0)", "GTMSessionFetcher (Apache 2.0)" → detail with monospaced license text.

### Section O: Google Sign-In (SYSTEM UI references)
- **15.1 iOS Alert**: ""Sheaf" Wants to Use "google.com" to Sign In. This allows the app and website to share information about you." Cancel / Continue.
- **15.2 Google Account Chooser** (in-app browser sheet): Google sign-in page "Choose an account · to continue to Sheaf".
- **15.3 Google Consent**: "Sheaf wants to access your Google Account" + permission "See, edit, create and delete only the specific Google Drive files you use with this app", Cancel / Continue.

### Section P: Outside the App (references)
- **16.1 Home Screen Quick Action**: iPhone 11 notched home screen; long-press on the Sheaf icon → menu "Scan Now" (`doc.viewfinder`), "Recent: Scan 2026-12-23 10.30", "Edit Home Screen", "Remove App".
- **16.2 Files App**: Files › On My iPhone › **Sheaf** showing the folders Receipts, Tax 2026, Home & Rental and the PDFs with thumbnails (no hidden folders visible).
- **16.3 Google Drive (web or app)**: My Drive › **Sheaf Scans** with the same subfolders and PDFs.

### PART 3.1: Dark mode screens (page `04 Screens: Dark`)
Duplicate in Dark mode: 01.1, 01.2, 02.1, 02.2, 02.10, 02.13, 04.1, 04.2, 06.3, 07.1, 07.4, 07.8, 08.1, 09.1, 09.5, 11.2, 13.1, 14.1, 14.6, 16.2. Page thumbnails stay white; `bg/canvas` turns `#121212`.

---

## PART 4: Motion & Interaction Specs

| Interaction | Spec |
|---|---|
| Default transition (push) | Smart Animate, ease-out spring (stiffness 300, damping 30), ~350 ms, slide from the right |
| Sheet present | Move in from the bottom, spring, 400 ms; scrim fades 0 → `scrim` |
| Alert | Scale 1.1 → 1.0 + fade, 200 ms |
| Context menu | Long press 500 ms → preview scales 1.0 → 1.04, background blurs 20 |
| **Page lift (drag to reorder)** | Long press **350 ms** → PageThumbnail state Lifted (scale 1.06, `e2`, 2° tilt), light haptic note |
| **Page reflow** | Neighboring tiles Smart Animate to new slots, spring 250 ms, while dragging |
| Page drop | Lifted → Default, scale back with a small overshoot (1.06 → 0.98 → 1.0), 300 ms |
| ScanFAB press | Scale 0.94, 120 ms; hides with a 24 pt slide down + fade in select mode |
| Newly saved row | `accent/soft` background fades to transparent over 1.5 s |
| Toast | Slide down from the top / up from the bottom 250 ms, auto-dismiss after 3 s (Undo toasts 5 s) |
| Swipe row | Drag interaction; reveals actions; full swipe left = Delete |
| Crop handle drag | Handle → Active, Loupe appears 120 ms after press, follows the finger |
| Chrome hide (viewer) | Tap: nav + toolbar fade/slide out 200 ms |

---

## PART 5: Prototype Flows (page `06 Prototype`)

Create **named flow starting points** and wire them with the interactions above. Use "On tap", "While pressing", "On drag", "After delay" triggers, with Smart Animate wherever states share layers.

1. **F1 First Launch**: 01.1 → (after 800 ms) 01.2 → "Get Started" → 02.1.
2. **F2 Camera Scan (main flow)**: 02.1 or 02.2 → tap ScanFAB → 04.1 → "Camera" → 01.3 (first time) → "Continue" → 04.2 → "Start Scanning" → 05.1 → (after 1 s) 05.2 → tap shutter → 05.3 → "Save" → 07.1 → tap page 2 → 07.2 → long-press page 3 → 07.3 → drag → 07.4 → release → 07.5 → "Save" → 07.12 → (after 1 s) 02.4.
3. **F3 Photos Import**: 04.1 → "Photos" → 04.2 → "Choose Photos" → 06.1 → "Add (3)" → 06.2 → (after 1.2 s) 06.3 → press a handle → 06.4 → "Next" ×2 → "Done" → 07.1 → "Save" → 02.4.
4. **F4 Import PDF**: 04.1 → "Import PDF" → 06.6 → "Open" → 07.1 (pages of the imported PDF) → "Save" → 02.4.
5. **F5 Open & Reorder Pages**: 02.2 → tap "Rental Agreement 2027" → 08.1 → tap → 08.2 → tap → 08.1 → "Pages" → 09.1 → long-press page 5 → 09.2 → drag → 09.3 → release → 09.4 → "Done" → 09.8 → 08.1.
6. **F6 Rename**: 02.2 → long-press a row → 02.10 → "Rename" → 02.14 → type duplicate → 02.15 → fix → "Save" → 02.2 (updated title). Alternate path: 08.1 → tap title → inline rename.
7. **F7 Split**: 09.1 → "Select" → 09.5 → "Split" → 10.1 → toggle methods 10.2 / 10.3 → "Split" → 10.4.
8. **F8 Merge**: 08.1 → More → 08.4 → "Merge With…" → 11.1 → select 2 → "Next" → 11.2 → drag reorder → "Merge" → 11.3 → 11.4.
9. **F9 Delete & Restore**: 02.2 → swipe → 02.11 → "Delete" → 02.17 → "Delete" → 02.18 → "Undo" → 02.2. Alternate path: More → Recently Deleted → 13.1 → long-press → 13.3 → "Restore" → 13.1 (item removed) → back → 02.2.
10. **F10 Connect Google Drive**: 02.6 → "Settings" → 14.1 → toggle Drive → 15.1 → "Continue" → 15.2 → pick account → 15.3 → "Continue" → 14.5 → (after 1 s) 14.6 → "Sync Now" → 14.7 → (after 1.5 s) 14.6.
11. **F11 Sync States**: 02.2 (uploading badge) → (after 2 s) Synced badge variant; 02.19 offline → 02.20 failed → "Retry" → 02.2.
12. **F12 Quick Action**: 16.1 → "Scan Now" → 04.2 → "Start Scanning" → 05.1.
13. **F13 Change Defaults**: 14.1 → "Default Page Size" → 14.2 → select "Custom…" → enter values → back → 14.1 (value "Custom 200 × 280 mm").

---

## PART 6: Deliverables Checklist
- [ ] Foundations page with all variables (Light/Dark), text styles, effect styles, spacing and radius documented.
- [ ] Component library (32 component sets) with variants and properties wired.
- [ ] ~95 light-mode frames (Sections A–P), named with IDs.
- [ ] 20 dark-mode frames.
- [ ] System UI reference frames clearly tagged.
- [ ] 13 prototype flows with named starting points.
- [ ] App icon (Default / Dark / Tinted) + home-screen mockup.
- [ ] Short annotations (yellow sticky-note style) next to tricky interactions: drag-reorder, crop loupe, VisionKit hand-off, Drive mirror rule ("deletes never sync to Drive").
