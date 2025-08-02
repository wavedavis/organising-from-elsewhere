import { defineCollection, z } from 'astro:content';

const blog = defineCollection({
  type: 'content',
  schema: z.object({
    title: z.string(),
    description: z.string(),
    publishedDate: z.date(),
    author: z.string(),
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
    draft: z.boolean().optional().default(false),
  }),
});

export const collections = {
  blog,
  resources,
};