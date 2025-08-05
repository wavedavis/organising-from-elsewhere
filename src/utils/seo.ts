/**
 * SEO utility functions for generating metadata and optimizing content
 */

export interface SEOData {
  title?: string;
  description?: string;
  image?: string;
  imageAlt?: string;
  canonical?: string;
  type?: 'website' | 'article';
  publishedTime?: string;
  modifiedTime?: string;
  author?: string;
  section?: string;
  tags?: string[];
  noindex?: boolean;
}

/**
 * Generate page-specific SEO data based on page type and content
 */
export function generateSEOData(pageType: string, customData: Partial<SEOData> = {}): SEOData {
  const baseData: SEOData = {
    title: "Organising from Elsewhere",
    description: "We help activists and organisations develop new ways of working together that reflect the interconnected nature of reality.",
    type: 'website'
  };

  const pageDefaults: Record<string, Partial<SEOData>> = {
    home: {
      title: "Organising from Elsewhere",
      description: "We help activists and organisations develop new ways of working together that reflect the interconnected nature of reality – moving beyond separation toward collective intelligence and transformative change.",
      image: "/og-home.jpg",
      imageAlt: "Organising from Elsewhere - New Ways of Organising for Social Change"
    },
    theory: {
      title: "Our Theoretical Foundations",
      description: "Exploring the interconnected nature of reality, how complex systems change, why focusing on organisational methods is a promising strategy, and how we can make all of this relevant to work on social change.",
      image: "/og-theory.jpg",
      imageAlt: "Theoretical Foundations - Organising from Elsewhere",
      section: "Theory"
    },
    framework: {
      title: "Our Framework",
      description: "A practical framework with three pillars: commitment to interconnectedness, regular review cycles, and radical listening & learning for transformative social change.",
      image: "/og-framework.jpg",
      imageAlt: "Framework - Organising from Elsewhere",
      section: "Framework"
    },
    consulting: {
      title: "Consulting Services",
      description: "Getting started, building infrastructure, training programs, and community support for organizations implementing interconnected organizing practices.",
      image: "/og-consulting.jpg",
      imageAlt: "Consulting Services - Organising from Elsewhere",
      section: "Consulting"
    },
    resources: {
      title: "Resources",
      description: "A comprehensive collection of practices, tools, case studies, and research to support your journey toward interconnected organising and collective intelligence.",
      image: "/og-resources.jpg",
      imageAlt: "Resources - Organising from Elsewhere",
      section: "Resources"
    },
    about: {
      title: "About Us",
      description: "Our story, team, partners, and contact information. Learn about the people behind Organising from Elsewhere and how to get in touch.",
      image: "/og-about.jpg",
      imageAlt: "About Us - Organising from Elsewhere",
      section: "About"
    },
    blog: {
      title: "Blog",
      description: "Insights, stories, and reflections from the edges of what's possible when we organise from interconnectedness rather than separation.",
      image: "/og-blog.jpg",
      imageAlt: "Blog - Organising from Elsewhere",
      section: "Blog"
    }
  };

  return {
    ...baseData,
    ...pageDefaults[pageType],
    ...customData
  };
}

/**
 * Generate blog post SEO data from frontmatter
 */
export function generateBlogSEOData(frontmatter: any): SEOData {
  const publishedTime = frontmatter.publishedDate?.toISOString();
  const modifiedTime = frontmatter.modifiedDate?.toISOString() || publishedTime;
  
  return {
    title: frontmatter.title,
    description: frontmatter.description,
    type: 'article',
    publishedTime,
    modifiedTime,
    author: frontmatter.author || "Organising from Elsewhere",
    section: "Blog",
    tags: frontmatter.tags || [],
    image: frontmatter.ogImage || "/og-blog-default.jpg",
    imageAlt: `${frontmatter.title} - Organising from Elsewhere Blog`,
    noindex: frontmatter.draft || false
  };
}

/**
 * Generate resource SEO data from frontmatter
 */
