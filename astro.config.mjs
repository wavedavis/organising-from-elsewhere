// @ts-check
import { defineConfig } from 'astro/config';
import mdx from '@astrojs/mdx';
import sitemap from '@astrojs/sitemap';
import tailwindcss from '@tailwindcss/vite';
import { remarkMarginnotesPlugin, marginnoteHandlers } from 'remark-marginnotes';

// https://astro.build/config
export default defineConfig({
  site: process.env.CUSTOM_DOMAIN ? 'https://organisingfromelsewhere.org' : 'https://wowo101.github.io',
  base: process.env.CUSTOM_DOMAIN ? '/' : (process.env.NODE_ENV === 'production' ? '/organising-from-elsewhere' : '/'),
  integrations: [
    mdx({
      remarkPlugins: [remarkMarginnotesPlugin],
      remarkRehype: {
        handlers: {
          ...marginnoteHandlers({ label: 'numbers' })
        }
      }
    }),
    sitemap({
      filter: (page) => !page.includes('/unsubscribe') && !page.includes('/newsletter-thank-you'),
      changefreq: 'weekly',
      priority: 0.7,
      lastmod: new Date(),
    })
  ],
  markdown: {
    remarkPlugins: [remarkMarginnotesPlugin],
    remarkRehype: {
      handlers: {
        ...marginnoteHandlers({ label: 'numbers' })
      }
    }
  },
  experimental: {
    fonts: [
      {
        provider: "local",
        name: "Wittgenstein",
        cssVariable: "--font-wittgenstein",
        variants: [
          {
            weight: "100 900",
            style: "normal",
            src: ["./src/assets/fonts/Wittgenstein-VariableFont_wght.ttf"]
          },
          {
            weight: "100 900", 
            style: "italic",
            src: ["./src/assets/fonts/Wittgenstein-Italic-VariableFont_wght.ttf"]
          }
        ]
      },
      {
        provider: "local",
        name: "Satoshi",
        cssVariable: "--font-satoshi",
        variants: [
          {
            weight: "100 900",
            style: "normal", 
            src: ["./src/assets/fonts/Satoshi-Variable.ttf"]
          },
          {
            weight: "100 900",
            style: "italic",
            src: ["./src/assets/fonts/Satoshi-VariableItalic.ttf"]
          }
        ]
      }
    ]
  },
  vite: {
    plugins: [tailwindcss()]
  }
});