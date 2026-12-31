# Publishing Terra on Google Play

Android package name: `com.theterrang.terra`. It can never change after the
first upload.

Builds come from Codemagic (`codemagic.yaml`, workflow **android-release**),
or locally with `tool/build_play_release.ps1`.

---

## 1. Create the upload key (once, keep it forever)

Run in PowerShell from the `terrava` folder (`keytool` ships with Android Studio):

```powershell
& "C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe" -genkeypair -v `
  -keystore "$env:USERPROFILE\terra-upload.jks" `
  -storetype JKS -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

Back up `terra-upload.jks` and its password (password manager + cloud
drive). If you lose it you must ask Google to reset the key.

For local builds, create `android/key.properties` (gitignored):

```properties
storePassword=YOUR_PASSWORD
keyPassword=YOUR_PASSWORD
keyAlias=upload
storeFile=C:/Users/Rhed/terra-upload.jks
```

Print the fingerprints (needed in steps 3 and 5):

```powershell
& "C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe" -list -v `
  -keystore "$env:USERPROFILE\terra-upload.jks" -alias upload
```

## 2. Backend and website online

Follow `../deploy/DEPLOY.md` so that `https://api.theterrang.com/health`
and `https://theterrang.com/privacy` both work.

## 3. Google Sign-In for Android

In [Google Cloud Console](https://console.cloud.google.com/apis/credentials),
in the same project as your Web client:

1. Create credentials > OAuth client ID > **Android**: package
   `com.theterrang.terra`, SHA-1 = upload key SHA-1 (step 1).
2. After the first Play upload, create a second Android client with the
   **App signing key** SHA-1 from Play Console > Setup > App signing.
   Without it, Google sign-in fails for people who install from Play.
3. OAuth consent screen: app name **Terra**, privacy policy
   `https://theterrang.com/privacy`, set to **In production**.
4. Put the Web client ID in the API's `GOOGLE_CLIENT_IDS` and in the
   Codemagic `terra_app_env` group as `GOOGLE_WEB_CLIENT_ID`.

## 4. Codemagic (Android)

1. Sign up at <https://codemagic.io> with GitHub and add the `terrava` repo.
2. Teams > Code signing identities > Android keystores: upload
   `terra-upload.jks` with reference name **`terra_upload_key`**.
3. Teams > Global variables: group **`terra_app_env`** with
   `MAPBOX_ACCESS_TOKEN` (pk.), `GOOGLE_WEB_CLIENT_ID`,
   `GOOGLE_IOS_CLIENT_ID`, `APPLE_SERVICE_ID`, `APPLE_REDIRECT_URI`,
   `IOS_APP_STORE_URL`.
4. Play Console publishing access: in Google Cloud create a service account,
   create a JSON key, then in Play Console > Users and permissions invite the
   service account email with **Release** permissions for Terra. Save the JSON
   as `GCLOUD_SERVICE_ACCOUNT_CREDENTIALS` (secure) in group
   **`google_play`**.
5. Start the **android-release** workflow. It writes `.env`, runs tests,
   builds a signed `.aab`, and uploads it to the internal testing track as a
   draft.

Google requires the **very first** `.aab` to be uploaded by hand in Play
Console (step 6.3). Download it from the Codemagic build artifacts.

Local alternative:

```powershell
powershell -ExecutionPolicy Bypass -File tool/build_play_release.ps1
```

Output: `build/app/outputs/bundle/release/app-release.aab`.

## 5. App Links (share links open the app)

Set these on the website server (`deploy/.env`) and restart `web`:

- `ANDROID_PACKAGE_NAME=com.theterrang.terra`
- `ANDROID_SHA256_CERT_FINGERPRINTS` = App signing key SHA-256 (Play Console
  > Setup > App signing) **and** upload key SHA-256, comma separated.

Check `https://theterrang.com/.well-known/assetlinks.json`.

## 6. Play Console

1. Create a developer account at <https://play.google.com/console>.
2. **Create app**: name `Terra`, App, Free, accept declarations.
3. **Testing > Internal testing > Create release**: upload the first `.aab`,
   accept Play App Signing, add your Gmail as a tester.
4. Copy the App signing key SHA-1/SHA-256 into steps 3 and 5.

### Store listing
- Texts: `store/listing.md`.
- App icon 512x512: `store/play-store-icon-512.png`.
- Feature graphic 1024x500: **still needed** (logo on brand green `#1A4023`).
- Phone screenshots: **still needed**, 2-8 images (map, listing detail,
  messages, saved, create listing).

### App content (Policy > App content)
| Section | Answer |
|---|---|
| Privacy policy | `https://theterrang.com/privacy` |
| Ads | No ads |
| App access | Some features need login: give the reviewer a test email + password that works on the live API |
| Content rating | Fill the questionnaire. Users can message each other: answer Yes to user interaction |
| Target audience | 18 and over |
| Child safety standards | `https://theterrang.com/child-safety`, contact `support@theterrang.com` |
| News app | No |
| Data safety | See table below |
| Account deletion | `https://theterrang.com/delete-account` |
| Government / financial / health | No |

### Data safety answers
Data is encrypted in transit: **Yes**. Users can request deletion: **Yes**.

| Data type | Collected | Shared | Purpose | Optional? |
|---|---|---|---|---|
| Name, Email, Phone number | Yes | No | Account management, App functionality | Phone optional |
| User IDs | Yes | No | Account management | Required |
| Approximate & precise location | Yes | No | App functionality | Optional |
| Photos | Yes | No | App functionality (listing media) | Optional |
| Messages (other in-app messages) | Yes | No | App functionality | Optional |
| App interactions (views, saved) | Yes | No | App functionality, Analytics | Required |
| In-app search history (search terms, filters, result counts) | Yes | No | App functionality, Analytics | Required |

Service providers (Mapbox, ImageKit, hosting) act on your behalf, which Play
does not count as sharing.

## 7. Closed test, then production

New **personal** developer accounts must run a closed test with at least
**12 testers for 14 continuous days** before Production unlocks.
Organisation accounts skip this.

For every update, raise the version name in `pubspec.yaml` (`1.0.0` ->
`1.0.1`). Codemagic sets the build number automatically.
