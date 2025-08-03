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

## Tool Use

- Always read files first before trying to write to them.
- Always check if the dev server is already running before starting a new one.
- Use the Playwright MCP server (not npx) for visual testing with Chrome browser in /Applications.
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
│   └── DarkModeToggle.astro # Dark mode toggle component with 3-state cycling
├── data/
│   └── content.ts         # Shared data constants (support, blog, resources, footer, navigation)
├── layouts/
│   ├── Layout.astro       # Base HTML layout
│   └── PageLayout.astro   # Common page layout with navigation and footer
├── pages/
│   ├── index.astro        # Main landing page (includes hero, services, content preview)
│   ├── theory.md          # Theory page with sections for motivation, complex systems, etc.
│   ├── framework.md       # Framework page with three pillars, commitment, review cycles
│   ├── support.md         # Support page with getting started, consultation, training
│   ├── resources.md       # Resources page with practice library, tools, case studies
│   ├── about.md           # About page with story, team, partners, contact
│   └── blog.md            # Blog placeholder page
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
- **Radial gradient backgrounds** using CSS variables
- **Rainbow gradient effects** on headings and borders
- **Component-based architecture** for maintainability
- **Tailwind utility classes** for consistent spacing and typography
- **Custom animations** for gradient text effects
- **Mobile-responsive grid layouts**

## CSS Architecture

- **Tailwind CSS v4**: Uses `@import "tailwindcss"` syntax with class-based dark mode
- **Modular Structure**: CSS organised into concern-specific files
  - `global.css`: Imports, Tailwind config, variables, layout, responsive, dark mode colors
  - `animations.css`: Keyframes (@keyframes) and animation utility classes
  - `typography.css`: Font families, headings, prose styles, section-specific link colors with dark mode variants
  - `components.css`: Card styles, borders, and UI component styles with dark mode support
  - `sidenotes.css`: Tufte-style sidenotes and marginnotes styling
  - `navigation.css`: Navigation and footer link styles with hover states
- **Custom CSS Variables**: Complex gradients and section colors defined in `:root` with dark mode variants
- **Font Classes**: `.font-wittgenstein` and `.font-satoshi`
- **Custom Animations**: `.animate-gradient` for text effects, logo animation classes
- **Color Palette**: Purple, blue, green, yellow gradient theme with section-specific assignments
- **Dark Mode**: Semantic color variables that adapt automatically based on `.dark` class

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
- **Line length**: Keep lines under 140 characters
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

## Asset Management

### Images and Optimization
- **Optimized Images**: Store in `src/assets/images/` for automatic optimization
- **Static Assets**: Store in `public/` for files served as-is (favicons, etc.)
- **Astro Image Component**: Used for hero logo with automatic WebP conversion, responsive sizing, and layout shift prevention
- **Benefits**: Lazy loading, proper alt tags, width/height inference

### Data Architecture
- **Shared Constants**: Centralized in `src/data/content.ts`
- **Component Imports**: Services, blog posts, resources, footer sections, and social links data imported from shared source
- **DRY Principle**: Eliminates data duplication across components

## Navigation Management

The site's navigation is managed through static data structures in `src/data/content.ts` rather than being dynamically generated from the page structure. This approach provides full control over navigation order, labeling, and organization while remaining simple to maintain.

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

## CSS Architecture Improvements

- **Semantic Classes**: Replaced inline styles with meaningful CSS classes
- **Specificity Management**: Used compound selectors for proper cascade control
- **Maintainable Styles**: Background gradients and spacing in reusable classes

## Development Tips

- The site auto-regenerates during `npm run dev` when files change
- Complex gradients use CSS variables for maintainability
- **Images optimized automatically** from `src/assets/images/` directory
- **Local fonts optimized automatically** from `src/assets/fonts/` directory
- **Fonts preloaded** for critical above-the-fold content
- Tailwind purges unused classes automatically in production
- Always use the **Context7 MCP server** to consult documentation of frameworks, libraries and APIs – do this instead of guessing or searching the web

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
2. **Use visual regression tests** to catch styling issues code analysis misses
3. **Maintain working state** - Roll back if breaking changes occur
4. **CSS specificity matters** - Use compound selectors when needed
5. **Follow Astro best practices** - `src/assets/` for optimized images

### Critical Process
1. Create baseline visual tests before refactoring
2. Make small, incremental changes
3. Validate build success after each change
4. Take visual regression screenshots
5. Compare against baseline
6. Fix any deviations immediately
7. Only proceed when validation passes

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
- [ ] Initial content (from Google Docs and old website)

### Phase 2: User Experience
- [x] Add dark mode and OS-based trigger
- [ ] Mobile menu implementation (expand hamburger menu functionality)
- [ ] SEO optimization (meta tags, Open Graph, structured data)
- [ ] Accessibility improvements (ARIA labels, focus management, keyboard navigation)

### Phase 3: Infrastructure & Features
- [x] Set up deployment pipeline (GitHub Pages configuration)
- [ ] Contact form implementation
- [ ] Newsletter signup functionality
- [ ] Additional content
- [ ] Search functionality for content

### Phase 4: Analytics & Performance
- [ ] Analytics integration
- [ ] Performance monitoring and optimization
- [ ] Unit and integration testing setup
- [ ] Error tracking and monitoring
