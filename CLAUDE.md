# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is a website for "Organising from Elsewhere" built using Astro and Tailwind CSS v4. The project has been migrated from a Jekyll-based site to a modern Astro setup with component-based architecture.

## Technology Stack

- **Static Site Generator**: Astro v5.12.5
- **CSS Framework**: Tailwind CSS v4.1.11
- **Content Format**: Markdown/MDX (via @astrojs/mdx integration)
- **Fonts**: Local variable fonts (Wittgenstein, Satoshi) via Astro's experimental Fonts API
- **Deployment**: GitHub Pages (configured with automated deployment)
- **Domain**: organisingfromelsewhere.org (existing)
- **Base Path**: Dynamically handled for GitHub Pages vs custom domain deployment

## Development Commands

```bash
# Install dependencies
npm install

# Run development server (default: http://localhost:4321)
npm run dev

# Build for production
npm run build

# Preview production build
npm run preview
```

### Testing Requirements Before Commits

**CRITICAL: Always test both development and production builds before committing changes that affect URLs, components, or functionality.**

1. **Local Development Testing**:
   ```bash
   npm run dev
   # Test all navigation links, internal links, and functionality
   # Verify URLs show correct format (e.g., /theory, /framework)
   ```

2. **Production Build Testing**:
   ```bash
   npm run build
   # Check built HTML files for correct URLs
   grep -o 'href="/organising-from-elsewhere[^"]*"' dist/index.html | head -10
   # Should show /organising-from-elsewhere/theory format
   ```

3. **Cross-Environment Validation**:
   - Development links should work as `/page`
   - Production links should work as `/organising-from-elsewhere/page`
   - Both environments must be tested before any commit affecting internal links

**Failure to test locally before commits can break the user experience and requires immediate rollback/fix.**

## Supabase Integration

The project uses Supabase for form handling and newsletter management:

- **Contact Forms**: All contact form submissions are stored in Supabase
- **Newsletter Subscriptions**: Manages newsletter signups with preferences
- **Unsubscribe Functionality**: One-click unsubscribe with graceful handling
- **Data Privacy**: Row Level Security (RLS) policies protect user data

### Environment Variables

Create a `.env` file with your Supabase credentials:

```bash
PUBLIC_SUPABASE_URL=https://your-project-id.supabase.co
PUBLIC_SUPABASE_ANON_KEY=your-anon-key-here
```

### Database Schema

The Supabase database includes:
- `contact_submissions` table for form submissions
- `newsletter_subscriptions` table for email subscriptions
- Database functions for handling form submissions and newsletter management
- RLS policies for secure data access

### Components

- `ContactForm.astro`: Main contact form with newsletter signup option
- `NewsletterForm.astro`: Standalone newsletter subscription component (used on newsletter page and inline in other components)
- `TeamMember.astro`: Reusable component for displaying team member information with grid layout
- Newsletter page at `/newsletter` with dedicated subscription form and content explanation
- Unsubscribe page at `/unsubscribe` for managing newsletter preferences

### Email Notifications

Automatic email notifications are sent when forms are submitted:
- Pure Supabase solution using database triggers
- No external deployments required
- Notifications sent via Resend API
- Setup instructions in `email-setup-simple.md`
- SQL triggers in `supabase-email-notifications.sql`

## Tool Use

- Always read files first before trying to write to them.
- Always check if the dev server is already running before starting a new one.
- Use the Playwright MCP server (not npx) for visual testing with Chrome browser in /Applications.

## BASE_URL and GitHub Pages Deployment

### Important: BASE_URL Behavior
- **Astro's `import.meta.env.BASE_URL` does NOT include a trailing slash**
- In production on GitHub Pages: `BASE_URL = "/organising-from-elsewhere"`
- In development or with custom domain: `BASE_URL = ""`
- When concatenating URLs, you MUST add the slash between BASE_URL and the path

### Correct URL Construction Pattern
```javascript
// ✅ CORRECT - Add slash when concatenating
const linkHref = href.startsWith('/')
  ? baseUrl + href  // href already has leading slash
  : baseUrl + '/' + href;  // add slash if href doesn't have one

// ❌ WRONG - Assuming BASE_URL has trailing slash
const linkHref = baseUrl + href;  // Results in: /organising-from-elsewheretheory
```

