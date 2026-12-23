/** @type {import('tailwindcss').Config} */
export default {
  content: ['./src/**/*.{astro,html,js,jsx,md,mdx,ts,tsx}'],
  darkMode: 'class', // dark mode only; `dark` is applied on <html> and never toggled
  theme: {
    extend: {
      colors: {
        bg: {
          DEFAULT: '#0a0a0a', // page background
          surface: '#141417', // raised card
          muted: '#1f1f23', // dividers, deep surfaces
        },
        fg: {
          DEFAULT: '#e5e5e5', // primary text
          muted: '#9ca3af', // secondary text
          subtle: '#6b7280', // metadata, timestamps, section labels
          disabled: '#4b5563',
        },
        accent: {
          DEFAULT: '#10b981', // emerald — the ONE accent color
          muted: 'rgba(16, 185, 129, 0.12)', // accent background tint
          border: 'rgba(16, 185, 129, 0.4)', // accent-outlined buttons
        },
        border: {
          DEFAULT: '#1f1f23', // default hairline
          strong: '#2a2a2f', // emphasized divider
        },
      },
      fontFamily: {
        sans: ['Inter', 'ui-sans-serif', 'system-ui', 'sans-serif'],
        mono: ['JetBrains Mono', 'ui-monospace', 'SFMono-Regular', 'monospace'],
      },
      fontSize: {
        // [size, { lineHeight, fontWeight }] — only weights 400 and 500
        xs: ['11px', { lineHeight: '1.5', fontWeight: '400' }], // section labels, metadata
        sm: ['13px', { lineHeight: '1.6', fontWeight: '400' }], // body secondary, card copy
        base: ['15px', { lineHeight: '1.7', fontWeight: '400' }], // body primary
        lg: ['18px', { lineHeight: '1.5', fontWeight: '500' }], // card titles
        xl: ['22px', { lineHeight: '1.3', fontWeight: '500' }], // section headers
        '2xl': ['28px', { lineHeight: '1.2', fontWeight: '500' }], // hero name
        '3xl': ['36px', { lineHeight: '1.1', fontWeight: '500' }], // page titles (deep pages only)
      },
      letterSpacing: {
        tightish: '-0.01em', // text-2xl and up
        label: '0.08em', // uppercase section labels
      },
      borderRadius: {
        DEFAULT: '6px',
        lg: '6px',
        xl: '12px', // cards
      },
      keyframes: {
        blink: {
          '0%, 49%': { opacity: '1' },
          '50%, 100%': { opacity: '0' },
        },
        'fade-in': {
          from: { opacity: '0' },
          to: { opacity: '1' },
        },
      },
      animation: {
        blink: 'blink 1s steps(1) infinite',
        'fade-in': 'fade-in 200ms ease-out',
      },
    },
  },
  plugins: [],
}
