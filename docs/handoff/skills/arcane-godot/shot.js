const { chromium } = require('playwright');
(async () => {
  const [,, url, w, h, out, waitMs, actions] = process.argv;
  const browser = await chromium.launch({ args: ['--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--ignore-gpu-blocklist'] });
  const page = await browser.newPage({ viewport: { width: +w, height: +h }, deviceScaleFactor: +(process.env.DSF || 1) });
  const logs = [];
  page.on('console', m => { if (m.type() !== 'debug') logs.push(m.type() + ': ' + m.text()); });
  page.on('pageerror', e => logs.push('PAGEERROR ' + e.message));
  await page.goto(url);
  await page.waitForTimeout(+waitMs);
  if (actions) {
    for (const a of JSON.parse(actions)) {
      if (a.down) { await page.mouse.move(a.x, a.y); await page.mouse.down(); }
      if (a.move) { await page.mouse.move(a.x, a.y, { steps: 5 }); }
      if (a.up) { await page.mouse.up(); }
      if (a.click) { await page.mouse.click(a.x, a.y); }
      if (a.key) { await page.keyboard.press(a.key); }
      if (a.wheel) { await page.mouse.move(a.x || 210, a.y || 500); await page.mouse.wheel(0, a.dy); }
      if (a.wait) { await page.waitForTimeout(a.wait); }
      if (a.shot) { await page.screenshot({ path: a.shot }); }
    }
  }
  await page.screenshot({ path: out });
  console.log(logs.filter(l => !/WebGL|GPU stall|swiftshader/i.test(l)).slice(-60).join('\n'));
  await browser.close();
})();
