# Privacy Policy — Sheaf

_Last updated: January 1, 2027_

**Sheaf** is an open-source (MIT) iOS PDF document scanner. It is designed to keep your documents private on your device.

## Data Storage
- All scanned PDFs and folders are stored locally on your iPhone in **Files → On My iPhone → Sheaf**.
- Sheaf has no backend server, no user accounts, no analytics, and no ads.

## Camera & Photos Access
- **Camera:** Used solely to scan paper documents into PDFs on your device.
- **Photos:** Accessed only for the specific photos you choose to import.

## Optional Google Drive Sync
- Google Drive sync is **off by default**.
- If you choose to connect your Google account, Sheaf requests only the `https://www.googleapis.com/auth/drive.file` scope.
- This limits access strictly to files and folders created by Sheaf (`My Drive / Sheaf Scans` and its subfolders). Sheaf cannot read, modify, or delete any other files in your Google Drive.
- Deleting a file or folder in Sheaf on your iPhone **never** deletes copies stored in your Google Drive.
- OAuth tokens are stored locally on your device in the iOS Keychain and are never sent to any third-party server.
- You can disconnect Google Drive at any time in **Settings → Google Drive** or revoke access in your [Google Account permissions](https://myaccount.google.com/permissions).

## Contact
For questions about this privacy policy, open an issue at [github.com/hanif-page/sheaf](https://github.com/hanif-page/sheaf/issues) or email `amrhanif15@gmail.com`.
