import { defineConfig } from '@playwright/test';

export default defineConfig({
  timeout: 60_000,
  workers: 1,
  reporter: 'list',
  outputDir: 'results',
  use: {
    baseURL: process.env.BASE_URL,
    viewport: { width: 1280, height: 860 },
    screenshot: 'on',
    trace: 'on',
    video: { mode: 'on', size: { width: 1280, height: 860 } },
  },
});
