# dummy_login

A standalone Flutter **web** login page with **Google Analytics 4 (GA4)** and **Google Tag Manager (GTM)** event tracking.
No backend: login is checked locally against dummy credentials.

| | |
|---|---|
| Demo email | `demo@example.com` |
| Demo password | `Password@123` |

## Project layout

```
web/index.html                      GTM + GA4 snippets, TRACKING_CONFIG (put your IDs here), window.trackEvent()
lib/main.dart                       entry point
lib/app.dart                        MaterialApp, login <-> home switch
lib/analytics/analytics_service.dart  AnalyticsService interface + event names
lib/analytics/web_analytics.dart    sends events to window.trackEvent (JS interop)
lib/screens/login_screen.dart       responsive login UI + tracking calls
lib/screens/home_screen.dart        post-login page, lists events fired this session
test/login_test.dart                widget tests asserting the event sequences
firebase.json                       Firebase Hosting config (SPA rewrite)
```

## Run locally

Requires Flutter (developed with 3.50.1, web enabled).

```bash
cd dummy_login
flutter pub get
flutter run -d chrome        # dev
flutter test                 # unit/widget tests
flutter build web --release  # output in build/web
```

The app works with the placeholder IDs; tracking tools are simply skipped until you set real IDs.
With `DEBUG: true`, every event is also printed in the browser console as `[analytics] <name> {params}`.

## Events tracked

| Event | When |
|---|---|
| `page_view` | Login screen shown (params `page_title`, `page_location`) |
| `login_button_click` | Login button pressed (or Enter in password field) |
| `login_validation_error` | Form validation failed |
| `login_attempt` | Valid form submitted |
| `login_success` | Demo credentials matched |
| `login_failure` | Credentials wrong (`error_reason`) |
| `password_visibility_toggle` | Eye icon clicked (`visible`) |
| `logout` | Logout clicked |

Never send real emails/passwords as event parameters (PII); this app only sends `method`, etc.

## Configure GA4 (get the Measurement ID)

1. Go to <https://analytics.google.com> and sign in.
2. **Admin** (gear, bottom-left) -> **Create** -> **Account** (then **Property**). Fill in names, time zone, currency.
3. Choose business details, then **Create**.
4. Under **Data collection and modification -> Data streams** choose **Add stream -> Web**. Enter your site URL (the hosted URL, or `localhost` while testing) and a name.
5. Open the stream. The **Measurement ID** (`G-XXXXXXXXXX`) is at the top right.
6. Paste it in `web/index.html`: `GA4_ID: 'G-XXXXXXXXXX'`.

Verify: **Admin -> DebugView** (needs debug mode, see below) or **Reports -> Realtime**. Custom events like `login_success` appear in Realtime within a minute.
To use DebugView, install the "Google Analytics Debugger" Chrome extension, then reload the app.

## Configure GTM (get the Container ID)

1. Go to <https://tagmanager.google.com> -> **Create Account** -> add container name, target platform **Web**.
2. The **Container ID** (`GTM-XXXXXXX`) shows at the top of the workspace (and in the install snippet).
3. Put it in `web/index.html`: `GTM_ID: 'GTM-XXXXXXX'`, and also replace `GTM-XXXXXXX` in the `<noscript>` iframe.

The app pushes `{ event: 'login_success', method: 'email' }` to `window.dataLayer`. In GTM:

1. **Triggers -> New -> Custom Event**; Event name `login_success` (repeat for each event above, or use *regex matching* with `login_.*|page_view|logout|password_visibility_toggle`).
2. **Tags -> New -> Google Tag**: Tag ID = your `G-...` ID, trigger **Initialization - All Pages**.
3. **Tags -> New -> Google Analytics: GA4 Event**: Configuration tag = the Google Tag above, Event Name = `{{Event}}` (built-in variable), trigger = the Custom Event trigger(s).
4. Click **Preview**, enter your app URL, and interact; Tag Assistant shows each event and the tags that fired. Then **Submit -> Publish**.

### Avoid double counting
`GA4_DIRECT` in `web/index.html` controls how GA4 receives events:
* `true` (default): GA4 is loaded directly by gtag.js. If you *also* create GA4 tags in GTM, events are counted twice. Then use GTM for non-GA tags only.
* `false`: GA4 is expected to be configured **inside GTM** (steps above). Use this if you want GTM to own all tags.
Pick one route for GA4.

## Verify tracking

1. Open the app with DevTools console: you should see `[analytics] page_view ...`; click Login and see the other events.
2. In console run `dataLayer` to inspect everything pushed.
3. Network tab: filter `collect` to see GA4 hits (requires a real `G-` ID).
4. Log in successfully: the home page lists events fired in this session.
5. `flutter test` asserts the exact event sequence for: load, empty submit, wrong password, correct login + logout.

## Deploy to Firebase Hosting (free)

```bash
npm install -g firebase-tools
firebase login
firebase projects:create YOUR-UNIQUE-ID        # or create in https://console.firebase.google.com
cp .firebaserc.example .firebaserc             # edit project id
flutter build web --release
firebase deploy --only hosting
```
The CLI prints the live URL: `https://YOUR-PROJECT-ID.web.app`.
Other free options: Netlify (drag `build/web` onto app.netlify.com/drop), GitHub Pages (build with `--base-href /REPO_NAME/`), Cloudflare Pages.
After deploying, add the live domain to your GA4 web stream if you used a different URL there.

## Deploy to Netlify (no Firebase, easiest)

1. `flutter build web --release`
2. Open <https://app.netlify.com/drop> (sign up free if asked).
3. Drag the `build/web` folder (or `dummy_login_web.zip`, after unzipping) onto the page.
4. Netlify returns a public URL like `https://random-name.netlify.app`. Rename it under Site configuration -> Change site name.
