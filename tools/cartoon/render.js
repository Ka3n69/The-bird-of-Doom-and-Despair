// Rasterises the SVG sheets from build.py: node render.js sheets.json out_dir
const { chromium } = require('playwright');
const sheets = require(require('path').resolve(process.argv[2]));
const out = process.argv[3];
(async () => {
  const browser = await chromium.launch();
  const names = Object.keys(sheets);
  await Promise.all([0, 1, 2].map(async k => {
    const page = await browser.newPage();
    for (const n of names.filter((_, i) => i % 3 === k)) {
      const [width, height, svg] = sheets[n];
      await page.setViewportSize({ width, height });
      await page.setContent('<style>*{margin:0}body>svg{display:block}</style>' + svg);
      await page.screenshot({ path: `${out}/${n}.png`, omitBackground: true });
    }
  }));
  await browser.close();
})();