### Common Pitfalls
1. **Assuming BASE_URL has trailing slash** - It doesn't!
2. **Using template literals without slash** - `${baseUrl}${href}` creates malformed URLs
3. **Not handling both cases** - Some paths start with '/', some don't

### Testing URL Construction
**MANDATORY: Test both environments before any commit affecting internal links**

Development testing:
```bash
npm run dev
# Navigate to http://localhost:4321 and test all internal links
# URLs should show /theory, /framework, etc.
```

Production testing:
```bash
npm run build
# Check built HTML files to verify URLs are correct
grep -o 'href="/organising-from-elsewhere[^"]*"' dist/index.html | head -10
# Should show /organising-from-elsewhere/theory, /organising-from-elsewhere/framework, etc.
```

**Never commit changes to URL-handling components without testing both environments.**

### Components That Handle URLs
When modifying these components, remember to handle BASE_URL correctly:
- `Navigation.astro` - Main navigation links
- `Footer.astro` - Footer section and social links
- `Card.astro` - Card component href processing
- `LinkButton.astro` - Button component href processing
- `Layout.astro` - Favicon and asset paths
- Any component that constructs internal links
- Always stage all changes with `git add .` before preparing a commit to ensure no modifications are missed.

## Project Structure

```
src/
├── assets/
│   ├── fonts/
│   │   ├── Wittgenstein-VariableFont_wght.ttf         # Variable weight serif
│   │   ├── Wittgenstein-Italic-VariableFont_wght.ttf  # Variable weight serif italic
│   │   ├── Satoshi-Variable.ttf                       # Variable weight sans-serif
│   │   └── Satoshi-VariableItalic.ttf                 # Variable weight sans-serif italic
│   └── images/
│       ├── logo.png             # Main navigation logo
│       ├── logo-cyan.png        # Animated logo layer (cyan)
│       ├── logo-magenta.png     # Animated logo layer (magenta)
│       └── logo-yellow.png      # Animated logo layer (yellow)
├── components/
│   ├── Navigation.astro    # Fixed navigation with logo and dark mode toggle
│   ├── Footer.astro       # Site footer
│   ├── Card.astro         # Reusable card component with section-aware styling
│   ├── LinkButton.astro   # Button component with arrow icon
│   ├── AnimatedLogo.astro # Three-layer animated logo component with dark mode support
│   ├── Section.astro      # Section wrapper with consistent padding and dark mode backgrounds
│   ├── ContentGrid.astro  # Grid layout for content cards with view-all button
│   ├── DarkModeToggle.astro # Dark mode toggle component with 3-state cycling
│   ├── ContactForm.astro  # Contact form with Supabase integration
│   ├── NewsletterForm.astro # Newsletter subscription form component
│   └── TeamMember.astro   # Team member display component for about page
├── content/
│   ├── content.ts         # Shared data constants (offering, blog, resources, footer, navigation)
│   ├── config.ts          # Content collection configuration
│   ├── blog/              # Blog posts collection
│   └── resources/         # Resources collection
├── layouts/
│   ├── Layout.astro       # Base HTML layout
│   └── PageLayout.astro   # Common page layout with navigation and footer
├── pages/
│   ├── index.astro        # Main landing page (includes hero, services, content preview)
│   ├── theory.md          # Theory page with sections for motivation, complex systems, etc.
│   ├── framework.md       # Framework page with three pillars, commitment, review cycles
│   ├── support.md         # Support page with getting started, consultation, training
│   ├── resources.md       # Resources page with practice library, tools, case studies
│   ├── about.mdx          # About page with story, team, partners, contact
│   ├── blog.md            # Blog placeholder page
│   ├── newsletter.astro   # Newsletter subscription page with signup form
│   └── unsubscribe.astro  # Newsletter unsubscribe page
├── scripts/
│   └── darkMode.js        # Dark mode management and OS preference detection
└── styles/
    ├── global.css         # Imports, config, variables, layout, responsive, dark mode colors
    ├── animations.css     # Keyframes and animation classes
    ├── typography.css     # Typography system and prose styles with dark mode support
    ├── components.css     # Card and UI component styles with dark mode variants
    ├── sidenotes.css      # Tufte-style sidenotes and marginnotes styling
    └── navigation.css     # Navigation and footer styles

testing/
├── README.md              # Testing documentation
├── playwright.config.ts   # Playwright configuration
├── spec/
│   └── visual-regression.spec.ts  # Visual testing specs
├── reports/               # Test reports (HTML output)
└── results/               # Test results and artifacts

public/
└── favicon.svg           # Static assets served as-is
```

