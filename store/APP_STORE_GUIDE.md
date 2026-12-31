# Publishing Terra on the App Store

Bundle ID: `com.theterrang.terra`. iOS builds need macOS, so they run on
Codemagic (`codemagic.yaml`, workflow **ios-release**) and upload straight
to TestFlight.

## 1. Apple Developer account

Enroll at <https://developer.apple.com/programs/> (99 USD/year). An
organisation account needs a D-U-N-S number and shows your company name on
the App Store. Note your **Team ID** (Membership details).

## 2. App ID and capabilities

[Certificates, Identifiers & Profiles](https://developer.apple.com/account/resources/identifiers/list)
> Identifiers > + > App IDs > App:

- Description: `Terra`
- Bundle ID (explicit): `com.theterrang.terra`
- Capabilities: **Sign in with Apple** and **Associated Domains**

Codemagic creates the distribution certificate and provisioning profile.

## 3. App Store Connect record

[App Store Connect](https://appstoreconnect.apple.com) > Apps > + > New App:

- Platform iOS, name `Terra: Homes & Land Map`, primary language English,
  bundle ID `com.theterrang.terra`, SKU `terra-ios`.

## 4. App Store Connect API key (for Codemagic)

App Store Connect > Users and Access > Integrations > App Store Connect API >
Team Keys > + : name `Codemagic`, access **App Manager**. Download the
`.p8` file (only once) and note the **Issuer ID** and **Key ID**.

In Codemagic: Teams > Integrations > Developer Portal > Connect, name it
**`Terra ASC`**, and enter the Issuer ID, Key ID and `.p8` file.

## 5. Google Sign-In on iOS

Google Cloud Console > Credentials > Create OAuth client ID > **iOS**, bundle
ID `com.theterrang.terra`. Add the client ID:

- Codemagic group `terra_app_env`: `GOOGLE_IOS_CLIENT_ID`. The build adds the
  reversed client ID URL scheme to `Info.plist` automatically.
- API `GOOGLE_CLIENT_IDS`: Web client ID **and** iOS client ID, comma separated.

Without it the Google button is hidden on iOS. Sign in with Apple works
without extra setup; keep `APPLE_CLIENT_IDS=com.theterrang.terra` on the API.

## 6. Universal Links (share links open the app)

On the website server set `IOS_TEAM_ID=YOUR_TEAM_ID` in `deploy/.env` and
restart `web`. Check that
`https://theterrang.com/.well-known/apple-app-site-association` shows
`YOUR_TEAM_ID.com.theterrang.terra`.

## 7. Build

In Codemagic, start **ios-release**. It writes `.env` from `terra_app_env`,
runs tests, builds and signs the IPA, and uploads it to TestFlight. Install
it on your iPhone with the TestFlight app (App Store Connect > TestFlight >
Internal Testing, add yourself).

## 8. App Store listing

App Store Connect > your app > App Store tab. Texts are in `store/listing.md`.

| Field | Value |
|---|---|
| Privacy Policy URL | `https://theterrang.com/privacy` |
| Support URL | `https://theterrang.com/support` |
| Marketing URL | `https://theterrang.com` |
| License Agreement | Custom EULA: paste or link `https://theterrang.com/terms` |
| Category | Lifestyle (secondary: Navigation) |
| Age rating | Answer the questionnaire; users can message each other (unrestricted web access: No). Expect 17+ or 18+ for user-generated content |
| Price | Free |
| Copyright | `2026 Terra` (or your company name) |

Screenshots: **still needed**, 6.9" iPhone (1320x2868) at minimum, 3-10
images. iPad screenshots are needed only if you keep iPad support.
App icon: `store/app-store-icon-1024.png` (already in the build).

## 9. App Privacy (nutrition labels)

App Store Connect > App Privacy. Tracking: **No**. Collected data, all
**linked to the user**, none used for tracking:

| Data | Purpose |
|---|---|
| Name, Email Address, Phone Number | App Functionality |
| User ID | App Functionality |
| Precise Location | App Functionality |
| Photos or Videos | App Functionality |
| Emails or Text Messages (in-app messages) | App Functionality |
| Product Interaction | App Functionality, Analytics |
| Search History | App Functionality |

This matches `ios/Runner/PrivacyInfo.xcprivacy`.

## 10. App Review information

- **Sign-in required**: give a demo account (email + password) that works on
  `https://api.theterrang.com`. Make it a verified lister so the reviewer can
  see listing creation.
- **Notes**: "Terra is a map-first real estate marketplace. Listing creation
  asks the user to be at the property (location check). Location is used only
  while the app is open. Users can delete their account in Profile > Delete
  account. Listings are reviewed by our team before they go live. Users can
  report a listing (bottom of the listing page), report or block a member
  (menu in a chat, on an agent profile, or on a roommate profile), and report
  a message (press and hold it). Blocked people can be managed in Profile >
  Blocked people. Reports reach our staff console and are reviewed within 24
  hours."
- Contact: your name, phone, `support@theterrang.com`.

## 11. User-generated content (guideline 1.2)

Apple requires apps with user content to have Terms that forbid abuse, a way
to report content, a way to block users, and a team that acts on reports
within 24 hours. Terra covers this:

- Terms with zero tolerance: `https://theterrang.com/terms`, linked from
  sign-up and Profile.
- In-app reporting for listings, members and messages, plus the existing
  roommate report.
- Blocking: a blocked person can't message you, and the chat leaves your
  inbox.
- Staff queue: `https://theterrang.com/staff/reports`. Check it daily, suspend
  the listing or user from their page, then mark the report actioned.

## Updates

Raise the version name in `pubspec.yaml` (`1.0.0` -> `1.0.1`) for each App
Store release. Codemagic sets the build number automatically.
