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

export const collections = {
  blog,
  resources,
};