// A config for compare-ui-demo — `./workspace.sh compare-ui-demo new <product> <feature>` copies it to compare-ui-demo/<product>/<feature>/config.ts.
import type { Page } from 'playwright';
import type { Config, Pair } from './compare-ui-demo.ts';

// [name, the design's selector, the built page's selector] — Playwright selectors, so text and structure work:
// 'button:text-is("儲存")', '.pane >> nth=1', '.item >> nth=0 >> xpath=./*[1]', 'xpath=../..' for a parent.
const PAIRS: Pair[] = [
  ['頁面標題', 'h1.page-title', '.page-header h1'],
  ['搜尋列', '.filter-bar', '.query-panel'],
  ['表格表頭', 'table thead th', '.el-table th'],
  ['主要按鈕', '.btn-primary', '.el-button--primary'],
];

export default {
  demo: '../../docs/assets/<product>/<design>.html',   // a path from this file (served over http by the script) or an http URL
  app: process.env.APP_URL || 'http://127.0.0.1:5173',
  viewport: { width: 1440, height: 900 },
  views: [
    {
      name: 'list',
      pairs: PAIRS,
      demo: async (page: Page, url: string) => { await page.goto(url, { waitUntil: 'networkidle' }); },
      app: async (page: Page, url: string) => { await page.goto(url + '/list', { waitUntil: 'networkidle' }); },
    },
    {
      name: 'edit-dialog',   // a state reached by acting: the same steps on both sides
      pairs: [['對話框', '.modal', '.el-dialog'], ['對話框標題', '.modal h3', '.el-dialog__title']],
      demo: async (page, url) => { await page.goto(url); await page.locator('button', { hasText: '編輯' }).first().click(); },
      app: async (page, url) => { await page.goto(url + '/list'); await page.locator('.el-button', { hasText: '編輯' }).first().click(); },
    },
  ],
} satisfies Config;