## Design System

The site uses a cohesive design system featuring:
- **Dark/Light Mode Support** with OS preference detection and manual override
- **Mobile-First Responsive Design** following 2025 mobile UI best practices
- **Functional Mobile Menu** with hamburger navigation, accessibility, and focus management
- **Radial gradient backgrounds** using CSS variables
- **Rainbow gradient effects** on headings and borders
- **Component-based architecture** for maintainability
- **Tailwind utility classes** for consistent spacing and typography
- **Custom animations** for gradient text effects
- **Touch-friendly UI elements** with proper touch targets (44px minimum)

## CSS Architecture

- **Tailwind CSS v4**: Uses `@import "tailwindcss"` syntax with class-based dark mode
- **Mobile-First Approach**: Base styles target mobile (<768px), enhanced with responsive breakpoints
- **Modular Structure**: CSS organised into concern-specific files
  - `global.css`: Imports, Tailwind config, variables, layout, responsive, dark mode colors
  - `animations.css`: Keyframes (@keyframes) and animation utility classes
  - `typography.css`: Font families, headings, prose styles, mobile-optimized text sizes with dark mode variants
  - `components.css`: Card styles, borders, UI component styles with mobile touch targets and dark mode support
  - `sidenotes.css`: Tufte-style sidenotes and marginnotes styling
  - `navigation.css`: Navigation and footer link styles with hover states and mobile menu support
- **Custom CSS Variables**: Complex gradients and section colors defined in `:root` with dark mode variants
- **Touch Target Compliance**: All interactive elements meet 44px minimum size for mobile accessibility
- **Font Classes**: `.font-wittgenstein` and `.font-satoshi`
- **Custom Animations**: `.animate-gradient` for text effects, logo animation classes
- **Color Palette**: Purple, blue, green, yellow gradient theme with section-specific assignments
- **Dark Mode**: Semantic color variables that adapt automatically based on `.dark` class
- **Form System**: Reusable form classes (`.form-input`, `.form-label`, `.form-button`, `.form-privacy`) for consistent styling across all forms

## Dark Mode Implementation

The site features a comprehensive dark mode system with OS preference detection and manual override capabilities.

### Features
- **OS Detection**: Automatically respects system dark mode preference on initial load
- **Manual Toggle**: 3-state cycling button (🌓 Auto → ☀️ Light → 🌙 Dark → 🌓 Auto)
- **Persistent Preferences**: User choices saved in localStorage
- **Anti-Flash**: Inline script prevents white flash during theme application
- **Logo Adaptation**: Animated logo uses different blend modes for optimal contrast

### Technical Implementation
- **Tailwind Configuration**: `tailwind.config.mjs` with `darkMode: 'class'`
- **Environment-Aware Base URLs**: Development uses `/`, production uses `/organising-from-elsewhere`
- **CSS Variables**: Semantic color tokens (e.g., `--color-text-primary`) that change with theme
- **Component Classes**: All components use `dark:` prefixed classes for theme variants
- **Script Management**: `src/scripts/darkMode.js` handles detection, storage, and toggle logic

### Color System
- **Light Mode**: White/gray backgrounds with dark text
- **Dark Mode**: Slate-800/900 backgrounds with light text
- **Brand Colors**: Consistent across themes with adjusted contrast
- **Interactive Elements**: Proper hover states and focus indicators for both themes

### Usage Guidelines
- Use semantic color variables instead of hardcoded colors
- Test all new components in both light and dark modes
- Ensure proper contrast ratios for accessibility
- Logo blend modes: `mix-blend-multiply` (light) / `mix-blend-screen` (dark)

## Component Guidelines

Each Astro component follows these patterns:
- Props defined in frontmatter with TypeScript interfaces
- Semantic HTML structure with accessibility in mind
- Tailwind classes for styling with minimal custom CSS
- Hover effects using `transition-all duration-300`
- Responsive design with mobile-first approach

