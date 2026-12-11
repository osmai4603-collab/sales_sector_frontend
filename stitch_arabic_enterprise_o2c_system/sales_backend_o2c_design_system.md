---
name: "Sales Backend O2C — Operational Enterprise"
description: "Arabic-first RTL enterprise Order-to-Cash design system with restrained neutral surfaces, crisp 1px borders, WCAG 2.2 AA Light and Dark modes, and tabular monospace financial precision."
---

# Design System and Visual Direction

## Document control

- Product/project: `sales_backend` — Order-to-Cash Modular Monolith
- Artifact ID: `UX-DOC-DESIGN`
- Version / status: `0.2.0` / `Draft` (Phases 6, 8, 9)
- Owner/approver: `Pending` (Product / UX)
- Last reviewed: `2026-12-11`

## Overview

**Selected visual direction:** **Restrained Operational / Enterprise** with an **Analytical** mode for `SCR-010` (`Operations & Aging Reports`).

- **Brand personality & audience:** Built for commercial sales reps, sales managers, finance/AR teams, and auditors performing high-frequency financial forms, approvals, and data-dense table reviews in Arabic (`RTL`, default) and English (`LTR`).
- **Observable traits:** High-legibility neutral surfaces, restrained accent color reserved for primary actions and focus rings, explicit semantic status colors paired with icons/text, crisp `1px` borders to separate dense financial regions, and tabular numerals.
- **Intentionally avoids:** Decorative gradients, glassmorphism, promotional banners, low-contrast pastel text, and hiding critical state behind hover-only interactions.

## Colors

Light Mode is the default initial preview, with Dark Mode as an independent first-class theme. Every foreground/background pair is mathematically verified for WCAG 2.2 AA (`>= 4.5:1` for text, `>= 3:1` for interactive control borders and focus rings).

- **Decorative vs. Interactive Borders:** `border-default` (`#D0D7DE` Light / `#30363D` Dark) is restricted to decorative dividers and table gridlines. All interactive inputs, buttons, checkboxes, and selects must use `border-control` (`#858E98` Light `3.32:1` / `#6E7681` Dark `3.77:1`).
- **Status Badges:** Always pair semantic background/foreground colors with an icon and text label inside a `9999px` pill. Never rely on color alone.

```yaml
colors:
  light:
    canvas: "#F6F8FA"
    surface: "#FFFFFF"
    on-surface: "#1F2328"
    on-surface-secondary: "#57606A"
    subtle: "#EEF2F6"
    on-subtle: "#1F2328"
    border-default: "#D0D7DE"
    border-control: "#858E98"
    primary: "#0969DA"
    on-primary: "#FFFFFF"
    focus-ring: "#0550AE"
    success: "#DAFBE1"
    on-success: "#116329"
    warning: "#FFF8C5"
    on-warning: "#7D4E00"
    danger: "#FFEBE9"
    on-danger: "#A40E26"
    info: "#DDF4FF"
    on-info: "#0550AE"
  dark:
    canvas: "#0D1117"
    surface: "#161B22"
    on-surface: "#F0F6FC"
    on-surface-secondary: "#9198A1"
    subtle: "#1F2630"
    on-subtle: "#F0F6FC"
    border-default: "#30363D"
    border-control: "#6E7681"
    primary: "#4493F8"
    on-primary: "#0D1117"
    focus-ring: "#79C0FF"
    success: "#122B1A"
    on-success: "#56D364"
    warning: "#2B210B"
    on-warning: "#E3B341"
    danger: "#331418"
    on-danger: "#FF7B72"
    info: "#12263A"
    on-info: "#79C0FF"
```

## Typography

**IBM Plex Sans Arabic** handles all Arabic (`RTL`) and English (`LTR`) UI copy, with `lineHeight >= 1.5` on body text for clear Arabic diacritic clearance. **IBM Plex Mono** with `font-variant-numeric: tabular-nums` and `dir="ltr"` isolation is mandatory for all monetary figures, quantities, SKUs, UUIDs, `correlation_id` values, and Gregorian dates (`YYYY-MM-DD`).

