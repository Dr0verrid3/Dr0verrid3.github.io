# Design system

Minimalist professional dark mode with emerald accent. Content-first. Terminal aesthetic kept to subtle flourishes.

## Color tokens

Define in `tailwind.config.mjs` under `theme.extend.colors`:

```js
colors: {
  bg: {
    DEFAULT: '#0a0a0a',   // page background
    surface: '#141417',   // raised card
    muted:   '#1f1f23',   // dividers, deep surfaces
  },
  fg: {
    DEFAULT:  '#e5e5e5',  // primary text
    muted:    '#9ca3af',  // secondary text
    subtle:   '#6b7280',  // metadata, timestamps, section labels
    disabled: '#4b5563',
  },
  accent: {
    DEFAULT: '#10b981',   // emerald — the ONE accent color
    muted:   'rgba(16, 185, 129, 0.12)',  // accent background tint
    border:  'rgba(16, 185, 129, 0.4)',   // accent-outlined buttons
  },
  border: {
    DEFAULT: '#1f1f23',   // default hairline
    strong:  '#2a2a2f',   // emphasized divider
  },
}
```

### Rules for using the accent

- One accent emphasis per screen region. If the hero has an accented CTA, the nav should not also accent a link.
- Accent on: active nav item, primary CTA, tag `security`, arrows (`→`), prompt character (`$`), link hover.
- Never fill large shapes with accent. Only lines, borders, text, and small badges.

## Typography

Fonts (self-hosted via `@fontsource/inter` and `@fontsource/jetbrains-mono`):

- Sans: `Inter`, with system fallback
- Mono: `JetBrains Mono`, with system fallback

Scale (Tailwind extend):

| Token          | Size  | Line-height | Weight | Use                              |
|----------------|-------|-------------|--------|----------------------------------|
| `text-xs`      | 11px  | 1.5         | 400    | Section labels, metadata         |
| `text-sm`      | 13px  | 1.6         | 400    | Body secondary, card copy        |
| `text-base`    | 15px  | 1.7         | 400    | Body primary                     |
| `text-lg`      | 18px  | 1.5         | 500    | Card titles                      |
| `text-xl`      | 22px  | 1.3         | 500    | Section headers                  |
| `text-2xl`     | 28px  | 1.2         | 500    | Hero name                        |
| `text-3xl`     | 36px  | 1.1         | 500    | Page titles (deep pages only)    |

Only weights 400 and 500. Letter-spacing: `-0.01em` for sizes `text-2xl`+, `0.08em uppercase` for section labels.

## Spacing scale

Use Tailwind defaults (4px baseline). Common patterns:

- Section vertical rhythm: `py-16` on desktop, `py-10` on mobile
- Card padding: `p-5` (20px)
- Hero padding: `px-8 pt-12 pb-16`
- Max content width: `max-w-3xl` (768px) centered
- Grid gap: `gap-3` (12px) for card rows, `gap-6` (24px) between content blocks

## Breakpoints

Tailwind defaults. Mobile-first always.

- `sm`: 640px
- `md`: 768px (primary tablet/content breakpoint)
- `lg`: 1024px

## Components

### Nav bar

- Sticky top, `bg-bg/80 backdrop-blur-md`
- Items: `about · work · writing · contact`, mono font, `text-xs`, `text-fg-subtle`
- Active item: `text-fg` with 2px bottom accent border
- Brand mark on left: `<username>` in `text-fg` + `.dev` in `text-accent`

### Terminal prompt flourish

Used sparingly as a section lead-in:

```html
<span class="text-fg-subtle">~</span>
$ <span class="text-accent">whoami</span><cursor/>
```

- Mono font, `text-xs`
- Blinking cursor is a 7×13px accent block with `animate-blink` (1s steps)
- Honor `prefers-reduced-motion`: static cursor, no blink

### Project card

```
┌─────────────────────────────┐
│ [tag]                       │  tag: emerald if security, neutral if dev
│ card title                  │  text-lg text-fg
│ one-line description.       │  text-sm text-fg-muted
└─────────────────────────────┘
```

- `bg-bg-surface`, `border border-border`, `rounded-xl`, `p-5`
- Hover: `border-accent/40`, no transform, no shadow
- Entire card is a link (`<a>` wraps contents)

### Writeup list item

Horizontal row, no card wrapper. Date on left (mono, subtle), title + tag on right. Separates rows with `border-b border-border`.

### Button

- Primary: `border border-accent/40 text-accent px-4 py-2 rounded text-xs hover:bg-accent-muted`
- Secondary: `border border-border-strong text-fg-muted px-4 py-2 rounded text-xs hover:text-fg hover:border-fg-subtle`
- Both buttons: no background by default, always outlined

### Tag

- Base: `px-2 py-0.5 rounded text-xs font-mono`
- `security`: `text-accent bg-accent-muted`
- `dev`: `text-fg-muted bg-bg-muted`
- `research`: same as `security`
- `note`: same as `dev`
- `tool`: same as `dev`
- `ctf`: same as `security`
- `vuln-research`: same as `security`

### Code blocks

- Use Shiki (Astro's built-in) with the `github-dark-default` theme
- Mono font, `text-sm`, `rounded-lg`, `p-4`, `bg-bg-surface`
- Inline code: `bg-bg-muted px-1 py-0.5 rounded text-[0.9em]`

### Section header

- Small label above the content: `text-xs tracking-widest text-fg-subtle uppercase`
- Optional "all →" link on the right: `text-xs text-accent`

### Footer

- Mono font, `text-xs`, `text-fg-subtle`
- Three columns on desktop, stacked on mobile: links · built-with · one cheeky line
- The cheeky line slot is a good place for one of the easter-egg hints (e.g. `press \`\`\`backtick\`\`\` for a terminal`)

## Focus rings

All interactive elements get `focus-visible:ring-2 ring-accent ring-offset-2 ring-offset-bg outline-none`.

## Motion

Keep it minimal.

- `prefers-reduced-motion` honored everywhere.
- Fade-ins on initial page load: 200ms ease-out, nothing else.
- No scroll-triggered animations on the main portfolio. Easter eggs can animate — see `docs/easter-eggs.md`.

## Accessibility checklist

- Every image has `alt`. Decorative images: `alt=""` + `aria-hidden="true"`.
- All text meets WCAG AA contrast against its background (fg on bg = 14.8:1, fg-muted on bg = 7.1:1, accent on bg = 8.6:1).
- Skip link to main content on keyboard focus.
- Nav uses `<nav aria-label="Primary">`.
- Terminal pane easter egg has `role="dialog"` and traps focus when open.
- No color-only signaling: tags carry their category text, not just color.
- Headings follow proper order (`h1` once per page, `h2` for sections, `h3` for sub-sections). Never skip a level.
