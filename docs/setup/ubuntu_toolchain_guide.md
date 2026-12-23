# Stage 1: Guided Manual Ubuntu 24.04 iOS Toolchain Setup

> Follow these steps **consciously in your own terminal** on **Ubuntu 24.04 LTS**.  
> Nothing in this guide installs automatically behind your back — inspect and run each block in order.

---

## Step 1 — System & iPhone USB Dependencies

Installs `usbmuxd` and `libimobiledevice-utils` (needed for USB communication with your iPhone 11) plus Swift Linux toolchain dependencies:

```bash
sudo apt update
sudo apt install -y \
  curl git unzip binutils clang \
  libcurl4-openssl-dev libedit2 libicu-dev libncurses6 \
  libpython3-dev libsqlite3-0 libxml2-dev pkg-config tzdata zlib1g-dev \
  usbmuxd libimobiledevice-utils
```

Ensure `usbmuxd` is active:

```bash
sudo systemctl enable --now usbmuxd
```

---

## Step 2 — Install Swift 6 via `swiftly`

Install `swiftly` (the official Swift toolchain manager on Linux) and the latest Swift 6.2+ release (required by `xtool`):

```bash
curl -L https://download.swift.org/swiftly/linux/swiftly-$(uname -m).tar.gz | tar -xz
./swiftly init --quiet-shell-followup
```

Reload your shell environment (or open a new terminal):

```bash
source "$HOME/.local/share/swiftly/env.sh"
```

Install the latest Swift 6 toolchain and verify it:

```bash
swiftly install latest
swift --version
```

> **Expected output:** `Swift version 6.2.x ...` (or newer Swift 6.x).

---

## Step 3 — Install `xtool`

Download the latest Linux `x86_64` AppImage from [github.com/xtool-org/xtool/releases](https://github.com/xtool-org/xtool/releases), or inspect and install it via terminal:

```bash
# 1. Check the latest release URL in your browser or download directly:
#    https://github.com/xtool-org/xtool/releases/latest
# 2. Once downloaded (e.g. ~/Downloads/xtool-x86_64.AppImage):
chmod +x ~/Downloads/xtool-*.AppImage
sudo mv ~/Downloads/xtool-*.AppImage /usr/local/bin/xtool

# 3. Verify xtool runs (if FUSE is needed on Ubuntu 24.04, install libfuse2t64):
xtool --help
```

> **Ubuntu 24.04 AppImage note:** If running `xtool --help` complains about `libfuse.so.2`, either run `sudo apt install -y libfuse2t64` or extract the AppImage with `--appimage-extract`.

---

## Step 4 — Extract iOS 26 SDK with `xtool setup`

1. Download **`Xcode.xip`** (the Xcode release containing the **iOS 26 SDK**) from Apple's Developer downloads page ([developer.apple.com/download/all/](https://developer.apple.com/download/all/)) using your Apple ID.
2. Run interactive setup:

```bash
xtool setup
```

3. When prompted:
   - Choose **Apple ID / Password** authentication (free Apple ID).
   - Provide the full path to your downloaded `Xcode.xip` (e.g. `~/Downloads/Xcode.xip`).
4. Verify the Darwin/iOS Swift SDK is registered:

```bash
swift sdk list
```

> **Expected output:** Includes the `darwin` SDK bundle.

---

## Step 5 — Connect & Verify Your iPhone 11 Over USB

1. Connect your **iPhone 11** to Ubuntu via USB cable and unlock the screen.
2. Tap **Trust This Computer** on the iPhone when prompted.
3. On your iPhone, enable **Developer Mode**:
   `Settings → Privacy & Security → Developer Mode` (reboot if prompted).
4. Verify Ubuntu can talk to your iPhone:

```bash
idevice_id -l
ideviceinfo -k ProductType -k ProductVersion
```

> **Expected output:** Your iPhone UDID, `iPhone12,1` (iPhone 11), and `26.x`.

---

## Step 6 — Smoke-Test Both Tiers of Sheaf

From the repository root (`/home/hanif/Documents/git-github/sheaf-pdf-scanner`):

### Tier 1 — Pure Swift Core Tests on Ubuntu Linux
```bash
swift test
```
> **Expected output:** `SheafCoreSmokeTests` passes with 0 failures.

### Tier 2 — Build & Deploy Sheaf Skeleton to iPhone 11
```bash
xtool dev
```
> On **first launch** on your iPhone 11, trust your signing certificate:
> `Settings → General → VPN & Device Management → [Your Apple ID] → Trust`.

Once both `swift test` and `xtool dev` succeed, Stage 1 is complete and we are ready to run **Stage 2 (`SheafCore` parallel build & TDD)**!
