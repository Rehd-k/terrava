# Publishing Terrava on Google Play

The app code is ready. These steps need your accounts, servers, or decisions,
so they cannot be done from the code. Do them in order.

Android package name: `app.terrava`. It can never change after the first
upload. If you want a different one, change `namespace` and `applicationId`
in `android/app/build.gradle.kts` and the folder/package of
`android/app/src/main/kotlin/app/terrava/MainActivity.kt` **before** step 6.

---

## 1. Create the upload key (once, keep it forever)

Run in PowerShell from the `terrava` folder (`keytool` ships with Android Studio):

```powershell
& "C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe" -genkeypair -v `
  -keystore "$env:USERPROFILE\terrava-upload.jks" `
  -storetype JKS -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

Choose a strong password and answer the questions. Then create
`android/key.properties` (it is gitignored):

```properties
storePassword=YOUR_PASSWORD
keyPassword=YOUR_PASSWORD
keyAlias=upload
storeFile=C:/Users/Rhed/terrava-upload.jks
```

Back up `terrava-upload.jks` and the password somewhere safe (password
manager + cloud drive). If you lose it you must ask Google to reset the key.

Print its fingerprints, you need them in steps 3 and 5:

```powershell
& "C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe" -list -v `
  -keystore "$env:USERPROFILE\terrava-upload.jks" -alias upload
```

## 2. Put the backend and website online (HTTPS)

Release builds cannot talk to `http://172.24.192.1:3000`. You need:

- `terrava_backend` deployed at a public **https** URL (for example
  `https://api.terrava.app`), including the new `DELETE /users/me` endpoint.
  No database migration is needed for it.
- `terrava_web` deployed at a public **https** URL (for example
  `https://share.terrava.app`) with these environment variables:
  - `NEXT_PUBLIC_API_BASE_URL` = your API URL
  - `NEXT_PUBLIC_SHARE_BASE_URL` = the web URL
  - `NEXT_PUBLIC_ANDROID_PLAY_STORE_URL=https://play.google.com/store/apps/details?id=app.terrava`
  - `NEXT_PUBLIC_SUPPORT_EMAIL` = a real inbox you read
  - `ANDROID_PACKAGE_NAME=app.terrava`
  - `ANDROID_SHA256_CERT_FINGERPRINTS` = the **App signing key** SHA-256
    from Play Console (step 6), plus your upload key SHA-256, comma separated.

Check that `https://YOUR_WEB/privacy` and `https://YOUR_WEB/delete-account` open.

## 3. Google Sign-In for Android

In [Google Cloud Console](https://console.cloud.google.com/apis/credentials),
in the same project as your existing Web client:

1. Create credentials → OAuth client ID → **Android**.
2. Package name `app.terrava`, SHA-1 = your upload key SHA-1 (step 1).
3. After step 6, create a second Android client with the **App signing key**
   SHA-1 from Play Console → Setup → App signing. Without it, Google sign-in
   fails for people who install from Play.
4. OAuth consent screen: set it to **In production**, add the privacy policy URL.

Sign in with Apple on Android is optional. If `APPLE_SERVICE_ID` and
`APPLE_REDIRECT_URI` are empty, the app now hides the Apple button on Android.

## 4. Fill `terrava/.env` with production values

```
API_BASE_URL=https://api.terrava.app
MAPBOX_ACCESS_TOKEN=pk....
GOOGLE_WEB_CLIENT_ID=....apps.googleusercontent.com
SHARE_BASE_URL=https://share.terrava.app
ANDROID_PLAY_STORE_URL=https://play.google.com/store/apps/details?id=app.terrava
```

`.env` is bundled inside the app, so anyone can read it. Only put public
values there (Mapbox `pk.` token, OAuth client IDs, URLs), never secrets.
In the Mapbox dashboard, restrict the token's URLs/apps if possible.

## 5. Build the release bundle

```powershell
powershell -ExecutionPolicy Bypass -File tool/build_play_release.ps1
```

The script refuses to build if the key or the production URLs are missing.
Output: `build/app/outputs/bundle/release/app-release.aab`.
Keep the `build/symbols` folder for each release (crash report decoding).

For every later update, raise the version in `pubspec.yaml`
(`1.0.0+1` → `1.0.1+2`; the number after `+` must always go up).

## 6. Play Console

1. Create a developer account at <https://play.google.com/console>
   (one-time 25 USD, identity verification can take a few days).
2. **Create app**: name `Terrava`, App, Free, accept declarations.
3. **Testing → Internal testing → Create release**: upload the `.aab`,
   accept Play App Signing. Add your own Gmail as a tester and install it.
4. Copy the App signing key SHA-1/SHA-256 (Setup → App signing) into
   steps 2 and 3.

### Store listing (Grow → Store presence → Main store listing)
- Texts: copy from `store/listing.md`.
- App icon 512×512: `store/play-store-icon-512.png`.
- Feature graphic 1024×500: **still needed** (Canva/Figma, logo on brand green `#1A4023`).
- Phone screenshots: **still needed**, 2–8 images, take them on a phone or
  emulator (map, listing detail, messages, saved, create listing).

### App content (Policy → App content)
| Section | Answer |
|---|---|
| Privacy policy | `https://YOUR_WEB/privacy` |
| Ads | No ads |
| App access | Some features need login → give the reviewer a test email + password that works on your live API |
| Content rating | Fill the questionnaire; category "Reference, News, or Educational"/"Social" as applicable. Users can message each other and share location → answer Yes to user interaction |
| Target audience | 18 and over |
| News app | No |
| Data safety | See table below |
| Account deletion | `https://YOUR_WEB/delete-account` |
| Government / financial / health | No |

### Data safety answers
Data is encrypted in transit: **Yes**. Users can request deletion: **Yes**.

| Data type | Collected | Shared | Purpose | Optional? |
|---|---|---|---|---|
| Name, Email, Phone number | Yes | No | Account management, App functionality | Phone optional |
| User IDs | Yes | No | Account management | Required |
| Approximate & precise location | Yes | No | App functionality (map near you) | Optional |
| Photos and videos | Yes | No | App functionality (listing media) | Optional |
| Messages (other in-app messages) | Yes | No | App functionality | Optional |
| App interactions (views, searches, saved) | Yes | No | App functionality, Analytics | Required |

Mapbox (map provider) is a service provider acting for you, which Play does
not count as "sharing".

## 7. Closed test, then production

New **personal** developer accounts must run a closed test with at least
**12 testers for 14 continuous days** before Production unlocks. Create a
closed track, add tester emails (Google Group is easiest), share the opt-in
link, and keep them installed for 14 days. Then apply for production access
and promote the release.

Organisation accounts skip this and can go to Production after review.
