# Deep link setup for momsmilk.app (for the website team)

App links in use:
- https://momsmilk.app/product/{listingId}
- https://momsmilk.app/seller/{userId}

## 1. Verification files
Serve both over HTTPS at the root domain, no redirect, `Content-Type: application/json`:
- `/.well-known/assetlinks.json`            (Android)  -> .well-known/assetlinks.json
- `/.well-known/apple-app-site-association` (iOS, no .json extension) -> apple-app-site-association

In Next.js put them in `public/.well-known/`. For the iOS file add this in next.config.js:

    async headers() {
      return [{
        source: '/.well-known/apple-app-site-association',
        headers: [{ key: 'Content-Type', value: 'application/json' }],
      }];
    }

## 2. Android fingerprint (must be filled by the app owner)
assetlinks.json holds the upload-key SHA-256. If the app uses Google Play App Signing,
ADD the "App signing key certificate" SHA-256 from Play Console
(Setup > App signing) as a second entry in `sha256_cert_fingerprints`.

## 3. Web pages
Users without the app land here. Templates in `nextjs-pages/` (app router):
- `product/[id]/page.tsx`
- `seller/[id]/page.tsx`
Fill in the real Play Store / App Store URLs (marked TODO) and confirm the API
endpoint is readable without login (otherwise show a generic page).

## 4. iOS
Apple Developer portal > Identifiers > com.momsmilk.app > enable "Associated Domains".

## 5. Test (release / Play build, not debug)
- Android: `adb shell pm get-app-links com.app.momsmilk` should show momsmilk.app as verified.
- Open https://momsmilk.app/product/83 from Notes/WhatsApp: should open the app.
