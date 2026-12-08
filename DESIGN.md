# Design System Specification (`design.md`)

> Generated directly from measured visual/DOM evidence (`antislop-pixel`). Unmeasured values are omitted rather than guessed.

## 1. Source & Canvas
- **Mode:** Link capture
- **Source:** `https://arringtonaccuracy.com/`
- **Viewport:** 1520x848 CSS px @ dsf 1.25 (full 1520x6240 CSS px)

## 2. CSS Tokens (`:root`)
Ready-to-use custom properties derived strictly from the measured evidence below (unmeasured categories are omitted):

```css
:root {
  --color-bg: #f5f5f5;
  --color-surface-1: #5cb85c;
  --color-surface-2: #e50a4a;
  --color-surface-3: rgba(0, 0, 0, 0.6);
  --color-surface-4: rgba(0, 0, 0, 0.5);
  --color-surface-5: rgba(0, 0, 0, 0.04);
  --color-text: #212121;
  --color-text-2: #ffffff;
  --color-text-3: #e50a4a;
  --color-text-4: #999999;
  --color-border: #e50a4a;
  --color-border-2: #5cb85c;
  --color-border-3: #ffffff;
  --color-accent: #e50a4a;
  --font-body: "Source Sans Pro", "Helvetica Neue", sans-serif;
  --text-h1: 18px;
  --text-h2: 22px;
  --text-h3: 14px;
  --text-body: 15px;
  --leading-body: 21px;
  --radius-sm: 4px;
  --radius-md: 5px;
  --radius-lg: 10px;
  --radius-pill: 50%;
  --shadow-1: rgba(0, 0, 0, 0.3) 0px 12px 10px -10px;
  --shadow-2: rgba(51, 51, 51, 0.2) 0px 3px 6px 0px;
  --shadow-3: rgba(0, 0, 0, 0.075) 0px 1px 1px 0px inset;
}
```

## 3. Color Palette (Measured)
| Token / Hex | Role / Occurrence | Value |
|---|---|---|
| Surface / Fill | observed (202) | `#5cb85c` |
| Surface / Fill | observed (187) | `#e50a4a` |
| Surface / Fill | observed (123) | `rgba(0, 0, 0, 0.6)` |
| Surface / Fill | observed (65) | `rgba(0, 0, 0, 0.5)` |
| Surface / Fill | observed (20) | `rgba(0, 0, 0, 0.04)` |
| Surface / Fill | observed (4) | `#ffffff` |
| Surface / Fill | observed (3) | `#333333` |
| Surface / Fill | observed (2) | `#3b5998` |
| Surface / Fill | observed (2) | `#0088cc` |
| Surface / Fill | observed (2) | `#222222` |
| Surface / Fill | observed (1) | `#f5f5f5` |
| Surface / Fill | observed (1) | `#a70836` |
| Ink / Text | observed (611) | `#ffffff` |
| Ink / Text | observed (154) | `#e50a4a` |
| Ink / Text | observed (119) | `#212121` |
| Ink / Text | observed (108) | `#999999` |
| Ink / Text | observed (6) | `#aaaaaa` |
| Border | observed (117) | `#e50a4a` |
| Border | observed (115) | `#5cb85c` |
| Border | observed (65) | `#ffffff` |
| Border | observed (7) | `#eeeeee` |
| Border | observed (4) | `#dddddd` |
| Border | observed (1) | `#cccccc` |

## 4. Typography
**Loaded / Detected Fonts:** `foundation-icons (400 normal)`, `dashicons (400 normal)`, `Source Sans Pro (400 italic)`, `Source Sans Pro (400 normal)`, `Source Sans Pro (700 normal)`

