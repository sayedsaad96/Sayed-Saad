# Sayed Saad — Portfolio (`sayed_saad_portfolio`)

Bilingual (English LTR & Arabic RTL) personal portfolio built with Flutter Web, `material_ui`, `go_router`, and `flutter_riverpod`.

## Routes

- `/` — Home spread with fragment anchors (`#work`, `#services`, `#about`, `#expertise`, `#process`, `#contact`)
- `/work` — Complete project index grouped into Published on Google Play and In development
- `/work/:slug` — Individual project case study (`talia-quran`, `annex-group`, `taskloom`, `talentedin`, `mini-business-os`)
- Unknown paths — Bilingual 404 screen with navigation back to `/` and `/work`

Cold loads such as `/#services` keep their fragment through the web URL strategy and scroll to the matching section after the first frame; route paths and query strings stay path-based.

## Local Development

```sh
flutter pub get
flutter gen-l10n
flutter analyze --no-pub
flutter test --no-pub
flutter run -d chrome
```

## Production Build (`tool/build_web.dart`)

Use `tool/build_web.dart` to compile `build/web`, inject canonical/Open Graph URLs when `--site-url` is provided, and emit `build/web/404.html` (noindex SPA fallback), `build/web/robots.txt`, and `build/web/sitemap.xml`:

```sh
dart run tool/build_web.dart \
  --site-url=https://sayedsaad.example \
  --contact-endpoint=https://form.example/submit
```

The sitemap covers the home page, `/work`, and every case study. It is only written when `--site-url` is set, so a local build never publishes placeholder URLs. `test/unit/build_web_test.dart` keeps the sitemap slug list in sync with `portfolioProjects`.


### GitHub Pages

Pushing to `main` runs `.github/workflows/pages.yml`, which builds with `--base-href=/Sayed-Saad/` (project sites are served from a subpath, so assets and routes need the prefix) plus `--site-url=https://sayedsaad96.github.io/Sayed-Saad`, and deploys `build/web` with the official Pages actions. Live site: <https://sayedsaad96.github.io/Sayed-Saad/>. The build tool derives the router's `APP_BASE_PATH` define from `--base-href`; root deployments (Vercel, local) omit both and keep working at `/`.

### Supported `--dart-define` Flags

No secrets are placed in `--dart-define` values because defines are compiled into the public web bundle.

| Define | Default | Empty / omitted behaviour |
|---|---|---|
| `SITE_URL` | unset | No `<link rel="canonical">` or `og:url` emitted |
| `CONTACT_ENDPOINT_URL` | unset | Defaults to the FormSubmit relay for `CONTACT_EMAIL` (see activation note below); the form is disabled only when no explicit endpoint is set and `CONTACT_EMAIL` is empty |
| `CONTACT_EMAIL` | `sayedsaad.dev@gmail.com` | Email link and copy button hidden when explicitly set to `""`; with no explicit endpoint the inquiry form is disabled too |
| `WHATSAPP_NUMBER` | `201114475758` | Hidden when explicitly set to `""`; expects digits only (7–15 digits, opened as `https://wa.me/...`) |
| `LINKEDIN_URL` | `https://linkedin.com/in/sayed-saad-173642365` | Hidden when empty |
| `GITHUB_URL` | `https://github.com/sayedsaad96/` | Hidden when empty |
| `GOOGLE_PLAY_URL` | `https://play.google.com/store/apps/developer?id=El-Sayed+Saad` | Hidden when empty |
| `CV_URL` | unset | Hidden |
| `ANALYTICS_ENDPOINT_URL` | unset | Analytics disabled; no requests leave the page |
| `DEFAULT_LOCALE` | `auto` | Follows saved localStorage choice first, then browser language (`ar` or `en`) |

Invalid values (for example non-`https://` URLs or non-digit WhatsApp numbers) fail fast assertions in debug mode and disable the field in release builds.

### One-Time Activation (default FormSubmit relay)

With no explicit `CONTACT_ENDPOINT_URL`, submissions are relayed by [FormSubmit](https://formsubmit.co) to `CONTACT_EMAIL` at `https://formsubmit.co/ajax/<email>`. FormSubmit requires a **one-time activation per address**: the first submission is rejected with `{"success": "false", "message": "This form needs Activation..."}` and FormSubmit emails an **Activate Form** link to `CONTACT_EMAIL`. Open that email (check spam/junk if it does not arrive) and click the link once — submissions are delivered to that inbox from then on, with the visitor set as `_replyto` so replies go straight to them. To trigger the activation email on demand, submit the inquiry form once. Until activation completes, the UI shows the error banner with **Retry** plus **Send by email instead** and **Send via WhatsApp instead** fallbacks that open prefilled drafts to the owner, so no inquiry is lost.

## Contact Endpoint Contract

When `CONTACT_ENDPOINT_URL` is configured, submissions send a JSON `POST` request:

```json
{
  "name": "Sender Name",
  "email": "sender@example.com",
  "projectType": "mobile | web | mvp | business | other",
  "message": "Project brief...",
  "locale": "en | ar"
}
```

Requirements for the receiving endpoint:
1. Serve over `https://` with valid CORS headers (`Access-Control-Allow-Origin`, `Content-Type` in `Access-Control-Allow-Headers`) for your portfolio origin.
2. Return any `2xx` HTTP status on accepted delivery; non-2xx responses surface an actionable retry/email error in the UI. Note FormSubmit can answer `200` with `{"success": "false"}` (e.g. before activation); the client treats that as a failed submission, not a delivery.
3. Enforce server-side rate limiting, payload size limits, and spam/bot protection (the client adds an accessible-hidden honeypot field, which is not a substitute for server validation).

## Analytics (optional, privacy-conscious)

`ANALYTICS_ENDPOINT_URL` is unset by default. When set, the app POSTs one JSON object per event to that endpoint — page views, CTA clicks, form submission status, external link clicks, and language changes. Payloads contain product facts only (route, locale, CTA name, project slug, project type); they never include form field contents, names, email addresses, cookies, or third-party scripts. A dropped analytics request never affects the UI. Build it with `--analytics-endpoint=https://events.example/collect` or `--dart-define=ANALYTICS_ENDPOINT_URL=...`.

## Hosting & SEO Notes

- `tool/build_web.dart` emits `robots.txt` and `sitemap.xml` when `SITE_URL` is set, and writes `404.html` with `noindex, follow` so unknown paths never compete with real routes. The app removes `noindex` after it resolves a valid deep link.
- Static hosting templates live in `web/_redirects`, `web/_headers`, and `vercel.json`.
- Flutter Web renders application UI to a canvas; crawlers that do not execute JS or read canvas rely on the semantic HTML fallback and JSON-LD in `web/index.html`. Prerendering is outside the scope of this project.
