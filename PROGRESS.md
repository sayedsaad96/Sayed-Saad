# Progress & Evidence Log

**Project:** Sayed Saad — Flutter Web Portfolio (`sayed_saad_portfolio`)  
**Started:** 2026-12-04  
**Plan of record:** [PLAN.md](PLAN.md)

## Assumptions & Arabic Draft Copy for Review

All public facts come strictly from verified repositories and Google Play listings. Because no pre-written Arabic marketing copy was supplied, the Arabic UI chrome and editorial descriptions are authored drafts for Sayed Saad's review, including:
- Hero headline: «فكرتك. في أيدي عملائك. تُستخدم كلَّ يوم.» ("Your idea. In your customers' hands. Used every day." — approved by Sayed Saad, replacing the draft «أبني منتجات رقمية بهدف.».)
- Hero positioning subtitle, Services descriptions, About narrative, and the four-step Working Process («01 استكشاف»، «02 تحديد النطاق»، «03 بناء على دورات قصيرة»، «04 الإطلاق والتحسين»).
- Default contact email: `elsayed.saad2014@feps.edu.eg` (from Google Play listings; overridable via `--dart-define=CONTACT_EMAIL=...`).
- `SITE_URL`, `CONTACT_ENDPOINT_URL`, `WHATSAPP_NUMBER`, `CV_URL`: unset by default until provided at build time.

## Evidence Log

