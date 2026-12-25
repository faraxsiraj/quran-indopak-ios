# TestFlight setup

Install **IndoPak Mushaf** on an iPhone through TestFlight using this repository’s GitHub Actions macOS runners. Do this in **your own** Apple Developer / App Store Connect account. Do not reuse another project’s keys, bundle IDs, or certificates.

This public repository does **not** contain App Store Connect secrets, `.p8` files, provisioning profiles, QUL Quran text, the IndoPak Nastaleeq font, or Mushaf page scans.

## Checklist

### 1. Merge to `main`

GitHub Actions runs most reliably from the default branch. Merge the TestFlight/CI work to `main` before relying on the workflows.

### 2. Apple Developer and App Store Connect

In your own account:

1. Register a **globally unique** bundle ID (for example `com.yourname.indopakmushaf`). `com.quranindopak.app` is only the project default and may already be taken.
2. Create the app listing in App Store Connect. Suggested name: **IndoPak Mushaf**. Use the same bundle ID.
3. Create a dedicated App Store Connect API key with the **App Manager** or **Admin** role:
   - App Store Connect → Users and Access → Integrations → App Store Connect API
   - Download the `.p8` once. Note the **Key ID** and **Issuer ID**.
4. Note your 10-character **Team ID** from the Apple Developer membership page.

### 3. GitHub Actions secrets and variables

Repository → **Settings → Secrets and variables → Actions**.

**Secrets** (required):

| Name | Value |
| --- | --- |
| `ASC_KEY_ID` | App Store Connect API Key ID |
| `ASC_ISSUER_ID` | App Store Connect Issuer ID |
| `ASC_KEY_P8` | Contents of the `.p8` file, either raw PEM or base64 |
| `APPLE_TEAM_ID` | Your Apple Developer Team ID |

**Variable** (optional):

| Name | Value |
| --- | --- |
| `IOS_BUNDLE_ID` | Your unique bundle ID. If unset, the workflow uses `com.quranindopak.app`. |

Never commit these values.

### 4. Run the upload and install

1. Open the **Actions** tab → **TestFlight** → **Run workflow**. Optionally set `marketing_version` (for example `0.1.0`).
2. Or push a tag such as `v0.1.0`. The workflow strips the leading `v` for `MARKETING_VERSION`.
3. Each run sets `CURRENT_PROJECT_VERSION` to `github.run_number`, so every upload has a unique build number.
4. After App Store Connect finishes processing, open TestFlight, add yourself as an **Internal Tester**, and install the build.

The workflow retains the signed `.ipa` as a 14-day Actions artifact.

### 5. What the first TestFlight build contains

Without the manual QUL ingest step, the app opens cleanly and shows empty states for Unicode text and page-image mode. That is expected.

Before adding real text, fonts, or scans to a public repo or a commercial build, re-read `docs/DATA_SOURCES.md`:

- QUL IndoPak layout is CC BY 4.0; the printed Taj Company Mushaf and scans are not.
- IndoPak Nastaleeq script and font are Sadaqa-e-Jaria: free apps with no ads and no paywall, with credit; commercial use needs written permission.

## Workflows

- `.github/workflows/ci.yml` — Linux `swift test` plus an unsigned iOS Simulator build on `macos-latest`.
- `.github/workflows/testflight.yml` — archive, export, and TestFlight upload on `workflow_dispatch` or `v*` tags.

Export uses `method: app-store-connect` (the current Xcode name for App Store / TestFlight distribution) and automatic/cloud-managed signing with the App Store Connect API key.