## Coding Guidelines

- **Indentation**: Use 2 spaces per level
- **CSS**: Use Tailwind utility classes, minimize custom CSS
- **Components**: Break UI into reusable Astro components
- **Naming**: Use camelCase for variables, PascalCase for components

## CSS and Styling Guidelines

By default, use Tailwind utility classes (not custom CSS and especially not inline styles). When this approach leads to duplication of class assignments across several elements, extract these assignments into a CSS rule that applies to all relevant elements using `@apply class-1 class-2 … class-n` syntax.

**CSS Specificity**: Avoid CSS resets that interfere with Tailwind utility classes. Tailwind CSS includes its own normalization, making additional resets unnecessary and potentially problematic for utility-first styling.

## Content Development

### MDX Integration
The project uses the `@astrojs/mdx` integration to enable enhanced Markdown features:
- **Component Usage**: Import and use Astro/framework components directly in content
- **JSX Expressions**: Use JavaScript expressions within content files
- **Frontmatter Support**: Full YAML frontmatter with type-safe access
- **Export Statements**: Export variables and reuse them with JSX syntax

### Content Pages
- **Format**: Develop new content pages as Markdown (`.md`) or MDX (`.mdx`) files
- **Location**: Store content files in `src/pages/` for automatic routing or `src/content/` for collections
- **Features**: Leverage MDX for interactive components, dynamic data, and enhanced layouts
- **Styling**: Apply component-based styling and Tailwind classes within MDX

### Sidenotes (Tufte-style margin notes)
The project implements Tufte-style sidenotes using the `remark-marginnotes` plugin, allowing clean markdown syntax for margin notes.

#### Usage in Markdown/MDX files
```markdown
<div class="prose-with-sidenotes">

Your text with a sidenote [+note1].

[+note1]: This appears in the margin on desktop and as an inline expandable note on mobile.

You can have multiple notes [+note2] in the same document [+note3].

[+note2]: Notes are automatically numbered.
[+note3]: They stack vertically without overlapping.

</div>
```

#### Implementation Details
- **Plugin**: `remark-marginnotes` configured in `astro.config.mjs`
- **Styling**: CSS in `typography.css` handles desktop margin positioning and mobile responsive behavior
- **Container**: Use `.prose-with-sidenotes` class to enable proper layout
- **Desktop**: Notes appear in right margin at 45% width
- **Mobile**: Notes appear inline with purple border and gray background
- **Component Alternative**: `Sidenote.astro` component available for MDX files with more control

## Mobile Optimization

The site is fully optimized for mobile devices following 2025 mobile UI best practices:

### Mobile Menu
- **Hamburger Navigation**: Functional slide-out overlay menu with backdrop blur
- **Accessibility**: Full ARIA support, focus trapping, keyboard navigation (Tab/Shift+Tab, Escape)
- **Touch Targets**: All interactive elements meet 44px minimum size requirement
- **Typography**: Mobile menu uses Satoshi font for consistency with navigation design
- **Auto-close**: Menu closes on link clicks and screen resize to desktop breakpoints

### Mobile-First Responsive Design
- **Typography**: Mobile-optimized font sizes with `clamp()` functions and proper line heights (1.4-1.5x)
- **Touch Targets**: Minimum 44x44px size with 8px spacing between interactive elements
- **Layout**: Mobile-first approach with `px-4 md:px-8` consistent padding across all sections
- **Grid Systems**: Responsive grids with mobile-appropriate gaps and spacing
- **Hero Section**: Mobile-optimized height (`min-h-[80vh] md:min-h-screen`) and layout flow

### Component Optimizations
- **Cards**: Mobile-friendly padding (`1.5rem` mobile, `2rem` desktop) with proper touch areas
- **Navigation**: Compact mobile design with optimized logo and text sizing
- **Footer**: Proper mobile padding alignment with content sections
- **Buttons**: All buttons meet touch target requirements with adequate spacing

## Asset Management

### Images and Optimization
- **Optimized Images**: Store in `src/assets/images/` for automatic optimization
- **Static Assets**: Store in `public/` for files served as-is (favicons, etc.)
- **Astro Image Component**: Used for hero logo with automatic WebP conversion, responsive sizing, and layout shift prevention
- **Benefits**: Lazy loading, proper alt tags, width/height inference