### Pre-Stage Plan Audit & Skills Discovery (2026-12-04)
- Read `PLAN.md`, `D:\Flutter\beauty\analysis_options.yaml`, `D:\Flutter\talia_quran\l10n.yaml`, `D:\Flutter\talia_quran\lib\core\l10n\talia_localization_delegates.dart`, `D:\Flutter\mini_business_os\lib\core\design\`, and `D:\Flutter\mini_business_os\lib\core\motion\motion.dart`.
- Discovered that `material_ui` 1.12.0 requires `GlobalMaterialLocalizations.delegates` from `package:material_ui/material_ui.dart` rather than the generated `AppLocalizations.localizationsDelegates` list.
- Verified `D:\Flutter\talia_quran\play-store-assets` does not exist; authentic local screenshots reside under `D:\Flutter\talia_quran\audit_artifacts\production_2026_10_06\` and `audit_artifacts\final_product_2026_09_30\`, while `audit/screenshots/` contains developer pointer overlays and a blank reader capture that must be excluded.
- Ran `npx skills find flutter` (`/find-skills`) and verified official `flutter/agent-plugins` skills on `skills.sh`.
- Refined `PLAN.md` before implementation to document `material_ui` localization delegates, conditional `dart:js_interop` web wrappers, static weight TTFs, contrast guardrails (including contact form sheet on `forest`), `url_launcher` `Link` usage, horizontal shelf desktop controls, and updated skills/QA tooling.

### Stage 1: Smoke Test (2026-12-04)
- Applied strict analysis rules in `analysis_options.yaml` (`strict-casts`, `strict-inference`, `strict-raw-types`, `always_use_package_imports`, `avoid_print`, `prefer_single_quotes`).
- Removed unused `cupertino_icons`, enabled `flutter_localizations`, and added `go_router 18.1.5`, `flutter_riverpod 3.5.0`, `http 1.6.0`, `url_launcher 6.3.3`, `web 1.1.2`, `intl 0.20.3`.
- Verified `dart analyze` -> `No issues found!`.
- Verified `flutter build web --release --no-pub` -> `√ Built build\web` (Wasm dry run succeeded).

### Stage 2: Foundation (Completed — 2026-12-04)
- Downloaded static OFL TTF fonts (`Bricolage Grotesque` 600/700, `Instrument Sans` 400/500/600, `Alexandria` 400/500/600/700) with their `OFL.txt` licenses under `assets/fonts/`.
- Implemented `core/config`, `core/design`, `core/web`, `core/localization`, `core/l10n` (`flutter gen-l10n`), `core/widgets`, and `app/`.
- Verified `dart analyze` (`No issues found!`) and `flutter test` (`App shell renders bilingual home scaffold`).

### Stage 3: Verified Content & Assets (Completed — 2026-12-04)
- Captured Play Store update dates and descriptions directly for `com.talia.quran` (Nov 30, 2026), `com.soukiie.annex_group` (Sep 23, 2026), `com.soukiie.taskloom` (Oct 20, 2025), and `com.soukiie.talentedin` (Jul 4, 2020), plus `sales_order_app` and `TalentedIn` GitHub repositories and `mini_business_os` local modules.
- Visually audited and resized 14 verified screenshots into `2x` WebP files (10–46 KB each) under `assets/images/`, documenting provenance and excluded captures in `assets/images/CREDITS.md`.
- Authored `Project`, `ServiceItem`, `ExpertiseGroup`, `ProcessStep`, and `AboutContent` bilingual datasets.

### Stage 4–6: UI Pages, Contact & Web SEO Shell (Completed — 2026-12-04)
- Built Home sections (`HeroSection`, `WorkSection`, `ServicesSection`, `AboutSection`, `ExpertiseSection`, `ProcessSection`, `ContactSection`), `/work`, `/work/:slug`, and bilingual `NotFoundPage`.
- Built `ContactController` state machine, `HttpContactRepository` (`POST` JSON on 2xx only), honeypot guard, disabled-by-default notice with one-click email copy.
- Rendered branded `web/og-image.png` (1200×630) and studio monogram web icons from design tokens; wrote branded `web/index.html`, `web/manifest.json`, `web/_redirects`, `web/_headers`, `vercel.json`, `.github/workflows/ci.yml`, `tool/build_web.dart`, and `README.md`.

### Stage 7: Automated Tests & Layout Fixes (Completed — 2026-12-04)
- Fixed four real issues surfaced by automated widget tests: replaced non-wrapping header/badge rows in `FeaturedTaliaPlate`, `SpreadProjectPlate`, and `ScreenshotShelf` with `Wrap` + scaled caption height for `390px` at `200%` text scale; replaced `Flexible + Spacer` with `Expanded` in `SiteHeader`; added `autofocus: true` on `CompactNavOverlay` close button so `Escape` dismisses reliably.
- `dart analyze` -> `No issues found!`; `flutter test --no-pub` -> all 21 tests passed (`+21`).

### Stage 8: Modern Studio UI & Animation Upgrade + Browser QA (Completed — 2026-12-04)
- Upgraded visual depth, surfaces, shadows, and interactive motion across the design system and all sections (`tokens.dart`, `theme.dart`, `motion.dart`, `site_header.dart`, `cairo_clock.dart`, `portfolio_link.dart`, `hero_section.dart`, `project_badges.dart`, `screenshot_shelf.dart`, `project_plate.dart`, `services_section.dart`, `about_section.dart`, `expertise_section.dart`, `process_section.dart`, `contact_section.dart`, `work_index_page.dart`, `project_page.dart`).
- Added layered `StudioForestBackdrop` + optional 36px coordinate dot-matrix, elevated `limestoneCard` / `forestElevated` Bento cards with `InteractiveCardSurface` (cursor radial spotlight, colored border glow, hover lift, tactile press), `InteractiveDeviceFrame` (3D perspective tilt + ambient float gated by `AmbientMotionScope`), `ScrollReveal` viewport entrances, `PressScale` triggers, `PulsingBeacon` live Cairo clock pill, and top scroll-progress bar with constant track height.
- Added WCAG AA assertions for `forestDeep`, `forestElevated`, and `limestoneCard` in `test/unit/tokens_test.dart`, and reduced-motion direct render coverage for `ScrollReveal` in `test/widget/a11y_and_motion_test.dart`.
- Discovered and fixed three Flutter Web runtime issues during Chromium QA:
  1. Kept `flutter-view, flt-glass-pane, flt-semantics-host { direction: ltr !important; }` in `web/index.html` so `<html lang="ar" dir="rtl">` does not misalign semantic overlay hit boxes.
  2. Scoped `SelectionArea` strictly to narrative blocks in `AboutSection` and `ProjectPage` (instead of wrapping the entire `AppShell` body) so footer/action controls stay unoccluded.
  3. Gated `_RouteMetaSync` in `app_router.dart` on `ModalRoute.of(context)?.isCurrent ?? true` so client-side `context.push` and browser Back immediately update `document.title` and `<meta name="description">`.
- Verified `/find-skills` discovery (`npx skills find flutter`, `npx skills find ui design animation`, `npx skills find flutter animation`) and recorded matching external skills from `skills.sh` without auto-installing.
- Final verification (`2026-12-04`):
  - `dart analyze` -> `No issues found!`
  - `flutter test --no-pub` -> `00:24 +22: All tests passed!`
  - `dart run tool/build_web.dart --no-pub` -> `Built build\web`, Wasm dry run succeeded, finalized `build/web/index.html` and `build/web/404.html`.
  - Chromium QA passed EN LTR & AR RTL (`1440×900`, `768×1024`, `390×844`) and client-side router metadata transitions with zero console, page, or HTTP errors.
- Full verification details and explicit unverified scope recorded in [VERIFICATION.md](VERIFICATION.md).

### Stage 9: Pre-Deploy QA Round 2 (Completed — 2026-12-05)
- Re-ran the release build and browser QA at `390×844`, `800×1000`, `1024×900`, and desktop width.
- Fixed four real defects found in that pass:
  1. Cold-load fragment deep links (`/#contact`, `/#services`) were dropped because the router pinned `initialLocation: '/'`; it now starts from `Uri.base` (path + fragment) on web. Added `test/unit/app_router_test.dart` plus a `/#contact` widget regression.
  2. The phone header truncated the wordmark to `Say…` at 390 px; the inline locale switch is now hidden below `480 × textScale` (clamped to 1.3×) and stays available in the compact menu. Updated the accessibility test.
  3. Services titles broke mid-word at 700–899 px; rows now stack below 900 px.
  4. The contact email split mid-word in narrow columns; it now scales down inside a `FittedBox`, and the two-column contact layout starts at 900 px.
