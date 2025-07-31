import { test, expect } from '@playwright/test';

const BASE_URL = 'http://localhost:4321';

// Viewport configurations for responsive testing
const VIEWPORTS = [
  { name: 'desktop', width: 1920, height: 1080 },
  { name: 'tablet', width: 768, height: 1024 },
  { name: 'mobile', width: 375, height: 812 }
];

test.describe('Visual Regression Tests', () => {
  
  test.beforeEach(async ({ page }) => {
    // Wait for fonts to load
    await page.addStyleTag({ content: `
      @import url('https://fonts.googleapis.com/css2?family=Wittgenstein:ital,wght@0,400;0,500;0,600;1,400&family=Figtree:ital,wght@0,300..900;1,300..900&display=swap');
    ` });
  });

  // Full page comparison tests
  for (const viewport of VIEWPORTS) {
    test(`Full page comparison - ${viewport.name}`, async ({ page }) => {
      await page.setViewportSize({ width: viewport.width, height: viewport.height });
      
      // Navigate to Astro site
      await page.goto(BASE_URL);
      await page.waitForLoadState('networkidle');
      
      // Wait for animations to settle
      await page.waitForTimeout(2000);
      
      // Take full page screenshot
      await expect(page).toHaveScreenshot(`full-page-${viewport.name}.png`, {
        fullPage: true,
        animations: 'disabled' // Disable animations for consistent screenshots
      });
    });
  }

  // Component-level tests
  test.describe('Component Visual Tests', () => {
    
    test('Navigation component', async ({ page }) => {
      await page.goto(BASE_URL);
      await page.waitForLoadState('networkidle');
      
      const navigation = page.locator('nav');
      await expect(navigation).toHaveScreenshot('navigation-component.png');
    });

    test('Hero section', async ({ page }) => {
      await page.goto(BASE_URL);
      await page.waitForLoadState('networkidle');
      
      const hero = page.locator('.hero');
      await expect(hero).toHaveScreenshot('hero-section.png');
    });

    test('Services section', async ({ page }) => {
      await page.goto(BASE_URL);
      await page.waitForLoadState('networkidle');
      
      const services = page.locator('section').nth(1); // Services is second section
      await expect(services).toHaveScreenshot('services-section.png');
    });

    test('Quick links section', async ({ page }) => {
      await page.goto(BASE_URL);
      await page.waitForLoadState('networkidle');
      
      const quickLinks = page.locator('section').nth(2); // QuickLinks is third section
      await expect(quickLinks).toHaveScreenshot('quick-links-section.png');
    });

    test('Footer section', async ({ page }) => {
      await page.goto(BASE_URL);
      await page.waitForLoadState('networkidle');
      
      const footer = page.locator('footer');
      await expect(footer).toHaveScreenshot('footer-section.png');
    });
  });

  // Animation tests
  test.describe('Animation Tests', () => {
    
    test('Gradient text animation', async ({ page }) => {
      await page.goto(BASE_URL);
      await page.waitForLoadState('networkidle');
      
      const gradientText = page.locator('.gradient-text');
      
      // Verify gradient animation is running
      const animationName = await gradientText.evaluate(el => 
        getComputedStyle(el).animationName
      );
      expect(animationName).toBe('gradientShift');
      
      const animationDuration = await gradientText.evaluate(el => 
        getComputedStyle(el).animationDuration
      );
      expect(animationDuration).toBe('8s');
    });

    test('Card hover effects', async ({ page }) => {
      await page.goto(BASE_URL);
      await page.waitForLoadState('networkidle');
      
      const serviceCard = page.locator('.card-service').first();
      
      // Take screenshot before hover
      await expect(serviceCard).toHaveScreenshot('service-card-default.png');
      
      // Hover and take screenshot
      await serviceCard.hover();
      await page.waitForTimeout(300); // Wait for transition
      await expect(serviceCard).toHaveScreenshot('service-card-hover.png');
    });
  });

  // Cross-browser comparison
  test.describe('Cross-browser Tests', () => {
    
    ['chromium', 'firefox', 'webkit'].forEach(browserName => {
      test(`${browserName} comparison`, async ({ page }) => {
        await page.goto(BASE_URL);
        await page.waitForLoadState('networkidle');
        
        await expect(page).toHaveScreenshot(`full-page-${browserName}.png`, {
          fullPage: true
        });
      });
    });
  });

  // Baseline regression test
  test('Visual regression baseline', async ({ page }) => {
    await page.goto(BASE_URL);
    await page.waitForLoadState('networkidle');
    await page.waitForTimeout(2000);
    
    await expect(page).toHaveScreenshot('visual-baseline.png', {
      fullPage: true
    });
  });

  // Accessibility tests
  test.describe('Accessibility Visual Tests', () => {
    
    test('High contrast mode', async ({ page }) => {
      await page.goto(BASE_URL);
      
      // Simulate high contrast mode
      await page.addStyleTag({ content: `
        @media (prefers-contrast: high) {
          * { filter: contrast(1.5) !important; }
        }
      ` });
      
      await expect(page).toHaveScreenshot('high-contrast-mode.png', {
        fullPage: true
      });
    });

    test('Dark mode simulation', async ({ page }) => {
      await page.goto(BASE_URL);
      
      // Simulate dark mode preference
      await page.emulateMedia({ colorScheme: 'dark' });
      
      await expect(page).toHaveScreenshot('dark-mode-simulation.png', {
        fullPage: true
      });
    });
  });

  // Performance visual tests
  test.describe('Performance Visual Tests', () => {
    
    test('Page load states', async ({ page }) => {
      await page.goto(BASE_URL, { waitUntil: 'domcontentloaded' });
      
      // Screenshot immediately after DOM content loaded
      await expect(page).toHaveScreenshot('dom-content-loaded.png', {
        fullPage: true
      });
      
      // Wait for network idle and take another screenshot
      await page.waitForLoadState('networkidle');
      await expect(page).toHaveScreenshot('network-idle.png', {
        fullPage: true
      });
    });

    test('Font loading states', async ({ page }) => {
      // Block font loading to test fallback fonts
      await page.route('**/*fonts.googleapis.com*', route => route.abort());
      
      await page.goto(BASE_URL);
      await page.waitForLoadState('networkidle');
      
      await expect(page).toHaveScreenshot('fallback-fonts.png', {
        fullPage: true
      });
    });
  });
});