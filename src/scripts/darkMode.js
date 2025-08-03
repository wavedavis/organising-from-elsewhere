// Dark mode detection and management
class DarkModeManager {
  constructor() {
    this.storageKey = 'dark-mode-preference';
    this.darkClass = 'dark';
    this.init();
  }

  init() {
    // Apply initial theme before page renders to prevent flash
    this.applyInitialTheme();
    
    // Set up media query listener for OS preference changes
    this.setupMediaQueryListener();
    
    // Set up toggle functionality when DOM is ready
    if (document.readyState === 'loading') {
      document.addEventListener('DOMContentLoaded', () => this.setupToggle());
    } else {
      this.setupToggle();
    }
  }

  applyInitialTheme() {
    const preference = this.getPreference();
    const isDark = this.shouldUseDarkMode(preference);
    
    if (isDark) {
      document.documentElement.classList.add(this.darkClass);
    } else {
      document.documentElement.classList.remove(this.darkClass);
    }
  }

  getPreference() {
    // Check localStorage first
    const stored = localStorage.getItem(this.storageKey);
    if (stored && ['light', 'dark', 'auto'].includes(stored)) {
      return stored;
    }
    return 'auto'; // Default to auto (OS preference)
  }

  setPreference(preference) {
    localStorage.setItem(this.storageKey, preference);
    this.applyTheme(preference);
  }

  shouldUseDarkMode(preference = this.getPreference()) {
    if (preference === 'dark') return true;
    if (preference === 'light') return false;
    
    // Auto mode - check OS preference
    return window.matchMedia('(prefers-color-scheme: dark)').matches;
  }

  applyTheme(preference = this.getPreference()) {
    const isDark = this.shouldUseDarkMode(preference);
    
    if (isDark) {
      document.documentElement.classList.add(this.darkClass);
    } else {
      document.documentElement.classList.remove(this.darkClass);
    }

    // Update toggle button state if it exists
    this.updateToggleState(preference);
    
    // Dispatch custom event for other components
    window.dispatchEvent(new CustomEvent('themeChanged', { 
      detail: { isDark, preference } 
    }));
  }

  setupMediaQueryListener() {
    const mediaQuery = window.matchMedia('(prefers-color-scheme: dark)');
    
    mediaQuery.addEventListener('change', (e) => {
      const preference = this.getPreference();
      // Only apply if in auto mode
      if (preference === 'auto') {
        this.applyTheme('auto');
      }
    });
  }

  setupToggle() {
    const toggle = document.getElementById('dark-mode-toggle');
    if (!toggle) return;

    toggle.addEventListener('click', () => {
      const currentPreference = this.getPreference();
      let newPreference;

      // Cycle through: auto -> light -> dark -> auto
      switch (currentPreference) {
        case 'auto':
          newPreference = 'light';
          break;
        case 'light':
          newPreference = 'dark';
          break;
        case 'dark':
          newPreference = 'auto';
          break;
        default:
          newPreference = 'auto';
      }

      this.setPreference(newPreference);
    });
  }

  updateToggleState(preference) {
    const toggle = document.getElementById('dark-mode-toggle');
    if (!toggle) return;

    const icons = {
      auto: '🌓', // Auto (OS preference)
      light: '☀️', // Light mode
      dark: '🌙'   // Dark mode
    };

    const labels = {
      auto: 'Auto (follows system)',
      light: 'Light mode',
      dark: 'Dark mode'
    };

    toggle.textContent = icons[preference] || icons.auto;
    toggle.title = labels[preference] || labels.auto;
    toggle.setAttribute('aria-label', labels[preference] || labels.auto);
  }

  // Public methods for external use
  getCurrentTheme() {
    return {
      preference: this.getPreference(),
      isDark: this.shouldUseDarkMode()
    };
  }

  toggle() {
    const currentPreference = this.getPreference();
    const newPreference = currentPreference === 'dark' ? 'light' : 'dark';
    this.setPreference(newPreference);
  }
}

// Initialize dark mode manager
const darkModeManager = new DarkModeManager();

// Export for use in other scripts
if (typeof window !== 'undefined') {
  window.darkModeManager = darkModeManager;
}