export function generateResourceSEOData(frontmatter: any): SEOData {
  return {
    title: frontmatter.title,
    description: frontmatter.description,
    type: 'article',
    section: "Resources",
    tags: frontmatter.tags || [],
    image: frontmatter.ogImage || "/og-resources.jpg",
    imageAlt: `${frontmatter.title} - Organising from Elsewhere Resources`,
    noindex: frontmatter.draft || false
  };
}

/**
 * Truncate description to optimal length for meta tags
 */
export function truncateDescription(text: string, maxLength: number = 160): string {
  if (text.length <= maxLength) return text;
  
  const truncated = text.substring(0, maxLength);
  const lastSpace = truncated.lastIndexOf(' ');
  
  if (lastSpace > maxLength * 0.8) {
    return truncated.substring(0, lastSpace) + '...';
  }
  
  return truncated + '...';
}

/**
 * Extract keywords from content text
 */
export function extractKeywords(content: string, maxKeywords: number = 10): string[] {
  // Simple keyword extraction - could be enhanced with NLP libraries
  const commonWords = new Set([
    'the', 'a', 'an', 'and', 'or', 'but', 'in', 'on', 'at', 'to', 'for', 'of', 'with', 'by', 
    'from', 'up', 'about', 'into', 'through', 'during', 'before', 'after', 'above', 'below',
    'is', 'are', 'was', 'were', 'be', 'been', 'being', 'have', 'has', 'had', 'do', 'does', 'did',
    'will', 'would', 'could', 'should', 'may', 'might', 'must', 'can', 'this', 'that', 'these', 'those'
  ]);

  const words = content
    .toLowerCase()
    .replace(/[^\w\s]/g, ' ')
    .split(/\s+/)
    .filter(word => word.length > 3 && !commonWords.has(word));

  const wordCount = words.reduce((acc, word) => {
    acc[word] = (acc[word] || 0) + 1;
    return acc;
  }, {} as Record<string, number>);

  return Object.entries(wordCount)
    .sort(([, a], [, b]) => b - a)
    .slice(0, maxKeywords)
    .map(([word]) => word);
}

/**
 * Generate structured data for organization
 */
export function getOrganizationSchema() {
  const site = import.meta.env.SITE || 'https://wowo101.github.io';
  const baseUrl = import.meta.env.BASE_URL || '';
  
  return {
    "@context": "https://schema.org",
    "@type": "Organization",
    "name": "Organising from Elsewhere",
    "url": `${site}${baseUrl}`,
    "logo": `${site}${baseUrl}/logo.png`,
    "description": "We help activists and organisations develop new ways of working together that reflect the interconnected nature of reality.",
    "foundingDate": "2024",
    "sameAs": [
      "https://www.instagram.com/organisingfromelsewhere/",
      "https://www.youtube.com/@Org_Elsewhere"
    ],
    "contactPoint": {
      "@type": "ContactPoint",
      "contactType": "customer service",
      "email": "info@organisingfromelsewhere.org"
    }
  };
}

/**
 * Generate structured data for blog article
 */
export function getBlogArticleSchema(frontmatter: any, url: string) {
  const site = import.meta.env.SITE || 'https://wowo101.github.io';
  const baseUrl = import.meta.env.BASE_URL || '';
  
  return {
    "@context": "https://schema.org",
    "@type": "Article",
    "headline": frontmatter.title,
    "description": frontmatter.description,
    "image": frontmatter.ogImage ? `${site}${baseUrl}${frontmatter.ogImage}` : `${site}${baseUrl}/og-blog-default.jpg`,
    "datePublished": frontmatter.publishedDate?.toISOString(),
    "dateModified": frontmatter.modifiedDate?.toISOString() || frontmatter.publishedDate?.toISOString(),
    "author": {
      "@type": "Organization",
      "name": frontmatter.author || "Organising from Elsewhere"
    },
    "publisher": {
      "@type": "Organization",
      "name": "Organising from Elsewhere",
      "logo": {
        "@type": "ImageObject",
        "url": `${site}${baseUrl}/logo.png`
      }
    },
    "url": `${site}${baseUrl}${url}`,
    "mainEntityOfPage": {
      "@type": "WebPage",
      "@id": `${site}${baseUrl}${url}`
    }
  };
}