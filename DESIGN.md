---
version: alpha
name: Dutamovie21 Editorial Cinema
description: Editorial cinema catalog design system extracted from arringtonaccuracy.com (Dutamovie21), pairing Daylight Canvas and Cinema Charcoal surfaces with WCAG-verified Duta Crimson accents.
colors:
  primary: "#14161A"
  surface-dark: "#1C1F26"
  on-dark: "#F4F4F6"
  muted-dark: "#A8AEBA"
  neutral: "#F5F5F5"
  surface-light: "#FFFFFF"
  on-light: "#212121"
  muted-light: "#595959"
  tertiary: "#C90941"
  tertiary-pressed: "#A70836"
  on-tertiary: "#FFFFFF"
  accent-dark: "#FF5C8A"
  danger-bg: "#3B121D"
  on-danger: "#FFD6E0"
typography:
  h1:
    fontFamily: SF Pro Display
    fontSize: 1.75rem
    fontWeight: 700
    lineHeight: 1.15
    letterSpacing: "-0.02em"
  h2:
    fontFamily: SF Pro Display
    fontSize: 1.25rem
    fontWeight: 600
    lineHeight: 1.2
    letterSpacing: "-0.01em"
  title-row:
    fontFamily: SF Pro Text
    fontSize: 1rem
    fontWeight: 600
    lineHeight: 1.3
  body-md:
    fontFamily: SF Pro Text
    fontSize: 0.9375rem
    fontWeight: 400
    lineHeight: 1.45
  label-sm:
    fontFamily: SF Pro Text
    fontSize: 0.75rem
    fontWeight: 600
    lineHeight: 1.2
  index-mono:
    fontFamily: SF Mono
    fontSize: 0.8125rem
    fontWeight: 600
    lineHeight: 1.2
rounded:
  xs: 4px
  sm: 5px
  md: 10px
  lg: 14px
spacing:
  xs: 4px
  sm: 8px
  md: 12px
  lg: 16px
  xl: 24px
  xxl: 32px
components:
  button-primary:
    backgroundColor: "{colors.tertiary}"
    textColor: "{colors.on-tertiary}"
    rounded: "{rounded.sm}"
    padding: 12px
  button-primary-active:
    backgroundColor: "{colors.tertiary-pressed}"
    textColor: "{colors.on-tertiary}"
    rounded: "{rounded.sm}"
    padding: 12px
  catalog-card-dark:
    backgroundColor: "{colors.surface-dark}"
    textColor: "{colors.on-dark}"
    rounded: "{rounded.md}"
    padding: 12px
  catalog-card-light:
    backgroundColor: "{colors.surface-light}"
    textColor: "{colors.on-light}"
    rounded: "{rounded.md}"
    padding: 12px
  badge-meta-dark:
    backgroundColor: "{colors.primary}"
    textColor: "{colors.muted-dark}"
    rounded: "{rounded.xs}"
    padding: 4px
  badge-meta-light:
    backgroundColor: "{colors.neutral}"
    textColor: "{colors.muted-light}"
    rounded: "{rounded.xs}"
    padding: 4px
  filter-chip-dark:
    backgroundColor: "{colors.surface-dark}"
    textColor: "{colors.muted-dark}"
    rounded: "{rounded.sm}"
    padding: 8px
  filter-chip-selected:
    backgroundColor: "{colors.tertiary}"
    textColor: "{colors.on-tertiary}"
    rounded: "{rounded.sm}"
    padding: 8px
  link-action-dark:
    backgroundColor: "{colors.surface-dark}"
    textColor: "{colors.accent-dark}"
    rounded: "{rounded.sm}"
    padding: 8px
  error-banner:
    backgroundColor: "{colors.danger-bg}"
    textColor: "{colors.on-danger}"
    rounded: "{rounded.sm}"
    padding: 12px
---

## Overview

Reading this as: native iOS cinema catalog and editorial discovery app for readers of arringtonaccuracy.com (Dutamovie21), in a print-editorial cinema visual language derived from measured web tokens, dial ENERGY 2 / RHYTHM 2 / MOTION 1.

The web site pairs a light `#F5F5F5` catalog canvas and crisp `#FFFFFF` title cards with a dark `#222222` footer and signature `#E50A4A` crimson accents, while relying on small `#999999` metadata and `#5CB85C` secondary buttons that fail WCAG AA contrast. This design system preserves the crimson-and-paper brand identity while upgrading muted labels and secondary surfaces so every screen passes WCAG AA in both light and dark modes, stripping all third-party gambling and pop-under ad banners.

Design decisions and their one-line purposes (`antislop` R-31):
- **Palette**: Single deliberate Duta Crimson (`#C90941` / `#A70836`) accent over neutral Daylight Canvas (`#F5F5F5`) and Cinema Charcoal (`#14161A`) surfaces keeps focus on poster artwork and passes WCAG AA across every pairing (`R-25`, `R-29`).
- **Layout**: RHYTHM 2 alternates a wide Featured Spotlight hero, horizontal category poster rails (`Box-Office`, `Serial TV`, `Animation`, `Indonesia`), and compact vertical latest-release rows so sections do not repeat a uniform card template (`R-05`, `R-14`).
- **Typography**: System `SF Pro Display` and `SF Pro Text` ensure crisp multi-script legibility across Indonesian, English, Korean, and Japanese titles, while `SF Mono` tabular figures align release years and category counts without jitter (`R-06`).
- **Spacing**: `12px` card gaps and `16px` page gutters provide breathable poster density on compact phones while preserving `44x44pt` minimum tap targets (`R-03`).
- **Cards**: Poster artwork uses `5px` (`sm`) radius matching the web baseline, while grouped editorial cards and hero containers step up to `10px` (`md`) and `14px` (`lg`) (`R-11`).
- **Icons**: Standard Apple SF Symbols (`film`, `magnifyingglass`, `bookmark`, `safari`, `slider.horizontal.3`) communicate catalog actions cleanly with zero decorative sparkles or emoji (`R-04`).