### Data Architecture
- **Shared Constants**: Centralized in `src/content/content.ts`
- **Component Imports**: Services, blog posts, resources, footer sections, and social links data imported from shared source
- **DRY Principle**: Eliminates data duplication across components

## Navigation Management

The site's navigation is managed through static data structures in `src/content/content.ts` rather than being dynamically generated from the page structure. This approach provides full control over navigation order, labeling, and organization while remaining simple to maintain.

### Navigation Structure

**Main Navigation (`navigationLinks`)**:
- Used by `src/components/Navigation.astro`
- Defines the primary site navigation in the header
- Current order: Theory, Framework, Support, Resources, About, Blog
- Each entry has `text` (display name) and `href` (URL path)

**Footer Navigation (`footerSections`)**:
- Used by `src/components/Footer.astro`
- organised into sections matching main pages
- Contains carefully curated links to specific page sections using anchor tags
- Links point to semantic headings with IDs (e.g., `theory#motivation`)

**Social Links (`socialLinks`)**:
- Used in footer for external social media and newsletter links
- Supports optional `external: true` parameter for external URLs (prevents adding `/` prefix)
- Internal links get `/` prefix automatically; anchor links (`#`) and external links are preserved as-is
- Example: `{ text: "Instagram", href: "https://instagram.com/...", external: true }`

### Updating Navigation

When adding, removing, or restructuring content:

1. **Adding a new main page:**
   - Create the page file in `src/pages/`
   - Add entry to `navigationLinks` array in the desired position
   - Add corresponding section to `footerSections` if the page has multiple sections

2. **Adding sections to existing pages:**
   - Ensure section headings have meaningful IDs (auto-generated from text)
   - Add links to appropriate `footerSections` entry
   - Links should use format: `"page#section-id"`

3. **Reordering navigation:**
   - Rearrange items in `navigationLinks` array
   - Consider reordering corresponding `footerSections` entries for consistency

4. **Page titles and metadata:**
   - Update page frontmatter `title` (full title for browser tab)
   - Update `pageTitle` (display title used in components)
   - Update `intro` text that appears below page titles

### Why Static Navigation?

Dynamic navigation generation was considered but avoided because:
- **Footer complexity**: Links to specific page sections require manual curation
- **Semantic meaning**: Current footer links highlight key concepts meaningfully
- **Content stability**: The main navigation structure changes infrequently
- **Simplicity**: Static approach is predictable and easy to customize
- **Performance**: No build-time page parsing or complexity

This approach balances maintenance ease with full control over the user experience.

### Font Management (Experimental Fonts API)
- **Local Variable Fonts**: Wittgenstein (serif) and Satoshi (sans-serif) with full weight ranges
- **Astro Fonts API**: Experimental feature for optimal font loading and caching
- **Font Preloading**: Critical fonts preloaded via `<Font />` component for performance
- **CSS Variables**: Font families defined as `--font-wittgenstein` and `--font-satoshi`
- **Tailwind Integration**: Custom font families configured via `@theme` directive
- **Build Optimization**: Fonts automatically copied to `/_astro/fonts/` with cache-friendly hashing

## SEO Implementation

### SEO Components
- **SEOHead.astro**: Comprehensive meta tags component handling Open Graph, Twitter Cards, canonical URLs
- **StructuredData.astro**: JSON-LD structured data component for search engine understanding
- **seo.ts utils**: Helper functions for generating SEO metadata and schema markup

### Meta Tag Coverage
- **Basic SEO**: Title, description, canonical URLs, language tags
- **Open Graph**: Full implementation including article-specific tags for blog posts
- **Twitter Cards**: Summary large image cards with proper metadata
- **Structured Data**: Organization schema on all pages, Article schema on blog posts

### Content Collection SEO
Blog and resource schemas extended with:
- `modifiedDate`: Track content updates for search engines
- `tags`: Keyword categorization for better discoverability
- `ogImage` & `ogImageAlt`: Custom social sharing images per post
- `draft`: Proper noindex handling for unpublished content

