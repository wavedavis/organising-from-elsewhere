/** @type {import('tailwindcss').Config} */
export default {
  content: ['./src/**/*.{astro,html,js,jsx,md,mdx,svelte,ts,tsx,vue}'],
  darkMode: 'class',
  theme: {
    extend: {
      fontFamily: {
        'wittgenstein': ['var(--font-wittgenstein)', 'serif'],
        'satoshi': ['var(--font-satoshi)', 'sans-serif'],
      },
    },
  },
  plugins: [],
}