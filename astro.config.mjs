// @ts-check
import { defineConfig } from 'astro/config';

import tailwindcss from '@tailwindcss/vite';

// https://astro.build/config
export default defineConfig({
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