### Open Graph Images
Required images (1200x630px) to be created and placed in `/public/og/`:
- `/og-home.jpg` - Main site image
- `/og-theory.jpg` - Theory section
- `/og-framework.jpg` - Framework section
- `/og-offering.jpg` - Offering section
- `/og-resources.jpg` - Resources section
- `/og-about.jpg` - About section
- `/og-blog.jpg` - Blog section
- `/og-blog-default.jpg` - Default for blog posts

### Sitemap Generation
- **Integration**: @astrojs/sitemap configured in astro.config.mjs
- **Filtering**: Excludes utility pages (unsubscribe, thank you pages)
- **Updates**: Automatic generation on build with proper BASE_URL handling

### Implementation Usage
```astro
// Basic page SEO
<Layout 
  title="Page Title"
  description="Page description"
  seo={{
    image: "/og-custom.jpg",
    type: "website"
  }}
/>

// Blog post SEO (automatic in BlogPostLayout)
- Article structured data
- Author, publish/modified dates
- Tags and categories
- Custom OG images per post
```

## CSS Architecture Improvements

- **Tailwind-First Approach**: Card component now uses Tailwind utilities directly instead of semantic CSS classes
- **Modern Card Design**: Simplified, cleaner card styling with hover scale effects and improved typography
- **Animated Background Elements**: Logo elements used as subtle animated backgrounds in sections
- **Reduced CSS Complexity**: Removed unused semantic classes in favor of component-specific styling
- **Maintainable Components**: All styling logic contained within components for better encapsulation

## Development Tips

- The site auto-regenerates during `npm run dev` when files change
- Complex gradients use CSS variables for maintainability
- **Images optimized automatically** from `src/assets/images/` directory
- **Local fonts optimized automatically** from `src/assets/fonts/` directory
- **Fonts preloaded** for critical above-the-fold content
- Tailwind purges unused classes automatically in production
- **CRITICAL**: Always use the **Context7 MCP server** to consult documentation of frameworks, libraries and APIs – this is MANDATORY, not optional

## Deployment Configuration

### GitHub Pages vs Custom Domain

The site is configured to work on both GitHub Pages (`/organising-from-elsewhere` base path) and custom domain (no base path):

- **Development**: Uses `BASE_URL = "/"` for local testing
- **GitHub Pages**: Uses `BASE_URL = "/organising-from-elsewhere/"` when `NODE_ENV=production` and no `CUSTOM_DOMAIN` env var
- **Custom Domain**: Uses `BASE_URL = "/"` when `CUSTOM_DOMAIN=true` environment variable is set

### Base Path Usage

All internal links use `import.meta.env.BASE_URL` to ensure compatibility:

```astro
// Navigation component example
const baseUrl = import.meta.env.BASE_URL;
const linkHref = link.href.startsWith('/') ? `${baseUrl}${link.href.slice(1)}` : `${baseUrl}${link.href}`;
```

### Switching to Custom Domain

When ready to deploy to custom domain:
1. Set `CUSTOM_DOMAIN=true` environment variable in deployment
2. Astro will automatically use the correct site URL and base path
3. All links will work without the `/organising-from-elsewhere` prefix

## Context7 Usage - CRITICAL REQUIREMENT

**ALWAYS use Context7 MCP server for documentation lookups** - this is a MANDATORY requirement that must be followed without exception.

### When to Use Context7 (Always Required)
- **Before implementing any feature** with external libraries or frameworks
- **Before troubleshooting** issues with known technologies
- **Instead of guessing** API syntax or configuration options
- **Instead of web searching** for code examples or documentation
- **When debugging** errors related to third-party tools
- **Before asking user** about library-specific implementation details

### How to Use Context7 Properly
1. **Always call `resolve-library-id`** first to get the correct library identifier
2. **Then call `get-library-docs`** with specific topic keywords for focused results
3. **Use relevant code snippets** from the official documentation
4. **Follow documented patterns** rather than making assumptions

### Examples of REQUIRED Context7 Usage
- ❌ **Wrong**: Guessing Supabase RLS syntax and troubleshooting for hours
- ✅ **Correct**: `resolve-library-id` for "Supabase" → `get-library-docs` with "RLS policies anonymous users" → implement using official patterns

- ❌ **Wrong**: Assuming Astro component syntax or configuration
- ✅ **Correct**: `resolve-library-id` for "Astro" → `get-library-docs` with relevant topic → use documented examples

