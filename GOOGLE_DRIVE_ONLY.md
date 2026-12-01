# KeeAnywhere-GDrive 2.4 candidate

Upstream: [v2.4.0-beta.3](https://github.com/Kyrodan/KeeAnywhere/releases/tag/v2.4.0-beta.3), commit 3d6b539c927fd01dcf31459584556a2695ba2b92.

Candidate only; not a production release. Retains Google Drive and Google Drive (restricted) with original gdrive/gdrive-r URI schemes and account type identities. Other providers remain in the repository for upstream comparison, but are excluded from the plugin project and its provider registry. Retain the upstream assembly and resource identities (KeeAnywhere.dll, KeeAnywhereExt, KeeAnywhere.PluginResources.resources). Uses upstream C# 5, .NET Framework 4.8 and KeePass 2.62. DLL ZIP is the preferred delivery; PLGX remains an alternate. The existing 2.1 branches are untouched.

Build in Visual Studio/MSBuild on Windows using the GDrive candidate workflow; restore via MSBuild, compile solution, run tests, verify resource and OIDC dependencies, and package both formats. The candidate CI explicitly opts into dummy-key mode; its package names include `-dummy-keys` and files stay on the runner. It does not prove authentication or database read/write. A normal Release build refuses missing/placeholder Google OAuth credentials. Supply real API configuration privately, never commit credentials. Install only one variant of KeeAnywhere in the KeePass installation tree. No release, automatic upstream merge, or production deployment is configured by this branch.

## CI storage rule

CI is for build and validation only. Do not upload binaries, packages or build-log files to GitHub Actions Artifacts, on success or failure. Package sizes, SHA256 and diagnostics are recorded in the job log/summary; temporary packages stay in the runner workspace. Distribution requires a separately authorized destination; do not publish a release or substitute another remote storage location automatically. Apply this rule to future KeeAnywhere-LE and Google Drive-only candidate workflows.

## Local authenticated build (GDrive.2)

Use a Google Cloud OAuth **Desktop app** client that you own or are authorized to use. Enable Google Drive API and configure the consent screen for the intended Google account. Download its desktop client JSON to a private local location outside the repository. Run from a Windows clone of this branch:

```cmd
build.cmd "C:\private\client_secret.json"
```

The helper updates only the two Google Drive constants in the ignored local `KeeAnywhere/ApiKeys.cs` file. If that file already contains your valid authorized Google client configuration, simply run `build.cmd` with no argument. The local DLL ZIP and PLGX are in `build\dist`; no remote upload occurs. The Release build verifies credential format, not that Google accepts the client. Do not distribute a credential-bearing PLGX or DLL ZIP outside its intended scope. 

If changing OAuth client identity, reauthorize the account; refresh tokens are bound to the original OAuth client. For restricted `gdrive-r`, a different Google Cloud app may not have permission for files authorized to the old app. Keep the offline cache intact until remote access and synchronization have been confirmed. The error dialog distinguishes OAuth client rejection from expired/revoked account authorization.
