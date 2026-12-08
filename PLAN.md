# Sayed Saad — Flutter Web portfolio: plan of record

**Recorded:** 2026-12-04
**Status:** scaffold only. No feature, dependency, test or build exists beyond `flutter create`.

This file is the current plan for building the portfolio. It records what was verified, what is assumed, the design direction, the architecture and the stages. `PROGRESS.md` (created in stage 2) will track day-to-day status; this file changes only when a decision changes.

## 0. What exists right now

Created with:

```bash
flutter create --platforms web --project-name sayed_saad_portfolio --description "Personal portfolio of Sayed Saad, Flutter developer and digital product builder." D:\Flutter\sayed_saad_portfolio
```

Result: 19 files written, dependencies resolved. Baseline verification completed on 2026-12-04: `dart analyze` returned zero issues and `flutter test` passed the counter smoke test (both require running outside the workspace sandbox because `D:\dev\flutter` and `D:\.pub-cache` sit outside the workspace). First real web release build (`flutter build web --release`) runs in Stage 1.

| Path | Current state | What happens to it |
|---|---|---|
| `pubspec.yaml` | `sdk: ^3.14.0`; `material_ui: ^1.1.0` (resolved **1.12.0**), `cupertino_icons`, `flutter_lints` 6.0.0, `flutter_test` | Add the packages in §1; drop `cupertino_icons` if unused |
| `lib/main.dart` | Stock counter demo. Imports `package:material_ui/material_ui.dart`; uses Dart 3.14 dot-shorthand syntax | Replaced by the real app |
| `test/widget_test.dart` | Counter smoke test | Replaced |
| `web/index.html` | Stock shell: title `sayed_saad_portfolio`, no loader, no viewport meta (commented out), loads `flutter_bootstrap.js` only | Replaced by the branded shell (§6) |
| `web/manifest.json`, `web/icons/`, `web/favicon.png` | Flutter defaults; `display: standalone` | Replaced with the brand |
| `README.md` | Flutter's stock getting-started text | Rewritten (§6) |
| `analysis_options.yaml` | `flutter_lints`; excludes `build/**` and `web/**` | Stricter baseline from `beauty/analysis_options.yaml` |
| `.gitignore`, `.metadata`, `.idea/` | Generated | Keep `.gitignore` and `.metadata`; keep `.idea/` out of git |
| `.git` | Not initialized | Initialized later; no commits or pushes unless you ask |

The scaffold confirms two things: `package:flutter/material.dart` is deprecated on this SDK (the template itself imports `material_ui`), and the stock shell does not lock viewport zoom.

## Context

You need a production portfolio that turns visitors into freelance inquiries (80%) and career leads (20%), and that reads as an independent product builder rather than an agency or a stretched-out mobile app. No other portfolio exists in `D:\Flutter` (the sibling folders are Talia Quran, Mini Business OS, Talia Studio, Beauty, Omaima and the skills repo). The site is built from verified public sources only.

## 1. Verified starting point

**Toolchain** (read from SDK files, not from running `flutter --version`): Flutter 3.50.1 stable, Dart 3.14.0 at `D:\dev\flutter`. Web engine artifacts are cached, but no other project on this machine has a `build/web` folder, so the first real web build is unproven here.

**Dependencies**

| Package | Version | Role |
|---|---|---|
| `material_ui` | In the scaffold: `^1.1.0`, resolved 1.12.0 | Official Material library; `package:flutter/material.dart` is deprecated on this SDK |
| `go_router` | 18.1.5 (needs Flutter ≥ 3.44, Dart ^ 3.12) | Routes and deep links; `normalizeUri` keeps `#fragments` (read from source) |
| `flutter_riverpod` | 3.5.0 (needs Dart ^ 3.12) | Locale, contact form and draft state (manual `Notifier`s, no codegen) |
| `http` | 1.6.0 | Contact endpoint POST |
| `url_launcher` | 6.3.2 | External links |
| `web` | 1.1.2 | Document title/meta, `lang`/`dir`, localStorage |
| `flutter_localizations`, `intl` | SDK-resolved | Localisation |
| `flutter_lints`, `flutter_test` | SDK-resolved | Lints and tests |

Versions other than the scaffold's are what pub.dev reported during research on 2026-12-04. **The lockfile decides.** pub.dev's page data showed `material_ui` 1.5.0 while pub actually resolved 1.12.0, so each package is added with `flutter pub add` and its API checked against the installed version before use.