- `dart analyze` -> `No issues found!`; `flutter test --no-pub` -> `All tests passed!` (`+33`).
- `flutter build web --release --no-pub --no-wasm-dry-run` + `dart run tool/build_web.dart --skip-build --no-pub` -> succeeded.
- Live Chromium QA: EN/AR, all routes, 404 `noindex, nofollow`, cold fragment deep links, footer, and disabled contact form; zero console errors and zero failed requests.
- Verification details and explicit unverified scope updated in [VERIFICATION.md](VERIFICATION.md).

### Stage 10: V2 Conversion & Credibility Refinement (2026-12-08)
- Started from clean `main` (`045dfe0`) on branch `feat/portfolio-v2-refinement`; baseline analyze clean, 43 tests passing, release build successful.
- **Hero:** eyebrow now "Independent Flutter Developer · Cairo"; added the brand statement "Developer mindset. Business perspective."; lead reframed to "I build digital products that solve real business problems…"; primary CTA "Let's Build Your Project", secondary "Explore My Work"; header keeps the shorter "Start a project". Display size at expanded width reduced from 96 to 84 px and vertical rhythm tightened so the primary action sits above the 900 px fold and the headline wraps on whole phrases.
- **Case studies:** `Project` now carries `problem`, `targetUsers`, `objectives`, `engineeringDecisions`, and an optional verified `outcome`. All five projects populated in English and Arabic; the case-study page renders the new sections, a verified-outcome panel, and a contextual closing CTA back to contact.
- **Services:** expanded from four to six — mobile, web, MVP, business systems, cross-platform delivery, and offline-first backends/sync — each with deliverable and audience copy.
- **About/contact:** brand statement repeated in About; contact gains a trust note ("your message goes directly to me") and a three-step "What happens next" list.
- **Analytics:** new `AnalyticsService` with a no-op sink by default; `ANALYTICS_ENDPOINT_URL` enables one JSON POST per event (page views, CTA clicks, form status, external links, language change) with no cookies, form contents, or personal data. Wired through router, hero, services, case studies, contact controller, locale controller, and external links.
- **SEO/static shell:** build tool now emits `robots.txt` and `sitemap.xml` (home, `/work`, every case study) and writes `404.html` with `noindex, follow` and no canonical; added `og:site_name`, `og:locale`/alternate, `og:image:alt`, `twitter:image:alt`, and an Arabic semantic section to `web/index.html`.
- **CI:** CI now checks formatting, runs analyze with `--fatal-infos --fatal-warnings`, tests, and builds with the real Pages base path and site URL; Pages deployment runs analyze and tests before building.
- **Tests:** added `analytics_test.dart`, extended config/content/build-tool coverage, and asserted the six-service catalog. `flutter analyze` clean; `flutter test --no-pub` -> all 48 tests passed.
- Release build with `--base-href=/Sayed-Saad/ --site-url=https://sayedsaad96.github.io/Sayed-Saad` succeeded and emitted `robots.txt`, `sitemap.xml`, and the noindex `404.html`.
- Browser QA: EN and AR screenshots at 1440×900, 768×1024, and 390×844; hero CTA above the fold, RTL layout, and subpath asset loading verified. Details in [VERIFICATION.md](VERIFICATION.md).
