#!/bin/bash

# Claude Code Universal Shell Functions
# Add this to your ~/.zshrc, ~/.bashrc, or ~/.bash_profile

# Initialize Claude-aware project with universal template
claude-init() {
  if [ ! -f CLAUDE.md ]; then
    if [ -f ~/.git-templates/CLAUDE.md ]; then
      cp ~/.git-templates/CLAUDE.md ./CLAUDE.md
      echo "✅ CLAUDE.md initialized with universal patterns"
      echo "📝 Add project-specific guidelines below the template"
    else
      echo "❌ Global template not found. Run claude-setup-global first."
    fi
  else
    echo "ℹ️  CLAUDE.md already exists"
  fi
}

# Set up global Git template (run once)
claude-setup-global() {
  echo "Setting up global Claude Code template..."
  
  # Create template directory
  mkdir -p ~/.git-templates
  
  # Copy the universal template (assumes you have the template file)
  if [ -f "claude-global-template.md" ]; then
    cp claude-global-template.md ~/.git-templates/CLAUDE.md
    echo "✅ Copied universal template to ~/.git-templates/CLAUDE.md"
  else
    echo "❌ claude-global-template.md not found in current directory"
    echo "Please create the template file first"
    return 1
  fi
  
  # Configure Git to use template
  git config --global init.templateDir ~/.git-templates
  echo "✅ Configured Git to use global template"
  
  echo ""
  echo "Global setup complete! Now you can:"
  echo "  - Run 'claude-init' in any project to add CLAUDE.md"
  echo "  - New Git repos will automatically include the template"
}

# Universal testing function (customize per project)
claude-test() {
  echo "🧪 Testing both development and production environments..."
  echo ""
  
  # Development testing
  echo "1️⃣ Testing development environment:"
  
  # Try to detect project type and suggest appropriate command
  if [ -f "package.json" ]; then
    if grep -q '"dev"' package.json; then
      echo "   Detected Node.js project. Run: npm run dev"
    elif grep -q '"start"' package.json; then
      echo "   Detected Node.js project. Run: npm start"
    fi
  elif [ -f "Gemfile" ] && [ -f "_config.yml" ]; then
    echo "   Detected Jekyll project. Run: bundle exec jekyll serve"
  elif [ -f "config.toml" ] || [ -f "config.yaml" ]; then
    echo "   Detected Hugo project. Run: hugo server"
  elif [ -f "manage.py" ]; then
    echo "   Detected Django project. Run: python manage.py runserver"
  else
    echo "   Project type not detected. Use appropriate dev server command."
  fi
  
  echo "   ✋ Test all navigation and internal links manually"
  echo "   📋 Verify URLs show correct format for development"
  echo ""
  
  # Production testing
  echo "2️⃣ Testing production build:"
  
  if [ -f "package.json" ]; then
    if grep -q '"build"' package.json; then
      echo "   Run: npm run build"
      echo "   Then check dist/, build/, or .next/ directory"
    fi
  elif [ -f "Gemfile" ] && [ -f "_config.yml" ]; then
    echo "   Run: bundle exec jekyll build"
    echo "   Then check _site/ directory"
  elif [ -f "config.toml" ] || [ -f "config.yaml" ]; then
    echo "   Run: hugo"
    echo "   Then check public/ directory"
  else
    echo "   Use appropriate build command for your framework"
  fi
  
  echo "   🔍 Verify built HTML files contain correct URLs"
  echo "   📱 Test critical user paths work correctly"
  echo ""
  
  echo "✅ Both environments tested? Ready to commit!"
  echo "❌ Issues found? Fix before committing!"
}

# Quick commit with testing reminder
claude-commit() {
  echo "🚨 Pre-commit checklist:"
  echo "  ✅ Tested development environment?"
  echo "  ✅ Tested production build?"
  echo "  ✅ All internal links work?"
  echo "  ✅ No sensitive data in commit?"
  echo ""
  
  read -p "All checks passed? (y/N): " -r
  if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo "Staging all changes..."
    git add -A
    
    echo "Current status:"
    git status --short
    
    echo ""
    read -p "Commit message: " -r commit_msg
    
    if [ -n "$commit_msg" ]; then
      git commit -m "$commit_msg

🤖 Generated with [Claude Code](https://claude.ai/code)

Co-Authored-By: Claude <noreply@anthropic.com>"
      echo "✅ Committed with Claude co-author attribution"
    else
      echo "❌ Commit cancelled - no message provided"
    fi
  else
    echo "❌ Commit cancelled - complete testing first"
  fi
}

# Show Context7 reminder
claude-docs() {
  echo "📚 Documentation Best Practices:"
  echo ""
  echo "✅ Use Context7 MCP server for framework documentation"
  echo "   More accurate than web search for:"
  echo "   • React, Vue, Astro, Next.js"
  echo "   • Tailwind, Bootstrap"
  echo "   • Node.js, Python frameworks"
  echo "   • Database libraries"
  echo ""
  echo "❌ Avoid generic web search for technical docs"
  echo "✅ Document non-obvious behaviors in CLAUDE.md"
}

# Quick BASE_URL debugging for web projects
claude-debug-urls() {
  echo "🔍 BASE_URL Debugging Helper:"
  echo ""
  
  if [ -f "astro.config.mjs" ] || [ -f "astro.config.js" ]; then
    echo "Astro project detected:"
    echo "  Development: BASE_URL = '/'"
    echo "  Production: BASE_URL = '/subdirectory' or '/'"
    echo ""
    echo "Common issues:"
    echo "  • Double slashes: //page instead of /page"
    echo "  • Missing slashes: /subdirectorypage instead of /subdirectory/page"
    echo ""
    echo "Test commands:"
    echo "  npm run dev (check URLs in browser)"
    echo "  npm run build && grep -o 'href=\"[^\"]*\"' dist/index.html | head -10"
  else
    echo "For web projects with subdirectory deployment:"
    echo "  • Test both development and production URL formats"
    echo "  • Check build output for correct URL patterns"
    echo "  • Verify internal links work in both environments"
  fi
}

echo "Claude Code shell functions loaded! Available commands:"
echo "  claude-setup-global  # Set up global template (run once)"
echo "  claude-init          # Add CLAUDE.md to current project"
echo "  claude-test          # Testing workflow helper"
echo "  claude-commit        # Commit with testing checklist"
echo "  claude-docs          # Documentation best practices"
echo "  claude-debug-urls    # BASE_URL debugging helper"