No font, animation or icon packages: fonts are bundled and motion uses the framework.

**Content: what may be claimed**

| Project | Facts used | Evidence |
|---|---|---|
| Talia Quran | Published on Google Play (Education, updated 21 Nov 2026). Offline-first reading, recitation, memorisation, kids path, khatmah, prayer times and azkar, optional cloud sync | Play listing `com.talia.quran`; public repo README and pubspec; local screenshots in `talia_quran/audit/screenshots`, `talia_quran/audit_artifacts/production_2026_10_06`, and `talia_quran/qa` (visually filtered to exclude debug overlays/blank captures), plus Play listing assets |
| Annex Group | Published. Sales orders, quotations, returns, PDF invoices with Arabic RTL, customers, analytics, offline storage | Play `com.soukiie.annex_group` (link confirmed on the developer page; listing text still to be captured); `sales_order_app` README |
| TaskLoom | Published. Create, manage and complete tasks; updated 20 Oct 2025 | Play `com.soukiie.taskloom` only |
| TalentedIn | Published. Talent social platform; first release Jul 2020; Flutter + Firebase | Play `com.soukiie.talentedin`; repo file tree (README is the stock one) |
| Mini Business OS | Labelled **in development**. Arabic-first retail operations for Windows and Android, local SQLite | Public repo README |

- The "Technical expertise" list comes from your local pubspecs: Flutter/Dart, GoRouter, Bloc, Provider, Isar, Hive, Drift, SharedPreferences, Supabase, Firebase, audio, speech and notification packages, PDF, charts, CI and integration tests.
- Wording rule: "Developer and publisher" only where the Play developer is you. Never "sole author", "client project", results or metrics. Install counts are not shown.
- **Contact channels:** GitHub, LinkedIn (from your GitHub profile) and the Play developer email are public and become defaults. WhatsApp is not verified (the phone number is public, but not that it is on WhatsApp). No CV link, contact endpoint or profile photo was found, so those stay hidden or disabled until configured.
- **Excluded for lack of evidence:** Qassa, b2b_marketplace, stitch_link, Hungry, Food_delivery, Blog_app and Savvly (default READMEs or undocumented); the Omaima tutor site (a named third party, needs your OK); all testimonials, client names, download counts and years of experience.
- **Recorded limitation:** the public repo list was truncated at 19 of 29 entries. Two background research tasks failed and their checks were completed directly.

**Assumptions** (changeable, none block the build)

