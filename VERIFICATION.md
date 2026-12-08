# Verification Record — `sayed_saad_portfolio`

**Date:** 2026-12-04, updated 2026-12-08
**Project:** `d:\Flutter\sayed_saad_portfolio`  
**Plan of Record:** [PLAN.md](PLAN.md)  
**Progress Log:** [PROGRESS.md](PROGRESS.md)

## 1. Static Analysis & Automated Tests

Ran after all source, asset, router, and shell edits:

```powershell
flutter analyze --no-pub --fatal-infos --fatal-warnings
# -> Analyzing sayed_saad_portfolio...
# -> No issues found! (exit code 0)

flutter test --no-pub
# -> 00:35 +48: All tests passed! (exit code 0)
```

### Automated Test Coverage (48 passing test cases across 14 files)

| File | Verified Behaviour |
|---|---|
| [tokens_test.dart](test/unit/tokens_test.dart) | WCAG AA contrast (`>= 4.5:1`) for all palette pairs (`forest`, `forestDeep`, `forestElevated`, `limestone`, `limestoneCard`, `limestoneDeep`, `sand`, `nile`, error/success on light & dark) |
| [site_config_test.dart](test/unit/site_config_test.dart) | `--dart-define` defaults, empty-string channel hiding, HTTPS URL / email / digit-only WhatsApp parsing, canonical URI derivation, analytics endpoint disabled by default and enabled only from an HTTPS endpoint, debug assertions on malformed inputs |
| [analytics_test.dart](test/unit/analytics_test.dart) | No events sent when analytics is disabled; enabled events contain product metadata only (route, locale, CTA, project slug/type) and no form personal data |
| [locale_controller_test.dart](test/unit/locale_controller_test.dart) | Initial locale precedence (persisted choice → browser Arabic on `auto` → EN fallback), toggle persistence |
| [content_and_l10n_test.dart](test/unit/content_and_l10n_test.dart) | Full EN/AR ARB key parity and non-empty strings, unique project slugs, HTTPS links, existing WebP assets (`14` project screens + `heroTaliaScreenshotAsset`), wording guard (no fabricated results or forbidden phrasing), published Google Play link requirements, bilingual problem/audience/objectives/engineering-decision/outcome fields for every project, and exactly six service areas |
| [contact_controller_test.dart](test/unit/contact_controller_test.dart) | Validation error codes, short-circuit when `CONTACT_ENDPOINT_URL` is empty or honeypot is non-empty, `2xx` success / error / reset state transitions with fake repository |
| [build_web_test.dart](test/unit/build_web_test.dart) | `processBuiltIndexHtml` canonical/OG/JSON-LD URL injection when `--site-url` is supplied and placeholder removal when unset; `robots.txt` and sitemap emission for home, `/work`, and every case study; sitemap slug sync with `portfolioProjects`; noindex 404 shell without a canonical link |
| [app_router_test.dart](test/unit/app_router_test.dart) | Browser URL → router location round-trip keeps paths and fragments (`/`, `/work`, `/work/talia-quran#overview`, `/#contact`, absolute URLs) and normalises empty paths/fragments to `/` |
| [a11y_and_motion_test.dart](test/widget/a11y_and_motion_test.dart) | First `Tab` targets Skip link, phone-width header hides the inline locale switch and keeps it in the compact menu, compact nav overlay closes on `Escape`, `HeroReveal` & `ScrollReveal` omit `Transform`/`Opacity` wrappers under `MediaQuery(disableAnimations: true)` |
| [contact_form_widget_test.dart](test/widget/contact_form_widget_test.dart) | Disabled-by-default notice with copyable email fallback (`0` repo calls on tap), enabled empty-field validation, error banner + retry + `2xx` success flow with fake repository |
| [navigation_and_pages_test.dart](test/widget/navigation_and_pages_test.dart) | Service action selects `InquiryProjectType.business` and scrolls smoothly to `#contact`, cold-load `initialLocation: '/#contact'` lands on the contact section, `/work` index, `/work/talia-quran`, unknown slug, and `/totally-missing-route` 404 render cleanly |
| [motion_test.dart](test/widget/motion_test.dart) | Ambient motion loops respect the ambient-motion scope and reduced-motion settings; reveals settle and shed temporary wrappers |
| [responsive_locales_test.dart](test/widget/responsive_locales_test.dart) | Overflow-free rendering across EN LTR & AR RTL at `390×844`, `768×1024`, `1024×900`, `1440×900` (`1.0×`), and `200%` text scale (`2.0×`) at `390×844` and `1440×900` |

