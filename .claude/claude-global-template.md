# Universal Claude Code Patterns & Guidelines

This template contains generalizable principles and patterns that apply across all projects and tech stacks.

## Core Testing Requirements

### CRITICAL: Always Test Before Commits
**Never commit changes affecting URLs, components, or functionality without testing both development and production environments.**

#### Testing Workflow
1. **Development Testing**:
   ```bash
   # Start development server (framework-specific)
   npm run dev          # Node.js projects
   bundle exec jekyll serve  # Jekyll
   hugo server          # Hugo
   python manage.py runserver  # Django
   # Test all navigation, internal links, and core functionality
   ```

2. **Production Build Testing**:
   ```bash
   # Build for production (framework-specific)
   npm run build        # Node.js projects
   bundle exec jekyll build  # Jekyll
   hugo                 # Hugo
   python manage.py collectstatic  # Django
   
   # Verify built output
   # Check dist/, _site/, public/, or equivalent build directory
   # Verify URLs, assets, and functionality work as expected
   ```

3. **Cross-Environment Validation**:
   - Development and production URLs may differ (BASE_URL, subdirectories)
   - Test internal links work in both environments
   - Verify assets load correctly in both contexts
   - Check for environment-specific configurations

**Failure to test locally before commits can break the user experience and requires immediate rollback/fix.**

## Documentation & Research Strategy

### Always Use Context7 for Technical Documentation
- **Use Context7 MCP server instead of web search** for framework/library documentation
- More accurate and up-to-date than general web results
- Covers major frameworks: React, Vue, Astro, Next.js, Tailwind, etc.
- Resolve library names first, then get documentation

### Document Non-Obvious Behaviors
When you discover framework-specific gotchas or non-intuitive API behaviors:
- Document them immediately in project CLAUDE.md
- Include correct usage patterns and common pitfalls
- Add testing strategies to verify correct behavior
- Examples: BASE_URL behavior, routing edge cases, build-time vs runtime differences

## Development Best Practices

### File Operations
- **Always read files first** before trying to write to them
- **Check if dev servers are running** before starting new ones
- **Use absolute paths** for file operations, not relative paths
- **Verify directory structure** before creating files in nested paths

### Code Quality Standards
- **Follow existing project conventions**: indentation, naming, patterns
- **Check existing dependencies** before assuming libraries are available
- **Look at neighboring files** to understand architectural patterns
- **Use existing utilities and components** rather than creating duplicates

### CSS and Styling Guidelines
- **Use utility-first approaches** when available (Tailwind, Bootstrap, etc.)
- **Minimize custom CSS** - prefer framework utilities
- **Avoid CSS resets** that interfere with framework normalizations
- **Extract repeated utility combinations** into semantic classes using framework patterns (@apply, etc.)

## Git & Version Control

### Commit Preparation
- **Always stage ALL changes** with `git add -A` or equivalent before committing
- **Check git status** to ensure no untracked modifications are missed
- **Use git diff** to review changes before committing
- **Check recent commit messages** to follow repository's commit style

### Commit Message Standards
- **Write descriptive commit messages** that explain the "why" not just the "what"
- **Keep first line under 50 characters** for better Git tool compatibility
- **Include co-author attribution** when AI assisted:
  ```
  🤖 Generated with [Claude Code](https://claude.ai/code)
  
  Co-Authored-By: Claude <noreply@anthropic.com>
  ```

### Pre-Commit Validation
- **Run linting and type checking** if available in the project
- **Check for sensitive information** before committing (API keys, secrets)
- **Verify builds succeed** before pushing to remote
- **Test critical user paths** after significant changes

## Component & Architecture Patterns

### Component Design Principles
- **Props with TypeScript interfaces** for type safety where supported
- **Semantic HTML structure** with accessibility in mind
- **Consistent hover effects** and transitions
- **Responsive design** with mobile-first approach
- **Reusable patterns** over one-off implementations

