# Organising from Elsewhere

A website exploring transformative approaches to social organising based on interconnectedness, emergence, and collective intelligence. This project provides a practical framework for moving beyond traditional hierarchies toward life-affirming change.

🌐 **Live Site:** [organisingfromelsewhere.org](https://organisingfromelsewhere.org)
🚀 **Development Site:** [wowo101.github.io/organising-from-elsewhere](https://wowo101.github.io/organising-from-elsewhere)

## Technology Stack

- **Static Site Generator:** [Astro v5.12.5](https://astro.build) with MDX integration
- **CSS Framework:** [Tailwind CSS v4.1.11](https://tailwindcss.com) with experimental fonts API
- **Content Management:** Astro Content Collections for blog posts and resources
- **Typography:** Local variable fonts (Wittgenstein serif, Satoshi sans-serif)
- **Special Features:** Tufte-style sidenotes using remark-marginnotes plugin
- **Deployment:** GitHub Actions to GitHub Pages
- **Testing:** Playwright for visual regression testing

## Features

- **📝 Rich Content:** MDX integration enables components within Markdown content
- **📚 Sidenotes:** Academic-style margin notes using clean `[+reference]` syntax
- **🎨 Design System:** Cohesive color-coded sections with radial gradients and animations
- **📱 Responsive:** Mobile-first design with adaptive layouts
- **♿ Accessible:** Semantic HTML, proper heading hierarchy, keyboard navigation
- **⚡ Performance:** Optimized images, fonts, and minimal custom CSS

## Development Workflow

### Prerequisites

- **Node.js 22+** (required for Astro v5)
- **npm** (package manager)
- **Git** (version control)

### Installation

```bash
# Clone the repository
git clone https://github.com/wowo101/organising-from-elsewhere.git
cd organising-from-elsewhere

# Install dependencies
npm install

# Start development server
npm run dev
```

### Available Commands

| Command | Action |
|---------|--------|
| `npm run dev` | Start local development server at `http://localhost:4321` |
| `npm run build` | Build production site to `./dist/` directory |
| `npm run preview` | Preview production build locally before deploying |
| `npm run astro` | Run Astro CLI commands (`astro add`, `astro check`, etc.) |

### Development Server

The development server supports:
- ⚡ Hot module replacement for instant updates
- 🔍 TypeScript checking and IntelliSense
- 📝 MDX component rendering in real-time
- 🎨 Tailwind CSS compilation with purging

## Content Management

### Adding Blog Posts

Create new files in `src/content/blog/` with frontmatter:

```markdown
---
title: "Your Post Title"
description: "Brief description for SEO and previews"
pubDate: 2025-01-15
tags: ["tag1", "tag2"]
---

Your content here...
```

### Adding Resources

Create new files in `src/content/resources/` with frontmatter:

```markdown
---
title: "Resource Title"
description: "What this resource provides"
category: "practice-library" | "tools-templates" | "case-studies" | "research-papers"
tags: ["relevant", "tags"]
---

Resource content...
```

### Using Sidenotes

Add academic-style margin notes using the `[+reference]` syntax:

```markdown
This is main content[+sidenote] with additional context.

[+sidenote]: This appears in the margin on desktop, inline on mobile.
```

### Using Components in MDX

Import and use Astro components in `.mdx` files:

```mdx
---
layout: ../layouts/PageLayout.astro
---

import LinkButton from '../components/LinkButton.astro';

## Content with Components

<LinkButton href="/support" text="Get Support" />
```

## Project Structure

```
src/
├── assets/
│   ├── fonts/           # Local variable fonts (Wittgenstein, Satoshi)
│   └── images/          # Optimized images with automatic WebP conversion
├── components/
│   ├── Navigation.astro # Fixed header navigation
│   ├── Footer.astro     # Site footer with section links
│   ├── Card.astro       # Reusable content cards
│   ├── LinkButton.astro # Action buttons with auto-detected section colors
│   └── Section.astro    # Consistent page sections
├── content/
│   ├── blog/           # Blog post collections
│   ├── resources/      # Resource collections
│   └── config.ts       # Content collection schemas
├── data/
│   └── content.ts      # Shared navigation and content data
├── layouts/
│   ├── Layout.astro        # Base HTML layout
│   ├── PageLayout.astro    # Standard page layout
│   ├── BlogPostLayout.astro # Blog post layout
│   └── ResourceLayout.astro # Resource page layout
├── pages/
│   ├── index.astro     # Homepage
│   ├── theory.md       # Theoretical foundations
│   ├── framework.mdx   # Framework with interactive components
│   ├── support.md      # Support and services
│   ├── about.md        # About page
│   └── blog.astro      # Blog index with collections
└── styles/
    ├── global.css      # Imports, variables, base styles
    ├── typography.css  # Fonts, headings, prose, link colors
    ├── components.css  # Card and UI component styles
    ├── sidenotes.css   # Tufte-style sidenotes
    ├── navigation.css  # Header and footer navigation
    └── animations.css  # Keyframes and animations
```

## CSS Architecture

The project uses a **modular CSS architecture** with Tailwind CSS v4:

### Design Principles

- **Utility-first:** Tailwind classes for most styling
- **Component extraction:** Shared patterns in CSS components
- **Custom properties:** CSS variables for colors and complex gradients
- **Mobile-first:** Responsive design with breakpoint prefixes
- **Minimal custom CSS:** Avoid inline styles and unnecessary specificity

### File Organization

- **`global.css`**: Imports, Tailwind config, variables, layout foundations
- **`typography.css`**: Font families, prose styles, section-specific link colors
- **`components.css`**: Card styles, borders, component-specific overrides
- **`sidenotes.css`**: Academic margin notes with responsive behavior
- **`navigation.css`**: Header and footer navigation with hover states
- **`animations.css`**: Keyframe animations and gradient effects

### Color System

Each site section has a dedicated color with automatic hover states:
- **Theory**: Yellow (`--color-theory`, `--color-theory-dark`)
- **Framework**: Green (`--color-framework`)
- **Offering**: Blue (`--color-offering`)
- **Resources**: Purple (`--color-resources`)
- **About**: Pink (`--color-about`)

## Deployment Process

### Automatic Deployment

The site automatically deploys to GitHub Pages when you push to the `main` branch:

1. **GitHub Actions** builds the site using the official Astro action
2. **Static files** are generated in `/dist` directory
3. **GitHub Pages** serves the site from the deployment

### Deployment Status

- ✅ **Production**: [organisingfromelsewhere.org](https://organisingfromelsewhere.org) (custom domain)
- 🔄 **Staging**: [wowo101.github.io/organising-from-elsewhere](https://wowo101.github.io/organising-from-elsewhere)
- 📊 **Actions**: View deployment status in [GitHub Actions](https://github.com/wowo101/organising-from-elsewhere/actions)

### Manual Deployment

Trigger deployment manually via GitHub Actions:
1. Go to [Actions tab](https://github.com/wowo101/organising-from-elsewhere/actions)
2. Select "Deploy to GitHub Pages" workflow
3. Click "Run workflow" → "Run workflow"

## Development Guidelines

### Code Style

- **Indentation**: 2 spaces
- **Line length**: 140 characters max
- **Components**: PascalCase file names, camelCase variables
- **CSS**: Utility classes preferred, component extraction when needed

### Component Development

- Use TypeScript interfaces for props
- Provide semantic HTML structure
- Apply Tailwind classes with minimal custom CSS
- Include hover effects with `transition-all duration-300`
- Follow mobile-first responsive patterns

### CSS Guidelines

- Use Tailwind utility classes by default
- Extract repeated patterns into CSS components with `@apply`
- Avoid CSS resets that interfere with Tailwind
- Use CSS custom properties for complex gradients and theme colors
- Maintain proper specificity without `!important` (except global link styles)

## Testing

### Visual Regression Testing

Run Playwright tests to catch visual changes:

```bash
# Run visual regression tests
npx playwright test

# Update baseline screenshots
npx playwright test --update-snapshots

# View test reports
npx playwright show-report testing/reports
```

Test configuration in `testing/playwright.config.ts` covers:
- Full page screenshots across viewport sizes
- Component-level visual validation
- Cross-browser compatibility testing

## Contributing

1. **Fork** the repository
2. **Create** a feature branch (`git checkout -b feature/amazing-feature`)
3. **Commit** changes (`git commit -m 'Add amazing feature'`)
4. **Push** to the branch (`git push origin feature/amazing-feature`)
5. **Open** a Pull Request

## License

This project is open source. Please respect the content and approach, and attribute appropriately if you build upon this work.

---

**Organising from Elsewhere** • [Website](https://organisingfromelsewhere.org) • [GitHub](https://github.com/wowo101/organising-from-elsewhere)
