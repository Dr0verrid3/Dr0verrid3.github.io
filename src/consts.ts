export const SITE = {
  name: 'Piyush Pranav',
  tagline: 'Security engineer who builds.', // one short line for og:description — TODO: refine
  description:
    'Security engineer and developer. Offensive and defensive security, tooling, and the occasional writeup.', // TODO: refine for <meta name="description">
  url: 'https://ppranav.in',
  email: 'bournepiyush@gmail.com',
  github: 'Dr0verrid3', // GitHub username only, not URL
  linkedin: 'TODO', // LinkedIn vanity URL slug — owner supplies
  location: 'Bengaluru, India',
  lab_subdomain: 'lab.ppranav.in',
} as const

export const NAV = [
  { href: '#about', label: 'about' },
  { href: '#work', label: 'work' },
  { href: '/writing', label: 'writing' },
  { href: '#contact', label: 'contact' },
] as const
