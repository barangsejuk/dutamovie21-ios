# REA Analysis: arringtonaccuracy.com (Dutamovie21)

## 1. Target & Capture Summary
- **Target URL:** `https://arringtonaccuracy.com/`
- **Page Title:** `Dutamovie21 - Situs Resmi Nonton Dan Download Film LK21, Rebahin, Layarkaca21 Tanpa Buffering`
- **REA Operations Run:**
  - `list_browser_targets` (`ev_7865bb0fdb167d7b5a011f8a378d6eba72d1945251680069fecdf0d68a5c5c7a`)
  - `inspect_web_page` (`ev_8909c4f550dd8fa7e9bcb0d0bd21e53fe7f1b0e08efd3da205d5fdff6bc3f0bf`)
  - `analyze_web_bundle` (`ev_345fb0e3e66d6bf59b766e5e9a4a8868e0a3f3b5acdf5df01bd15917d6275fa1`)
  - `capture_web_screenshot` + `inspect_analysis_view` (`scripts`, `resources`)

## 2. DOM, Resource & Bundle Telemetry
- **DOM Nodes:** `6,728`
- **Accessibility Nodes:** `6,052`
- **First-Party Scripts Observed:** `8` (`parsed_scripts: 8`, `parse_failures: 0`, `visited_ast_nodes: 56,368`)
  - WordPress jQuery `3.7.1` (`wp-includes/js/jquery/jquery.min.js`) & `jquery-migrate` `3.4.1`
  - `muvipro` theme bundle (`wp-content/themes/muvipro/js/js-plugin-min.js?ver=2.1.9`)
  - 4 Autoptimize single JS files (`autoptimize_single_*.js`)
  - Inline document script (`398` chars)
- **Resources & Third-Party Exclusions:** `118` same-origin resources (primarily `152x228`, `170x255`, `60x90` `.jpg` and `.webp` poster thumbnails) plus `13` disallowed-origin resources (analytics/counters/font CDN) and `10` unsupported-URL resources.
- **Static Bundle Findings:**
  - `chunks: 8`, `routes: 1`, `endpoints: 0` (static catalog HTML rendered server-side by WordPress `muvipro` theme with one `call:fetch` site in `autoptimize_single_ddeb1ddd0320ff3367d8983b498ebace.js` whose URL argument is dynamically constructed).
  - Unreachable third-party telemetry observed in browser diagnostics: `google-analytics.com`, `s10.histats.com`, `mc.yandex.ru` (`ERR_NAME_NOT_RESOLVED`).

## 3. Public WordPress REST API (Verified Endpoints)
Rather than scraping HTML or third-party stream embeds, the native iOS app uses the clean, public WordPress REST v2 catalog endpoints verified directly (`HTTP 200`):
- `GET /wp-json/wp/v2/posts?per_page=24&_embed` (supports `page`, `search`, `categories`, `muvicountry`, `muviquality`, `muviyear`)
- `GET /wp-json/wp/v2/categories?per_page=100&orderby=count&order=desc`
  - Verified IDs: `Box-Office` (`1088`), `Serial TV` (`1073`), `Animasi` (`1074`), `Animation` (`1113`), `Drama` (`6`), `Comedy` (`4`), `Thriller` (`13`), `Action` (`2`), `Horror` (`9`)
- `GET /wp-json/wp/v2/muvicountry?per_page=40&orderby=count&order=desc`
  - Verified IDs: `USA` (`1031`), `Japan` (`1119`), `Korea` (`675`), `China` (`324`), `United Kingdom` (`1030`), `Indonesia` (`2610`)
- `GET /wp-json/wp/v2/muviquality?per_page=20&orderby=count&order=desc`
- `GET /wp-json/wp/v2/muviyear?per_page=15&orderby=name&order=desc`

## 4. iOS Adaptation & Antislop Improvements
1. **Ad & Tracker Stripping:** Removed all top/mid-page promotional banners (`IBOSPORT`, `IDKS`, `DEWASPORT88`, `KLIKZEUS`) and failed third-party analytics calls.
2. **Safe Catalog Filter (Default ON):** Excludes adult/17+/18+ taxonomies (`kelas-bintang`, `jav-hd`, `semi`, `hentai`, `vivamax`, `17`, `18`) by default, toggleable in Settings.
3. **Compliance:** Metadata discovery + local watchlist + `SFSafariViewController` hand-off to the official listing URL. Zero stream extraction, zero DRM circumvention, zero Cloudflare/CAPTCHA bypasses.
4. **WCAG AA Contrast Fixes (`R-25`):** Replaced low-contrast `#999999` web labels (`2.85:1`) with `#595959` (`7.00:1`) and replaced `#5CB85C` secondary buttons (`2.48:1`) with the unified `#C90941` Duta Crimson accent (`5.84:1`) plus dark Cinema Charcoal (`#14161A`) support.
