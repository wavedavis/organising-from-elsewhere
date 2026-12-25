import { defineCollection, z } from 'astro:content';

const blog = defineCollection({
  type: 'content',
  schema: z.object({
    title: z.string(),
    description: z.string(),
    publishedDate: z.date(),
    modifiedDate: z.date().optional(),
    author: z.string(),
    tags: z.array(z.string()).optional().default([]),
    ogImage: z.string().optional(),
    ogImageAlt: z.string().optional(),
    draft: z.boolean().optional().default(false),
  }),
});

const resources = defineCollection({
  type: 'content',
  schema: z.object({
    title: z.string(),
    description: z.string(),
    tags: z.array(z.string()),
    sourceName: z.string().optional(),
    sourceUrl: z.string().url().optional(),
    ogImage: z.string().optional(),
    ogImageAlt: z.string().optional(),
    draft: z.boolean().optional().default(false),
  }),
});

const pages = defineCollection({
  type: 'content',
  schema: z.object({
    pageTitle: z.string(),
    title: z.string(),
    intro: z.string(),
    showInNav: z.boolean().optional().default(true),
    navOrder: z.number().optional().default(50),
    draft: z.boolean().optional().default(false),
  }),
});

const mainPages = defineCollection({
  type: 'content',
  schema: z.object({
    pageTitle: z.string(),
    title: z.string(),
    intro: z.string(),
    // Framework and Offering have next steps buttons
    nextSteps: z.array(z.object({
      label: z.string(),
      buttonText: z.string(),
      href: z.string(),
      hidden: z.boolean().optional(),
    })).optional(),
    // About page has team members
    team: z.array(z.object({
      name: z.string(),
      link: z.string(),
      country: z.string(),
      description: z.string(),
      image: z.string().optional(),
      hidden: z.boolean().optional(),
    })).optional(),
    // About page has contact intro
    contactIntro: z.string().optional(),
  }),
});

export const collections = {
  blog,
  resources,
  pages,
  'main-pages': mainPages,
};
