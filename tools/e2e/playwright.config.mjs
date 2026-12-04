import { defineConfig } from '@playwright/test';

export default defineConfig({
  testDir: './tests',
  timeout: 45000,
  retries: 0,
  use: {
    baseURL: 'http://127.0.0.1:5173',
    headless: true,
  },
  webServer: {
    command: 'node ../../tools/serve-dist.mjs',
    url: 'http://127.0.0.1:5173/',
    reuseExistingServer: true,
    timeout: 15000,
  },
});