- ❌ **Wrong**: Trial-and-error with Tailwind CSS, Supabase, or any other library
- ✅ **Correct**: Check Context7 for official documentation and established patterns

### Context7 Success Story
During the contact form implementation, Context7 was instrumental in:
- ✅ **Resolving RLS policy issues** by consulting official Supabase documentation
- ✅ **Finding correct permission syntax** that solved the 401 authentication errors
- ✅ **Implementing proper security patterns** following documented best practices
- ✅ **Saving significant debugging time** by using official examples instead of guessing

**IMPORTANT**: Context7 contains more current and comprehensive information than general web searches and should be the PRIMARY source for all technical documentation needs. Using Context7 proactively prevents hours of debugging and ensures implementation follows best practices.

## Testing Strategy

### Visual Regression Testing
- **Framework**: Playwright MCP server for automated visual testing
- **Location**: All testing files organised in `testing/` directory
- **Configuration**: `testing/playwright.config.ts`
- **Specs**: `testing/spec/visual-regression.spec.ts`
- **Reports**: Generated in `testing/reports/`
- **Results**: Stored in `testing/results/`
- **Coverage**: Full page, component-level, responsive viewports
- **Browser**: Chrome browser from /Applications (via MCP server)
- **Methodology**: Screenshot validation using Playwright MCP server tools

## Refactoring Methodology

### Key Lessons Learned
1. **Always validate each incremental change** - Never skip testing steps
2. **Test both dev and production builds** - BASE_URL behavior differs between environments
3. **Use visual regression tests** to catch styling issues code analysis misses
4. **Maintain working state** - Roll back if breaking changes occur
5. **CSS specificity matters** - Use compound selectors when needed
6. **Follow Astro best practices** - `src/assets/` for optimized images

### Critical Process
1. Create baseline visual tests before refactoring
2. Make small, incremental changes
3. **MANDATORY: Test both `npm run dev` and `npm run build` after each change**
4. Validate internal links work in both environments
5. Take visual regression screenshots if UI changes
6. Compare against baseline
7. Fix any deviations immediately
8. Only proceed when validation passes
9. **Never commit without local testing**

### Common Pitfalls Avoided
- Removing imported files while components still reference them
- Claiming visual consistency without actual testing
- Making multiple changes without validation checkpoints
- Ignoring CSS specificity in refactored styles

## Development Roadmap

### Phase 1: Foundation & Content
- [x] Review and refactor code if needed (created reusable Card component)
- [x] Scaffold content pages based on navigation and footer links
- [x] Set up infrastructure for blog and resource collections using Astro Content Collections
- [x] Add Tufte-style sidenotes
- [x] Add social links with proper URLs
- [x] Initial content (from Google Docs and old website)

### Phase 2: User Experience
- [x] Add dark mode and OS-based trigger
- [x] Mobile menu implementation (expand hamburger menu functionality)
- [x] Mobile optimization following 2025 UI best practices (touch targets, typography, spacing)
- [x] SEO optimization (meta tags, Open Graph, structured data)
- [ ] Accessibility improvements (ARIA labels, focus management, keyboard navigation)

### Phase 3: Infrastructure & Features
- [x] Set up deployment pipeline (GitHub Pages configuration)
- [x] Contact form implementation (Supabase + Edge Functions)
- [x] Email notifications for contact form (Resend integration)
- [x] Newsletter signup functionality (integrated with contact form)
- [x] Dedicated newsletter subscription page (/newsletter)
- [ ] Blog content and layout (from old website, plus images)
- [ ] Connect organisingfromelsewhere.org domain to GitHub Pages
- [ ] Set up custom email domain for production
  - [ ] Add organisingfromelsewhere.org domain to Resend
  - [ ] Configure DNS records for domain verification
  - [ ] Update Edge Function to use custom domain (info@organisingfromelsewhere.org)
  - [ ] Update notification recipient to info@organisingfromelsewhere.org
  [ ] Resources content and layout (incl. images)
- [ ] Search functionality for content

### Phase 4: Analytics & Performance
- [ ] Analytics integration
- [ ] Performance monitoring and optimization
- [ ] Unit and integration testing setup
- [ ] Error tracking and monitoring