### URL and Routing Handling
- **Understand framework routing behavior** (static vs dynamic)
- **Handle base paths correctly** for different deployment scenarios
- **Test internal links** in multiple environments
- **Use framework-specific link components** when available
- **Consider SEO implications** of URL structures

## Error Handling & Debugging

### Debugging Methodology
- **Make small, incremental changes** rather than large refactoring
- **Test after each change** to isolate issues quickly
- **Use framework-specific debugging tools** when available
- **Check browser console** for client-side errors
- **Verify network requests** for API-related issues

### Problem-Solving Approach
- **Read error messages carefully** - they often contain the solution
- **Check framework documentation** via Context7 before searching elsewhere
- **Look for similar patterns** in the existing codebase
- **Consider environment differences** (dev vs prod, different OSes)
- **Isolate variables** by testing one change at a time

## Security & Privacy

### Security Best Practices
- **Never commit secrets** (API keys, passwords, tokens) to repositories
- **Use environment variables** for sensitive configuration
- **Validate and sanitize inputs** in forms and user interfaces
- **Follow framework security guidelines** for your specific stack
- **Keep dependencies updated** and audit for vulnerabilities

### Data Privacy
- **Implement proper data handling** according to relevant regulations
- **Use secure communication protocols** (HTTPS, secure WebSocket)
- **Consider data minimization** - only collect what's necessary
- **Implement proper access controls** where applicable

## Performance & Optimization

### General Performance Principles
- **Optimize assets** (images, fonts, scripts) using framework tools
- **Minimize bundle sizes** through code splitting and tree shaking
- **Use framework caching strategies** appropriately
- **Consider loading strategies** (lazy loading, preloading)
- **Monitor build output sizes** and performance metrics

### Asset Management
- **Use framework asset optimization** features when available
- **Prefer vector graphics** (SVG) for icons and simple graphics
- **Optimize images** for different screen densities and sizes
- **Use appropriate font loading strategies** to prevent layout shifts

## Accessibility & User Experience

### Accessibility Standards
- **Use semantic HTML** elements appropriately
- **Provide alt text** for images and meaningful content
- **Ensure keyboard navigation** works for interactive elements
- **Maintain proper contrast ratios** for text and backgrounds
- **Test with screen readers** when possible

### User Experience Principles
- **Design for mobile-first** responsive experiences
- **Provide clear visual feedback** for interactive elements
- **Use consistent navigation patterns** throughout the application
- **Consider loading states** and error handling in the UI
- **Test critical user journeys** across different devices

## Framework-Agnostic Patterns

### Environment Configuration
- **Use environment variables** for configuration differences
- **Handle development vs production** differences gracefully
- **Support multiple deployment targets** (subdirectories, custom domains)
- **Document environment-specific setup** requirements

### Build & Deployment
- **Understand your build process** and what it produces
- **Test built artifacts** before deployment
- **Consider deployment target requirements** (static hosting, server requirements)
- **Document deployment procedures** for other developers

---

## Usage Instructions

1. **Copy this template** to your project as `CLAUDE.md`
2. **Add project-specific sections** below this template
3. **Customize framework-specific commands** in the testing sections
4. **Document project-specific patterns** and architectural decisions
5. **Keep this updated** as you discover new patterns and gotchas

## Quick Setup Commands

```bash
# Set up Git template directory (run once globally)
mkdir -p ~/.git-templates
cp claude-global-template.md ~/.git-templates/CLAUDE.md
git config --global init.templateDir ~/.git-templates

# Initialize Claude-aware project (run in each new project)
claude-init() {
  if [ ! -f CLAUDE.md ]; then
    cp ~/.git-templates/CLAUDE.md ./CLAUDE.md
    echo "CLAUDE.md initialized with universal patterns"
  else
    echo "CLAUDE.md already exists"
  fi
}

# Add to your shell profile (.zshrc, .bashrc, etc.)
alias claude-init='claude-init'
```

Remember: These are universal principles. Always add project-specific guidelines, architectural decisions, and framework-specific patterns to your project's CLAUDE.md file.