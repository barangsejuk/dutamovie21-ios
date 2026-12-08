# Dutamovie21 for iOS (`v1.0.0`)

Native SwiftUI catalog and editorial discovery app (`iOS 16.0+`, `arm64`, Bundle ID `io.barangsejuk.dutamovie21`) derived from REA analysis and Antislop pixel extraction of `https://arringtonaccuracy.com/`.

## Architecture

```mermaid
flowchart LR
    WP["arringtonaccuracy.com WP REST v2 (/posts, /categories, /muvicountry)"] --> Service["WordPressCatalogService"]
    Service --> Store["CatalogStore (Safe Filter + Bookmarks + History)"]
    Store --> Home["HomeCatalogView (Spotlight + Shelves + Latest Rows)"]
    Store --> Browse["BrowseCatalogView (Search + Genre/Country Filters)"]
    Store --> Detail["TitleDetailView (Credits + Synopsis + SafariView)"]
```

## Key Design & Compliance Decisions

- **Public WordPress REST API Only**: Consumes `/wp-json/wp/v2/posts?_embed`, `/categories`, and `/muvicountry` with zero HTML scraping, zero stream extractors, and zero DRM/CAPTCHA circumvention.
- **Ad-Free & Safe Filter by Default**: Excludes web promotional/gambling banners and applies a default-ON Safe Catalog Filter for `17+`/`18+`/adult taxonomies (configurable in Settings).
- **Antislop Design System (`DESIGN.md` + `tokens.json`)**:
  - Daylight Canvas (`#F5F5F5`) and Card Paper (`#FFFFFF`) light mode paired with Cinema Charcoal (`#14161A`) and Slate Surface (`#1C1F26`) dark mode.
  - Duta Crimson (`#C90941` / `#A70836`) primary accent and upgraded `#595959` muted labels so every pair passes WCAG AA (`>= 4.5:1`).
  - `44x44pt` minimum tap targets and explicit Loading, Empty, and Error states on every data screen.
- **Empty Entitlements**: `App/Dutamovie21.entitlements` contains an empty `<dict/>` so the unsigned `.ipa` installs cleanly via TrollStore, signing certificates, iLoader, SideStore, or LiveContainer.
