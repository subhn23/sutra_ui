import { defineConfig } from '@playwright/test';

export default defineConfig({
  testDir: './test',
  use: { baseURL: 'http://127.0.0.1:4173', channel: process.env.CI ? undefined : 'chrome' },
  webServer: { command: 'node test/server.mjs', url: 'http://127.0.0.1:4173/test/blank.html', reuseExistingServer: false },
});