## Colors

- **Cinema Charcoal (`{colors.primary}`, `#14161A`)**: Dark-mode canvas adapted from the measured footer surface (`#222222`).
- **Slate Surface (`{colors.surface-dark}`, `#1C1F26`)**: Dark-mode card mats, filter pills, and detail sheets.
- **Screen Chalk (`{colors.on-dark}`, `#F4F4F6`)**: Primary dark-mode foreground text (16.49:1 contrast on Cinema Charcoal).
- **Muted Slate (`{colors.muted-dark}`, `#A8AEBA`)**: Dark-mode secondary metadata, genres, and dates (7.40:1 contrast on Slate Surface).
- **Daylight Canvas (`{colors.neutral}`, `#F5F5F5`)**: Exact measured light-mode canvas from `arringtonaccuracy.com`.
- **Card Paper (`{colors.surface-light}`, `#FFFFFF`)**: Exact measured light-mode card and navigation surface.
- **Deep Ink (`{colors.on-light}`, `#212121`)**: Exact measured light-mode primary ink (14.77:1 on Daylight Canvas).
- **Graphite Muted (`{colors.muted-light}`, `#595959`)**: Accessible secondary ink upgrading web `#999999` (7.00:1 on Card Paper, 6.42:1 on Daylight Canvas).
- **Duta Crimson (`{colors.tertiary}`, `#C90941`)**: Primary accessible crimson CTA and active filter fill (5.84:1 contrast with `{colors.on-tertiary}`).
- **Crimson Pressed (`{colors.tertiary-pressed}`, `#A70836`)**: Exact measured darker crimson pressed state (7.69:1 contrast with `{colors.on-tertiary}`).
- **Crimson Bright (`{colors.accent-dark}`, `#FF5C8A`)**: Dark-mode text link and active status highlight (6.17:1 on Cinema Charcoal, 5.61:1 on Slate Surface).
- **Danger Fill (`{colors.danger-bg}`, `#3B121D`) & Error Ink (`{colors.on-danger}`, `#FFD6E0`)**: Network and catalog error banner (12.36:1 contrast).

## Typography

All titles, synopses, navigation tabs, and filter chips use native `SF Pro Display` and `SF Pro Text` in sentence or title case without wide-tracked all-caps headings. `SF Mono` with `.monospacedDigit()` is restricted to release years (`2026`), quality tags (`HD`), and real WordPress taxonomy counts.

## Layout

Base grid uses a `4px` unit (`spacing.xs`).
- Compact portrait (iPhone): Featured Spotlight hero above horizontal category rails (`132x198pt` 2:3 posters) and vertical latest-release rows with `16px` horizontal padding; Browse switches to a 2-column poster grid.
- Regular width (iPad and landscape): Featured Spotlight uses a side-by-side poster and editorial summary card, and Browse expands to a 4-column poster grid with `24px` outer margins.
- Every interactive control enforces a `44x44pt` minimum touch target (`R-03`).

## Elevation & Depth

Surfaces rely on tonal contrast and `1px` hairline borders rather than floating shadows or stacked glass blur (`R-10`, `R-12`). Poster title captions sit over a `rgba(0,0,0,0.68)` bottom gradient scrim so white overlay titles stay legible over bright artwork (`R-25`).

## Shapes

Measured corner radii from the web capture establish a clear hierarchy (`R-11`):
- `xs` (`4px`): Quality badges (`HD`, `HDTS`, `HDCAM`) and release year tags.
- `sm` (`5px`): Poster artwork thumbnails, filter chips, and primary action buttons (exact web `5px` radius).
- `md` (`10px`): Latest-release rows and detail metadata cards (exact web `10px` radius).
- `lg` (`14px`): Featured Spotlight hero container and modal sheets.

## Components

- **`button-primary` & `button-primary-active`**: One primary Duta Crimson action per detail sheet or state view (`Open Official Listing`, `Retry`, `Reset Filters`).
- **`catalog-card-light` & `catalog-card-dark`**: Supports both 2:3 poster grid tiles and horizontal media rows with full two-line titles, director/country metadata, quality tag, and a `44x44pt` bookmark toggle.
- **`filter-chip-dark` & `filter-chip-selected`**: `5px` rounded category and country filter chips pairing background fill with font weight and border contrast (`R-25`).
- **`error-banner`**: Inline status banner with explicit failure summary and immediate `Retry` trigger (`R-27`).

## Do's and Don'ts

- **Do** consume colors, spacing, typography, and radii exclusively from `DesignTokens.swift`, supporting both Daylight Canvas and Cinema Charcoal modes cleanly (`R-34`).
- **Do** enforce `44x44pt` minimum tap areas, VoiceOver labels, and explicit loading, empty, and error views (`R-27`, `R-39`).
- **Do** strip all third-party gambling banners and keep the default Safe Catalog Filter enabled for family-safe browsing.
- **Don't** use em dashes (`\u2014`) in UI strings, alerts, or documentation (`R-02`).
- **Don't** invent ratings, view counts, or stream scrapers (`R-17`, `R-36`).
- **Don't** render non-functional controls or dead navigation tabs (`R-24`, `R-26`).
