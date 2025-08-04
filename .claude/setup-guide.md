# Claude Code Global Template Setup Guide

This directory contains a complete system for generalizing Claude Code instructions and best practices across all your projects.

## 📁 Files Overview

### `claude-global-template.md`
Universal template containing generalizable principles from this project's CLAUDE.md:
- Critical testing requirements (dev & production)
- Context7 documentation strategy  
- Development best practices & code quality standards
- Git commit standards with co-author attribution
- Security, performance, and accessibility principles
- Framework-agnostic patterns for URLs, components, debugging

### `claude-shell-functions.sh`
Helper shell functions for easy setup and workflow:
- `claude-setup-global` - One-time global template setup
- `claude-init` - Add CLAUDE.md to any project
- `claude-test` - Interactive testing workflow helper
- `claude-commit` - Commit with testing checklist
- `claude-docs` - Context7 usage reminders
- `claude-debug-urls` - BASE_URL debugging helper

### `setup-guide.md` (this file)
Instructions and overview of the system.

## 🚀 Quick Setup (When Ready)

### 1. Initial Global Setup
```bash
# From this directory
cd .claude
source claude-shell-functions.sh
claude-setup-global
```
This copies the template to `~/.git-templates/CLAUDE.md` and configures Git globally.

### 2. Add Functions to Your Shell
Choose one approach:

**Option A: Source the file**
```bash
# Add to ~/.zshrc or ~/.bashrc
echo "source $(pwd)/claude-shell-functions.sh" >> ~/.zshrc
```

**Option B: Copy functions directly**
```bash
# Copy the function definitions into your shell config file
cat claude-shell-functions.sh >> ~/.zshrc
```

### 3. Use in Any Project
```bash
cd /path/to/any/project
claude-init  # Creates CLAUDE.md with universal template
# Then add project-specific guidelines below the template
```

## 🎯 What This Achieves

### Consistent Standards
- Same testing requirements across all projects
- Unified commit message format with Claude attribution
- Consistent security and performance practices

### Automated Best Practices
- Pre-commit testing checklists prevent issues like BASE_URL problems
- Context7 becomes default for documentation lookup
- Framework detection helps with appropriate commands

### Easy Onboarding
- New projects get comprehensive guidelines immediately
- Team members see consistent practices across repositories
- No need to recreate common patterns for each project

### Framework Agnostic
- Works with React, Vue, Astro, Django, Rails, etc.
- Universal principles apply regardless of tech stack
- Project-specific details added below the template

## 📋 Workflow After Setup

1. **New Project**: Run `claude-init` to get universal CLAUDE.md
2. **Before Coding**: Review Context7 reminders with `claude-docs`
3. **During Development**: Use `claude-test` for testing workflow
4. **Before Commits**: Use `claude-commit` for testing checklist
5. **Debugging URLs**: Use `claude-debug-urls` for BASE_URL issues

## 🔧 Customization

### Per Project
Add project-specific sections to CLAUDE.md below the universal template:
- Framework-specific commands and patterns
- Architecture decisions and conventions
- Deployment-specific requirements
- Team workflows and standards

### Global Template Updates
When you discover new universal patterns:
1. Update `claude-global-template.md`
2. Run `claude-setup-global` to refresh the global template
3. Existing projects keep their current CLAUDE.md files
4. New projects get the updated template

## 🏆 Benefits Realized

Based on our experience with the BASE_URL issue:

- **Prevents commit failures**: Mandatory testing catches environment differences
- **Speeds up documentation**: Context7 usage becomes automatic
- **Improves code quality**: Consistent patterns and security practices
- **Reduces debugging time**: Common issues documented with solutions
- **Enables knowledge sharing**: Universal patterns captured and reused

## 📚 Future Enhancements

Consider requesting from Anthropic:
- Native global instructions feature in Claude Code
- Project template system with automatic CLAUDE.md generation
- Integration with popular development workflows

Until then, this system provides immediate benefits with minimal setup overhead.

---

**Ready to start?** When you have time, just run the setup commands above and you'll have consistent Claude Code guidance across all your projects!