1. Default contact email is the Play developer address (appendix B); one define overrides it.
2. Arabic copy is a draft for you to review, flagged in `PROGRESS.md`. The hero headline («فكرتك. في أيدي عملائك. تُستخدم كلَّ يوم.» / "Your idea. In your customers' hands. Used every day.") was specifically approved by Sayed Saad, replacing the earlier draft «أبني منتجات رقمية بهدف.».
3. The four-step "Working process" is proposed copy, not a claim about past engagements.
4. No pricing, availability status or response-time promises, because none were supplied.
5. Folder `D:\Flutter\sayed_saad_portfolio` (created). It gets its own git repo; no commits or pushes unless you ask. The root `D:\Flutter\.env` is never read (it holds another project's Supabase keys).

## 2. Visual direction: "Nile Noir — Cairo studio, bilingual by design"

_Revised 2026-12-05 after the redesign. The thesis, palette family and typefaces are unchanged; the canvas, type scale, shell and motion are new._

**Thesis:** your differentiator is building for both scripts and both worlds, business and code. The site shows it rather than saying it: Arabic and English are set as equals, and every project leads with what it does for people, then how it is built.

**Checked against generic looks:** not cream + serif + terracotta, and not a default grey dark mode either. A near-black green night canvas lit by slow aurora light and film grain, one warm sand accent kept for the focal action, display type up to 96 px, and hairlines instead of boxes inside boxes. Numbers appear only in structured step sequences (`01`–`04`).

**Tokens** (`lib/core/design/tokens.dart`; unit tests assert WCAG contrast for the original palette pairs and for every night-canvas text/ground pair)

- Grounds: `night #06120E` (canvas), `nightDeep #040C09` (stages with an aurora: hero, contact, case study, 404), `nightRaised #0B1B16` (raised bands), `surface #10231D` / `surfaceHover #152A23`, translucent card fills `cardBase` / `cardHover`
- Ink: `textPrimary #F4F3EC`, `textSecondary #B8C7C0`, `textMuted #8DA399` (at least 5.6:1 on every ground)
- Lines: `line` white 10%, `lineStrong` white 20%
- Accent: `nileLight #8AD1D0` for links, focus rings, overlines and active states; `sand #CDBFA3` for the single primary button in a view and for timeline nodes. Feedback: `errorOnForest`, `successOnForest`
- Radii 6 / 12 / 20 / 28 and pill; tinted elevation in `PortfolioShadows` (`card`, `device`, `floating`)
- The original palette (`forest*`, `limestone*`, `ink*`, `nile`, `error`, `success`) stays as the brand palette and remains under the contrast test; the UI reads the night block

**Type**

- Latin display: Bricolage Grotesque 600/700. Latin text: Instrument Sans 400/500/600. Arabic: Alexandria 400/500/600/700.
- Bundle static weight TTFs (plus OFL licence files) rather than relying solely on variable font interpolation in Flutter Web CanvasKit/Skwasm. If one cannot be fetched with its licence, the fallback is IBM Plex Sans Arabic (already in `talia_studio/assets/fonts`) and Cairo (in `mini_business_os`).
- Scale: display 96 / 60 / 40, text 26 / 20 / 18 / 16 / 14 / 12. Latin display tracking −0.035 to −0.02 em. No tracking or uppercase in Arabic; Arabic sizes are 90% of the Latin ones with taller line-heights (up to 1.70). Display sizes stop growing at 1.4× under large-text settings so headlines never leave their column. `fontFamilyFallback` cross-wired so mixed-script text never breaks. Directional isolation around Latin identifiers/emails/URLs inside Arabic RTL prose.

**Layout**

- One editorial spread, content max 1280 px, gutters 24/40/64, prose measure ≤ 640 px, section bands 64 / 80 / 112.
- Breakpoints from `LayoutBuilder` width only: compact < 700, medium 700–1099, expanded ≥ 1100.

**Shell**

- A floating header above every route: transparent at the top of a page, a frosted capsule once it scrolls, with a reading-progress hairline, the brand mark, section links whose active state follows the scroll position, the live Cairo clock, an `EN | ع` switch with a sliding thumb, and the focal "Start a project" action. On compact widths a full-screen frosted menu with staggered links, a focus trap and Escape.
- The header is mounted through `MaterialApp.builder`, not a `ShellRoute`: a nested navigator cannot live inside the page scroll view, so each page keeps its own scroll view and reports scroll state to the header through `ShellTelemetry`. Header and footer stay mounted across navigations, and page transitions animate the content alone.
- Footer: brand mark, wordmark at display size, role, navigation and profile link groups, back to top.

**Signature:** the hero pairs both scripts: the H1 rises out of its own line at 96 px with its echo in the other language beneath, over drifting aurora light and grain, beside a fan of three real Talia screens that tilts with the cursor, floats and drifts with the page. A ticker of the stack runs along the bottom edge.

**Sections**

1. **Hero:** "Your idea. In your customers' hands. Used every day.", echo line, positioning, CTAs "Start a project" (magnetic) and "See the work", proof line as plain text.
2. **Selected work:** Talia on a wide stage (story, facts, links, and a shelf of phone-framed screenshots running off the far edge), Annex and TaskLoom in a 7:5 spread, TalentedIn beside a typographic monogram tile for Mini Business OS (no mock-ups).
3. **Services:** a ruled index, one row per service: title, what you get, who it suits, "Start with this →" deep-linking to the inquiry form.
4. **About:** an identity tile (name in both scripts, role, live Cairo time) beside the narrative; facts as a ruled list.
5. **Technical expertise:** a six-tile bento (4:2 / 2:4 / 3:3) with line drawings, each linking to the project that demonstrates it.
6. **Working process:** a timeline that draws itself on entry, `01`–`04` as large outlines, nodes that pop onto the rule.
7. **Contact:** the address set large with a copy button, profiles as pills, and the inquiry form on a translucent sheet with a segmented project-type control.
8. **Footer:** as above.

**Other pages:** `/work` (title at page scale, grouped cards), `/work/:slug` (the name at 96 px beside a fan that receives the tapped screenshot as a shared-element flight, story and facts in two columns, the full shelf, previous/next), 404 (the code as one large outline).

**Motion:** one vocabulary in `MotionTokens` (120 / 180 / 260 / 420 / 640 ms; `decelerate`, `accelerate` and `pop` curves). One-shot reveals (`HeroReveal`, `ScrollReveal`) encode their stagger as curve intervals instead of timers and shed their wrappers once done. Ambient loops (`AuroraBackdrop`, `Marquee`, `PulsingBeacon`, the float of `InteractiveDeviceFrame`) run only inside `AmbientMotionScope`, pause off screen and never run under reduced motion. Hover and entry motion: card spotlight border and lift, the magnetic focal action, image zoom, rules that draw and nodes that pop. Page transitions fade and rise the content over 360 ms. With `MediaQuery.disableAnimationsOf`, durations drop to zero, transforms and loops are skipped, and rules are drawn from the first frame.

## 3. Routes and navigation

| Route | Page |
|---|---|
| `/` | Home, with fragments `#work #services #about #expertise #process #contact` |
| `/work` | All projects (Published / In development) |
| `/work/:slug` | Reusable case study: overview, what it does, how it is built, links, previous/next |
| unknown | Bilingual 404 with links to Home and All projects |

- Path URLs (`usePathUrlStrategy()` via conditional web import before the router so VM tests compile cleanly). Static hosts rewrite unknown paths to `index.html`; a `404.html` copy covers hosts without rewrites.
- Header links call `context.go('/#section')` and trigger an explicit fragment-scroll notifier/callback so clicking an already-active section link still scrolls back to the target section. Project links use `context.push`, so Back restores the home scroll position.
- External links use `url_launcher`'s `Link` widget so Flutter Web emits real `<a>` semantics, hover URL previews, and right-click / middle-click open-in-new-tab support.
- A floating header sits above every route (see §2): transparent at the top of a page, a frosted capsule once it scrolls, with the active section following the scroll position. On compact widths a menu button opens a full-screen overlay with focus trap and Escape.
- A skip-to-content link is the first focusable element of every page; prose paragraphs sit inside `SelectionArea` (scoped to prose only) so recruiters can select/copy text freely.

## 4. Architecture (feature-first)

```
sayed_saad_portfolio/
├─ lib/
│  ├─ main.dart, app/{app.dart, router/app_router.dart}
│  ├─ core/
│  │  ├─ config/site_config.dart          compile-time defines, validated
│  │  ├─ design/{tokens, typography, theme}.dart + design/motion/
│  │  ├─ l10n/{app_en.arb, app_ar.arb}    + generated
│  │  ├─ localization/{locale_controller, localized_text}.dart
│  │  ├─ web/{document_meta, local_storage}.dart
│  │  └─ widgets/   AppShell, ShellChrome, ShellTelemetry, SiteHeader,
│  │                SiteFooter, SectionShell, Button, TextLink, SkipLink,
│  │                BrandMark, Glyphs, LineArt, CairoClock, DeviceFan,
│  │                DefinitionList
│  └─ features/
│     ├─ home/      home_page.dart + sections/
│     ├─ work/      domain/project.dart, data/projects.dart,
│     │             work_index_page.dart, project_page.dart
│     ├─ content/   services, expertise, process, about (data + models)
│     ├─ contact/   domain/, data/contact_repository.dart,
│     │             application/contact_controller.dart, widgets/
│     └─ not_found/
├─ assets/{fonts, images}/ (+ CREDITS.md)   web/   test/   tool/build_web.dart
└─ README.md, PLAN.md, PROGRESS.md, VERIFICATION.md, .gitignore,
   analysis_options.yaml, l10n.yaml
```

- **Models:** `Project` (slug, `LocalizedText` fields, status, platforms, stack, images, typed links, lastUpdated, featured), plus `Service`, `ExpertiseGroup`, `ProcessStep` and typed `ProjectLink` kinds. UI chrome lives in ARB files; long-form content is typed `LocalizedText(en:, ar:)`. Tests enforce non-empty text in both languages and unique slugs.
- **Riverpod:** `localeControllerProvider` (persisted), `contactControllerProvider` (validation and idle/submitting/error/success), `contactDraftProvider` (pre-selected project type), `contactRepositoryProvider` (overridden in tests).
- **Localisation:** default English with a prominent «العربية» toggle. On first visit the site follows the browser language if it is Arabic. The preference is persisted, and `Directionality` plus `lang`/`dir` on `<html>` follow it. Western digits in both locales (including a `DigitMaterialLocalizations` override adapted from `talia_quran`). **Critical `material_ui` rule:** `flutter gen-l10n`'s generated `AppLocalizations.localizationsDelegates` references deprecated `flutter_localizations` Material/Cupertino delegates that provide a different `MaterialLocalizations` type than `material_ui` widgets expect; define `portfolioLocalizationsDelegates` using `material_ui`'s `GlobalMaterialLocalizations.delegate` + `GlobalWidgetsLocalizations.delegate` + `AppLocalizations.delegate` and include `l10n_header.txt` (adapted from `talia_quran`).
- **Platform-conditional web wrappers:** all `package:web`, `dart:js_interop`, and `flutter_web_plugins` imports (`document_meta`, `local_storage`, `cairo_clock`, `url_strategy`) sit behind `if (dart.library.js_interop)` conditional exports with in-memory/VM stubs so `flutter test` runs cleanly without browser compilation.
- **Reused for structure, not colour:** `mini_business_os/lib/core/design/` (`ThemeExtension` semantic colours), `mini_business_os/lib/core/motion/motion.dart` (reduced-motion-aware entrance), `talia_quran/l10n.yaml` + `talia_localization_delegates.dart` + `digit_material_localizations.dart` with `lib/core/l10n/`, and the lint baseline in `beauty/analysis_options.yaml`.
- Every skill example that imports `package:flutter/material.dart` is translated to `package:material_ui/material_ui.dart` before use.

## 5. Configuration

Compile-time defines only. They ship inside the JS bundle, so no secrets go in them.

| Define | Default | When empty |
|---|---|---|
| `SITE_URL` | none | No canonical or `og:url` emitted |
| `CONTACT_ENDPOINT_URL` | none | Form disabled, with an explanation and direct methods |
| `CONTACT_EMAIL` | Play developer email | Email row hidden |
| `WHATSAPP_NUMBER` | none | Hidden; digits only, opened as `wa.me` |
| `LINKEDIN_URL`, `GITHUB_URL` | Verified profiles | Hidden |
| `GOOGLE_PLAY_URL` | Your developer page | Hidden |
| `CV_URL` | none | Hidden |
| `ANALYTICS_ENDPOINT_URL` | none | Analytics disabled; no network requests |
| `DEFAULT_LOCALE` | `auto` | — |

Invalid values (non-HTTPS endpoint, malformed number) fail fast in debug and are disabled in release.

**Contact form**

- Fields: name, email, project type (Mobile app, Web product, MVP, Business solution, Other), description.
- Direct channels include a one-click **Copy email** button with accessible confirmation alongside the `mailto:` link.
- Validation on blur and submit, with specific messages. A honeypot field for bots.
- JSON POST of `{name, email, projectType, message, locale}`. Success only on a 2xx response; never a simulated success.
- Errors say what to do next (retry or email).
- README documents the endpoint contract: HTTPS, CORS, and rate limiting or bot protection server-side.

## 6. Web shell, SEO and assets

- **`web/index.html`:** branded loader (inline CSS, honours `prefers-reduced-motion`), a static truthful description with project links for crawlers and no-JS visitors, `<noscript>`, title, description, Open Graph and Twitter tags, JSON-LD (`Person`, `WebSite`), manifest and icons. No viewport zoom lock.
- **`tool/build_web.dart`:** runs `flutter build web --release`, then injects canonical, `og:url` and JSON-LD URLs from `--site-url` into the build output and writes `404.html`. Per-route title, description and `noindex` (404) update at runtime.
- **Documented SEO limit:** Flutter paints to canvas, so most crawlers do not read in-app text. The static shell is the baseline, and prerendering is out of scope.
- **Images:** Talia comes from the local store assets. Annex, TaskLoom and TalentedIn are fetched from their Play listings. All are resized to display size ×2 as WebP, with provenance in `assets/images/CREDITS.md`. No generated screenshots or profile photo; a typographic wordmark stands in. The Open Graph image (1200×630) is rendered from the wordmark and tokens. The loader, `theme-color` and manifest follow the night canvas; the icons and the Open Graph image still carry the original forest brand colour.
- **Deployment-ready:** hosting configs for static hosts (SPA rewrites, cache headers) and a GitHub Actions workflow for analyze → test → build. Deploying itself is a separate step that needs your go-ahead.

## 7. Accessibility and responsive rules

- Contrast ≥ 4.5:1 (tested), 44 px minimum targets, a visible 2 px focus ring, heading roles, labelled icon buttons, decorative elements excluded from semantics, text fields with labels and live-region errors.
- Semantics tree enabled on web from launch (`SemanticsBinding.instance.ensureSemantics()`) and checked in Chrome's accessibility tree.
- Horizontal screenshot shelves on desktop provide keyboard-focusable prev/next buttons (`≥44 px` target) plus mouse-drag scrolling (`ScrollConfiguration` with mouse/trackpad drag enabled) and explicit aspect-ratio boxes before image decode to avoid layout shift.
- All layout is direction-aware (`EdgeInsetsDirectional`, `Positioned.directional`, mirrored arrows). Tested in LTR and RTL at 390, 768, 1024 and 1440 wide and at 200% text scale with no overflow.

## 8. Tests

- **Unit:** config validation and hiding, WCAG contrast of the palette pairs and of every night-canvas text/ground pair, ARB parity and `LocalizedText` completeness, content integrity (unique slugs, HTTPS links, every published project has a store link and at least one image), form validation, `ContactController` state machine with a fake repository, locale persistence.
- **Widget:** home in English and Arabic at four widths and 2× text; the work index, case studies and 404 at 390 and 1440 in both languages; fragment navigation scrolls; contact form in disabled, enabled, success and error states; known and unknown case-study slugs; skip link and menu focus behaviour; reduced motion giving zero durations; and the motion-system contract in `motion_test.dart` (ambient loops settle when the scope is off and run only while allowed, hover and press motion stay inert under reduced motion, reveals settle and shed their wrappers, the clock follows the shell scope without starting a timer).
- **Runtime (browser, via Antigravity `browser` subagent):** screenshots of every route and section in English and Arabic at 1440×900, 768×1024 and 390×844; a keyboard-only pass; deep-link reload on `/work/talia-quran`; Back and Forward; console free of errors. Serve `build/web` from a local static server started with `BypassSandbox: true` on Windows so the browser subagent can reach `localhost:PORT`.

## 9. Stages

1. **Smoke test first.**
   - Scaffold: **done 2026-12-04** (see §0).
   - Add the dependencies from §1.
   - Build the scaffold with `flutter build web --release`. This proves web builds on this machine before any design work.
2. Tokens, fonts, theme, localisation, config, router and app shell. Start `PROGRESS.md` with assumptions and the evidence log.
3. Content models and verified data (English and Arabic). Fetch and credit assets.
4. Home sections, then `/work`, the case study and the 404 page.
5. Contact feature, disabled by default.
6. Web shell, build tool, hosting and CI configs, README.
7. Tests, then `flutter analyze`, `flutter test`, `flutter build web --release`.
8. Browser QA and fixes, then `VERIFICATION.md` with real outputs and an explicit "not verified" list (real devices, live endpoint submission unless you provide one, physical-device performance).
9. **Nile Noir redesign (done 2026-12-05).** Dark night canvas, display type up to 96 px, a motion system with timer-free reveals and gated ambient loops, a floating header above every route, and redesigned sections and pages. Architecture, routes, copy, accessibility rules and tests are unchanged; evidence in `PROGRESS.md` and `VERIFICATION.md`.
10. **V2 conversion and credibility refinement (2026-12-08).** Sharper hero positioning and primary CTA, brand statement, six service areas, deeper case studies (problem, audience, objectives, engineering decisions, verified outcome, contextual CTA), contact trust and next-step copy, optional privacy-conscious analytics, generated `robots.txt` / `sitemap.xml` / noindex 404, Arabic static fallback, and CI verification gates before deployment. No invented results or client claims.

## Out of scope

Deployment, CMS, backend or auth, prerendering, third-party analytics scripts, and installing new skills. Analytics is limited to the optional first-party endpoint in §5 (off by default, no cookies or personal data). Superpowers is not installed here, so its discipline is kept (direction before code, one stage at a time, honest verification) without claiming it ran.

## Appendix A: sources consulted (2026-12-04)

Read in full unless marked "link only".

- GitHub profile: https://github.com/sayedsaad96/
- GitHub repository list (truncated at 19 of 29): https://api.github.com/users/sayedsaad96/repos?per_page=100&type=owner&sort=updated
- Google Play developer page (4 apps): https://play.google.com/store/apps/developer?id=El-Sayed+Saad
- Talia Quran on Play: https://play.google.com/store/apps/details?id=com.talia.quran
- Annex Group on Play (link only, details to capture in stage 3): https://play.google.com/store/apps/details?id=com.soukiie.annex_group
- TaskLoom on Play: https://play.google.com/store/apps/details?id=com.soukiie.taskloom
- TalentedIn on Play: https://play.google.com/store/apps/details?id=com.soukiie.talentedin
- Repositories: https://github.com/sayedsaad96/talia_quran · https://github.com/sayedsaad96/mini_business_os · https://github.com/sayedsaad96/sales_order_app · https://github.com/sayedsaad96/TalentedIn · https://github.com/sayedsaad96/Savvly_expenses_tracker
- Talia privacy policy (link from the Play listing): https://sayedsaad96.github.io/Talia_Privecy_Policy/
- Packages: https://pub.dev/packages/material_ui · https://pub.dev/packages/go_router · https://pub.dev/packages/flutter_riverpod · https://pub.dev/packages/url_launcher · https://pub.dev/packages/http · https://pub.dev/packages/web
- go_router source, fragment handling: https://raw.githubusercontent.com/flutter/packages/main/packages/go_router/lib/src/configuration.dart
- Skills leaderboard (`npx skills find flutter`, 2026-12-04): official `flutter/agent-plugins` skills exist on https://skills.sh/ (including `flutter-apply-architecture-best-practices`, `flutter-build-responsive-layout`, `flutter-fix-layout-issues`, `flutter-add-widget-test`, `flutter-setup-declarative-routing`, `flutter-setup-localization`, `flutter-use-http-package`, `flutter-improving-accessibility`), plus `dart-lang/skills@dart-add-unit-test`. Three core `flutter/agent-plugins` skills are installed locally alongside `flutter-expert`, `frontend-design`, `ui-ux-pro-max`, `improve-animations`, `clean-code-guard`, `test-guard`, and the 11 local `flutter-ui-ux-skills` files.

Not opened: the LinkedIn profile itself, the Facebook profile linked from GitHub, any Facebook or third-party listing.

## Appendix B: public values to use as defaults

All of these are public and were supplied by you or published on your own listings. Each is overridable by a define from §5.

| Value | Source |
|---|---|
| Name: Sayed Saad | Brief |
| Title: Flutter Developer & Digital Product Builder | Brief |
| Location: Cairo, Egypt | Brief and GitHub profile |
| GitHub: `https://github.com/sayedsaad96/` | Brief |
| LinkedIn: `https://linkedin.com/in/sayed-saad-173642365` | Link on your GitHub profile |
| Google Play: `https://play.google.com/store/apps/developer?id=El-Sayed+Saad` | Brief |
| Email: `elsayed.saad2014@feps.edu.eg` | Developer email on your Play listings |
| Alternative email: `soukiie96@gmail.com` | Support email on the TalentedIn listing (not used unless you choose it) |
| WhatsApp, CV, contact endpoint, production domain | Not available; stay empty |

## Appendix C: skills available for this work

| Skill / Tool | Use | Constraint |
|---|---|---|
| `flutter-ui-ux` + 10 specialist skills in `D:\Flutter\flutter-ui-ux-skills\skills\` | Process gate & specialist Flutter UI/UX guidance (visual systems, responsive layout, inclusive RTL/a11y, motion, engineering, polish, verification) | Loaded as local markdown references |
| `flutter-apply-architecture-best-practices`, `flutter-build-responsive-layout`, `flutter-fix-layout-issues`, `flutter-expert` | Installed Flutter architecture, responsive `LayoutBuilder`, and layout debugging skills | `flutter-expert` Riverpod examples predate 3.0; adapt to manual Riverpod 3.5 `Notifier`s and `material_ui` |
| `frontend-design` & `ui-ux-pro-max` | Editorial direction check, Flutter web stack rules (`kIsWeb`, `Semantics`), pre-delivery QA checklist | Follow the bespoke palette/type in §2 rather than generic defaults |
| `clean-code-guard` & `test-guard` | Code and test quality gate before finalizing | Keep refactors focused and avoid bloated tests |
| `browser` subagent | Visual QA in a real browser (`localhost` serving `build/web`) | Emulated viewports only; real physical devices remain unverified |
| `find-skills` (`npx skills find flutter`) | Discovered additional official `flutter/agent-plugins` skills on `skills.sh` | Do not install new global skills without explicit user confirmation |