## 2. Release Web Build

Built with the production GitHub Pages flags:

```powershell
dart run tool/build_web.dart --no-pub --base-href=/Sayed-Saad/ --site-url=https://sayedsaad96.github.io/Sayed-Saad
# -> √ Built build\web
# -> Wasm dry run succeeded.
# -> Finalized build/web\index.html, wrote build/web\404.html, build/web\robots.txt and build/web\sitemap.xml for https://sayedsaad96.github.io/Sayed-Saad.
```

Verified output:

- `robots.txt` allows crawling and references `https://sayedsaad96.github.io/Sayed-Saad/sitemap.xml`.
- `sitemap.xml` contains the home page, `/work`, and all five case studies.
- `404.html` contains `<meta name="robots" content="noindex, follow">` and no canonical link.
- `main.dart.js` is 3,443,082 bytes after icon tree-shaking; the generated `FontManifest.json` is present.

## 3. Chromium Browser QA (`build/web`)

Tested rendered output in Chromium via Antigravity's `browser` subagent against `build/web` served locally over HTTP (`http://127.0.0.1:8742` with `Cache-Control: no-store`; temporary server stopped after verification):

- **Design, motion & responsive viewports:** Verified EN LTR and AR RTL at `1440×900` (Hero atmospheric studio backdrop + staggered `HeroReveal` + Talia 3D frame, flagship `FeaturedTaliaPlate` + horizontal shelf + dots, asymmetric `SpreadProjectPlate`s, 2×2 Services & Expertise Bento grids, `01`–`04` Process cards, elevated `limestoneCard` Inquiry sheet & Contact channels, Footer), `768×1024`, and `390×844`.
- **RTL web semantics alignment:** Initial Chromium inspection found `flt-semantics-host` bounding boxes shifted right when `<html dir="rtl">` was active; fixed in [web/index.html](web/index.html#L90-L92) (`flutter-view, flt-glass-pane, flt-semantics-host { direction: ltr !important; }`) and re-verified clean aligned header/link semantic bounds in Arabic RTL at `768×1024` and `1440×900`.
- **Selection & hit-testing:** Initial QA found global `SelectionArea` could occlude footer/button pointer clicks on Flutter Web; moved `SelectionArea` strictly around prose blocks in [about_section.dart](lib/features/home/sections/about_section.dart#L65-L83) and [project_page.dart](lib/features/work/project_page.dart#L99-L123) and re-verified clean footer/action clicks.
- **Router metadata & client-side history (`_RouteMetaSync`):**
  - Fresh `/work` (EN `1440×900`): `document.title` = `"All Projects — Sayed Saad"`, `<html lang="en" dir="ltr">`.
  - Click `Overview` on Talia Quran (client-side `context.push`, no reload): `pathname` = `"/work/talia-quran"`, `document.title` = `"Talia Quran — Sayed Saad"`.
  - Browser `Back` (no reload): `pathname` = `"/work"`, `document.title` = `"All Projects — Sayed Saad"`.
  - Switch to `AR` on `/work`: `<html lang="ar" dir="rtl">`, `document.title` = `"جميع الأعمال — سيد سعد"`; click `نظرة عامة` (no reload): `pathname` = `"/work/talia-quran"`, `document.title` = `"تالية القرآن — سيد سعد"`.
- **Runtime errors & network status:** `0` console errors, `0` uncaught page errors, `0` failed requests (`status >= 400` or `0`) across `43` navigation requests and `50` fresh-reload requests.

## 4. Follow-up QA — 2026-12-05

A second Chromium pass over the release build at `390×844`, `800×1000`, `1024×900`, and desktop width found four layout/deep-link defects. All were fixed and re-verified:

1. **Cold-load fragment deep links were dropped.** The router was always created with `initialLocation: '/'`, so opening or refreshing `/#contact`, `/#services`, etc. lost the fragment. It now derives the start location from the browser URL via `initialLocationFrom(Uri.base)` (path + fragment) on web only. Verified by cold-opening `/#contact` and `/#services`; covered by `app_router_test.dart` and a new widget test in `navigation_and_pages_test.dart`.
2. **Phone header truncated the wordmark to “Say…”.** The inline locale switch consumed the row at 390 px. It is now hidden below `480 × textScale` (scale clamped to 1.3×) and stays available inside the compact menu, the existing locale path on phones. Verified in EN and AR; `a11y_and_motion_test.dart` asserts the switch is absent from the header and present in the menu.
3. **Services rows split `development` mid-word at 700–899 px.** Rows now stack below 900 px instead of only at the compact tier, keeping titles on whole words; the two-column row at 1024 px still wraps `Mobile development` at the word boundary. Verified at 800 and 1024 px in EN and AR.
4. **Contact email split mid-word in narrow columns.** The address is now wrapped in `FittedBox(scaleDown)` so it shrinks instead of breaking, and the two-column contact layout only starts at 900 px. Verified as a single line at 390 px (LTR and RTL) and 1024 px.

Re-verification on the rebuilt release bundle: `dart analyze` clean; `flutter test --no-pub` `+33`; live pass at 390, 800, 1024 px and desktop covering EN/AR locale state, header, compact menu, services, expertise, process, contact (disabled-form notice, copy email, direct channels), footer copyright and back-to-top control, `/work`, `/work/talia-quran`, unknown-slug 404 (`noindex, nofollow`), and cold `/#services`. Zero console errors and zero failed requests; iframe documents reported `scrollWidth == clientWidth` at 390 px and 800 px.

## 5. V2 Refinement QA — 2026-12-08

The V2 pass was served from the production subpath (`/Sayed-Saad/`) and checked in Chromium in English and Arabic:

- **Hero:** The eyebrow reads “Independent Flutter Developer · Cairo”, followed by the approved headline, opposite-language echo, “Developer mindset. Business perspective.”, the business-problem lead, and the “Let's Build Your Project” / “Explore My Work” actions. At `1440×900` and `768×1024`, both actions are visible without scrolling; the expanded display size was reduced from 96 px to 84 px so phrases wrap cleanly. Final-build screenshots were recaptured at desktop, tablet, and CDP-emulated `390×844` phone sizes in both languages.
- **Case studies:** `/work/talia-quran` renders Overview, The problem, Who it is for, Objectives, What it does, How it is built, Engineering decisions, a “Verified outcome” panel (“Published on Google Play.”), the facts panel, screenshot shelf, and the closing “Have a similar problem?” CTA in English and Arabic. No outcome numbers or client claims were added.
- **Services and contact:** The services index now includes cross-platform delivery and offline-first backends/sync in addition to mobile, web, MVP, and business systems. The contact form shows the direct-message trust note (“Your message goes directly to me — no mailing list, no automated sales sequence.”) and the three-step next-steps list.
- **Deep links and fallback:** A local SPA fallback served `/Sayed-Saad/work/talia-quran`; after Flutter loaded, the document title updated to “Talia Quran — Sayed Saad”. Before the canvas renders, the accessibility snapshot exposed the static English projects/contact fallback and the new Arabic summary section with email, LinkedIn, and GitHub links.
- **Console and Lighthouse:** After reloading the final home build, the browser console reported no warning-or-higher messages. Lighthouse returned 100 for Accessibility, 100 for Best Practices, and 100 for SEO with no failures. The browser Lighthouse tool does not run a performance benchmark or device emulation, so no performance score is claimed; bundle and asset output were inspected instead (see §2).

## 6. Explicitly Not Verified

The following items remain unverified in this workspace and require real-environment follow-up when ready to deploy:

1. **Physical Mobile / Tablet Hardware:** Testing ran on desktop Chromium emulated viewports (`390×844`, `768×1024`, `1440×900`), not on physical Android Chrome or iOS Safari hardware (real touch inertia, OS keyboard resize, notch safe areas, or mobile GPU frame timing).
2. **Live Contact and Analytics Endpoints:** `CONTACT_ENDPOINT_URL` and `ANALYTICS_ENDPOINT_URL` are unset by default, so a real FormSubmit/HTTPS delivery, CORS behavior, FormSubmit activation state, and a live analytics collector were not exercised (verified only via fake repositories/sinks and unit tests). No external test submission was sent.
3. **Screen Reader Speech Output:** DOM roles, labels, and bounding boxes were checked in Chromium, not walked end-to-end with VoiceOver, NVDA, or TalkBack audio announcements.
4. **Live Deployment Scrapers:** The local production build now emits canonical/OG tags, `robots.txt`, `sitemap.xml`, and the noindex 404 shell with `--site-url`. Live GitHub Pages deployment, social-card scrapers, and search-engine indexing still require pushing/deploying this branch and checking the public URLs.
5. **Crawler Canvas Extraction:** Non-JS search crawlers read only the static fallback in [web/index.html](web/index.html); server-side prerendering is out of scope.