```yaml
typography:
  display:
    fontFamily: "IBM Plex Sans Arabic"
    fontSize: 24px
    fontWeight: 600
    lineHeight: 1.35
  heading:
    fontFamily: "IBM Plex Sans Arabic"
    fontSize: 18px
    fontWeight: 600
    lineHeight: 1.4
  body:
    fontFamily: "IBM Plex Sans Arabic"
    fontSize: 14px
    fontWeight: 400
    lineHeight: 1.5
  label:
    fontFamily: "IBM Plex Sans Arabic"
    fontSize: 13px
    fontWeight: 500
    lineHeight: 1.4
  caption:
    fontFamily: "IBM Plex Sans Arabic"
    fontSize: 12px
    fontWeight: 400
    lineHeight: 1.4
  numeric:
    fontFamily: "IBM Plex Mono"
    fontSize: 14px
    fontWeight: 500
    lineHeight: 1.4
    fontFeature: '"tnum" 1'
```

### Iconography & RTL Rules

- **Directional icons (mirror in RTL):** Back/forward arrows, sidebar collapse chevrons, pagination next/prev, breadcrumbs.
- **Non-directional icons (do NOT mirror):** Checkmarks, warning/error triangles, lock (SoD), currency/calculator, calendar, search magnifier.

## Layout & Spacing

- **Grid & widths:** Fluid workspace up to `1440px` max-width; 12-column CSS Grid on desktop (`>= 1024px`), targeting `1440x900` desktop web and responsive tablet/narrow viewports (`< 1024px`).
- **Spacing scale:** 4px base (`4`, `8`, `12`, `16`, `24`, `32`, `48`).
- **Density modes:** `Standard` (default forms & workspaces) and `Compact` (`36px` row height for high-volume tables in `SCR-003`, `SCR-006`, `SCR-010`).

```yaml
spacing:
  xs: 4px
  sm: 8px
  md: 12px
  lg: 16px
  xl: 24px
  2xl: 32px
  3xl: 48px
```

## Elevation & Depth

- **Light Mode:** Uses crisp `1px solid` borders (`border-default`) for cards, panels, and table gridlines, reserving subtle ambient shadows strictly for floating modals, drawers, and dropdowns.
- **Dark Mode:** Relies on deliberate tonal surface stepping (`#0D1117` canvas -> `#161B22` surface -> `#1F2630` subtle) and `1px` `#30363D` borders rather than drop shadows.
- **Prohibited:** Glassmorphism, backdrop blurs, and decorative gradients.

## Shapes

Cards, inputs, buttons, and drawers use a restrained `6px` corner radius (`rounded`). Status badges and language pills use `9999px` (`rounded-pill`).

```yaml
rounded:
  DEFAULT: 6px
  control: 6px
  card: 6px
  pill: 9999px
```

## Motion & Micro-interaction

Functional micro-transitions only (`150ms`–`200ms` ease-out for drawers and modals, `100ms` for interactive state feedback). Zero decorative animations. Honor `prefers-reduced-motion: reduce` by replacing slide/fade transitions with instant state changes.

```yaml
motion:
  state-change:
    duration: 100ms
    delay: 0ms
    timingFunction: ease-out
  surface-enter:
    duration: 180ms
    delay: 0ms
    timingFunction: ease-out
  surface-exit:
    duration: 150ms
    delay: 0ms
    timingFunction: ease-in
```

## Voice & Content Strategy

- **Voice:** Clear, direct, operational Arabic (`ar`, initial/fallback) and English (`en`); avoid blame or raw HTTP/SQL jargon.
- **Error pattern:** `[What happened] + [Why / Rule] + [What to do next] + [Copyable correlation_id on 403/5xx]`.
- **Terminology:** Use `أمر بيع` (Sales Order), `عرض سعر` (Quotation), `مُرحّل تجاريًا` (Commercially Posted vs. Accounting Posted), `إشعار دائن / إشعار مدين` (Credit Note / Debit Note), and `فصل المهام (SoD)` (Segregation of Duties).
- **Numbers & Dates:** Western Arabic digits (`0-9`), `tabular-nums`, `CurrencyPlaces` (`3` for YER/KWD/BHD/OMR, `0` for JPY, `2` default), Gregorian `YYYY-MM-DD` in `Asia/Aden` (`UTC+03:00`), always isolated in `<bdi dir="ltr">`.

## Components

Component implementations live as individual HTML sticker sheet files in
`components/`. Each file contains the canonical, styled HTML components with
`<!-- COMPONENT: name -->` comment markers. Read each file before use.

- **Badge** → `@components/badge.html` — `badge-numeric`, `badge-dot`
- **Banner** → `@components/banner.html` — `banner-info`, `banner-with-action`, `banner-dismissible`
- **Button** → `@components/button.html` — `button-primary`, `button-icon`, `button-with-icon`
- **Input Field** → `@components/input-field.html` — `input-field-text`, `input-field-icon`
- **Table** → `@components/table.html` — `table-standard`, `table-interactive`, `table-selectable`
