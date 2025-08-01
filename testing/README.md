# Testing Directory

This directory contains all testing-related files and outputs for the Organising from Elsewhere website.

## Structure

```
testing/
├── README.md                    # This documentation
├── playwright.config.ts         # Playwright configuration
├── spec/                       # Test specification files
│   └── visual-regression.spec.ts
├── reports/                    # Test reports (HTML output)
│   └── index.html
└── results/                    # Test results and artifacts
    └── .last-run.json
```

## Running Tests

Tests are run using the Playwright MCP server, not npx commands. The MCP server uses Chrome browser from /Applications for visual testing.

## Configuration

The Playwright config is set to:
- Test directory: `./spec`
- Output directory: `./results` 
- Reports directory: `./reports`
- Base URL: `http://localhost:4321` (Astro dev server)

## Test Types

- **Visual Regression Tests**: Screenshot-based testing using Playwright MCP server
- **Component Testing**: Individual component visual validation
- **Full Page Testing**: Complete page layout validation