| Element | Font Size | Weight | Line Height | Letter Spacing | Count |
|---|---|---|---|---|---|
| `<a>` | `12px` | `500` | `12px` | `normal` | 262 |
| `<a>` | `15px` | `500` | `21px` | `normal` | 164 |
| `<time>` | `15px` | `500` | `21px` | `normal` | 116 |
| `<a>` | `12px` | `500` | `16px` | `normal` | 108 |
| `<a>` | `14px` | `500` | `14px` | `normal` | 96 |
| `<a>` | `13px` | `500` | `18.2px` | `normal` | 76 |
| `<span>` | `16px` | `700` | `16px` | `normal` | 31 |
| `<a>` | `16px` | `500` | `20px` | `normal` | 20 |
| `<span>` | `13px` | `500` | `18.2px` | `normal` | 20 |
| `<a>` | `14px` | `500` | `12px` | `normal` | 12 |
| `<span>` | `15px` | `700` | `38px` | `normal` | 11 |
| `<span>` | `14px` | `400` | `30px` | `normal` | 10 |
| `<div>` | `14px` | `500` | `12px` | `normal` | 8 |
| `<span>` | `15px` | `500` | `18px` | `normal` | 8 |

## 5. Layout, Radii, Elevation & Rhythm
- **Border Radii:** `5px` (424x), `50%` (65x), `10px` (40x), `4px` (2x)
- **Box Shadows:**
  - (40x) `rgba(0, 0, 0, 0.3) 0px 12px 10px -10px`
  - (2x) `rgba(51, 51, 51, 0.2) 0px 3px 6px 0px`
  - (1x) `rgba(0, 0, 0, 0.075) 0px 1px 1px 0px inset`

## 6. Contrast & Accessibility Notes (Measured Pairs)
- **Primary Brand Bar:** `#ffffff` on `#e50a4a` (4.68:1 — passes WCAG AA for normal/large text).
- **Primary Body Ink:** `#212121` on `#f5f5f5` (14.8:1) and `#212121` on `#ffffff` (16.1:1 — passes WCAG AAA).
- **Secondary Action (`TRAILER` / `FILM LAINNYA`):** `#ffffff` on `#5cb85c` (2.48:1 — fails WCAG AA for small text; darken green surface or use bold/dark ink in iOS adaptation).
- **Muted Metadata:** `#999999` on `#ffffff` (2.85:1 — fails WCAG AA for small `12px`–`13px` labels; darken to `#666666` or `#595959` in iOS adaptation).
- **Poster Overlay Caption:** `#ffffff` on `rgba(0, 0, 0, 0.6)` scrim over poster art.

## 7. Observed Component Patterns & Information Architecture
- **Platform:** WordPress (`muvipro` theme v2.1.9, Autoptimize-bundled JS, jQuery 3.7.1, `foundation-icons` + `dashicons`).
- **Top Header Bar (`#e50a4a`):** Brand wordmark (`DUTAMOVIE21`), inline search input (`Cari Film`), quick link (`LK21`).
- **Category Sub-Nav (`#ffffff`):** Horizontal links (`Home`, `Movie`, `Serial TV`, `Kelas Bintang`, `JAV HD`, `Semi`, `Animasi`, `Genre`, `Country`, `Iklan`).
- **Hero Poster Slider:** 7-up horizontal poster carousel with prev/next chevron controls (`5px` radius cards, quality badge top-right).
- **Category Poster Grids (8-column desktop):** Section header pill (`#e50a4a` title + `#5cb85c` `FILM LAINNYA` action) above 8-column poster cards (`Box-Office`, `Serial TV`, `Anime Subtitle Indonesia`, `Nonton Film Indonesia`).
  - Card anatomy: 2:3 poster image, top-left rating badge (`rgba(0,0,0,0.6)`), top-right quality/age pill (`HD`, `17+`, `HDTS`, `HDCAM`, `Eps: N`), bottom scrim title.
- **Latest Updates + Trending Sidebar (2-column split):**
  - Left main column: 5-column detailed cards (`#ffffff` surface, `10px` radius, `--shadow-1`), `#e50a4a` title, `#999999` genre/country tags, dual action buttons (`TRAILER` `#5cb85c`, `TONTON` `#e50a4a`), and `Lihat Lebih Banyak` pagination button.
  - Right sidebar (`PALING BANYAK DITONTON HARI INI`): Compact thumbnail + title + genre list.
- **Dark Footer (`#222222` / `#333333`):** About prose block, `POPULAR TAG` and `GENRE FILM` `#e50a4a` tag pills, copyright bar.
