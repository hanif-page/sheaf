# Google Cloud Console — iOS OAuth Client ID Setup (Optional Drive Sync)

Sheaf uses **personal Gmail OAuth** with the non-sensitive `drive.file` scope (it can only see and manage files it creates itself).

## 1. Create a Google Cloud Project
1. Open [console.cloud.google.com](https://console.cloud.google.com/) with your personal Gmail account.
2. Create a new project (e.g., `sheaf-pdf-scanner`).
3. Go to **APIs & Services → Library**, search for **Google Drive API**, and click **Enable**.

## 2. Configure OAuth Consent Screen
1. Go to **APIs & Services → OAuth consent screen** (Google Auth Platform).
2. Choose **External** user type and fill in:
   - App name: `Sheaf`
   - Support email & developer email: your Gmail
3. Under **Scopes**, add:
   ```text
   https://www.googleapis.com/auth/drive.file
   ```
4. **CRITICAL — Set Publishing Status to "In production":**
   - In "Testing" mode, Google expires refresh tokens after **7 days**, breaking sync every week.
   - Because `drive.file` is a non-sensitive scope, publishing to **In production** requires no Google verification review.

## 3. Create an iOS OAuth Client ID
1. Go to **APIs & Services → Credentials → Create Credentials → OAuth client ID**.
2. Application type: **iOS**.
3. Bundle ID:
   - For `xtool dev`: use the exact signed Bundle ID reported when `xtool` installs Sheaf (usually prefixed with your Team ID).
   - For **SideStore**: check the final Bundle ID SideStore assigns after signing `Sheaf.ipa` and update (or add a second iOS Client ID) to match it.
4. Click **Create** and copy your **Client ID** and **iOS URL scheme** (`com.googleusercontent.apps.<id>`).

## 4. Add to Local Secrets (Never Committed!)
```bash
cp Config/Secrets.example.plist Config/Secrets.plist
```
Fill in `GIDClientID` and `GIDReversedClientID` inside `Config/Secrets.plist` (already gitignored and blocked by `.agents/hooks/pre_tool_guard.py`).
