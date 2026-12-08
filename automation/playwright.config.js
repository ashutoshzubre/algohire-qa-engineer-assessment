const { defineConfig } = require('@playwright/test');
module.exports = defineConfig({
  testDir: './tests',
  use: { baseURL: process.env.BASE_URL || 'https://automationintesting.online', browserName: 'chromium' },
  reporter: [['list'], ['html', { open: 'never' }]],
  retries: 1
});
