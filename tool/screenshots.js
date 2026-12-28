// Photographs every screen of the app, in the dark and the light mode:
//   flutter build web --release -t tool/preview.dart
//   node tool/screenshots.js docs/screenshots [part of a name]
// Needs Playwright with Chromium.
const { chromium } = require('playwright');
const fs = require('fs'), http = require('http'), path = require('path');

const root = path.join(__dirname, '../build/web');
const [out, only = ''] = process.argv.slice(2);
const types = { '.html': 'text/html', '.js': 'text/javascript', '.wasm': 'application/wasm', '.json': 'application/json' };
const server = http.createServer((request, response) => {
  const file = path.join(root, decodeURIComponent(request.url.split('?')[0]).replace(/\/$/, '/index.html'));
  fs.readFile(file, (error, data) => {
    response.writeHead(error ? 404 : 200, { 'content-type': types[path.extname(file)] || 'application/octet-stream' });
    response.end(error ? undefined : data);
  });
}).listen(0);

const today = Math.floor((Date.now() - new Date().getTimezoneOffset() * 6e4) / 864e5);
const progress = (more) => ({
  ayah: 4, hadith: 0, read: [0, 1], finishedOn: null, nextAyah: null, ranges: [0, 256], saved: ['q1', 'h7'],
  days: [...Array(12).keys()].map((i) => today - 1 - i).concat([today - 15, today - 16, today - 20]).sort((a, b) => a - b),
  ...more,
});

// Words on the buttons, in both languages.
const words = {
  en: { settings: 'Settings', progress: 'Progress', voice: 'Urdu voice', place: 'Place in the Quran', sources: 'Sources and credits', read: 'Continue reading', start: 'Start reading', mark: 'Mark as read', update: 'Download update' },
  ur: { settings: 'ترتیبات', progress: 'پیش رفت', read: 'مطالعہ جاری رکھیں' },
};

(async () => {
  const browser = await chromium.launch();
  const jobs = [];
  for (const mode of ['dark', 'light']) {
    const add = (name, language, options, steps) => jobs.push({ name: `${mode}/${name}`, mode, language, steps, ...options });
    const w = words.en;
    add('01-home', 'en', {}, []);
    add('02-home-scrolled', 'en', {}, [['scroll', 900]]);
    add('03-reading', 'en', {}, [['tap', w.read]]);
    // A long ayah.
    add('04-ayat-al-kursi', 'en', { progress: { ayah: 261, read: [] } }, [['tap', w.start], ['scroll', 880]]);
    add('05-hadith', 'en', { progress: { read: [0, 1, 2] } }, [['tap', w.read]]);
    add('06-day-complete', 'en', { progress: { read: [0, 1, 2] } }, [['tap', w.read], ['tap', w.mark], ['wait', 1500]]);
    add('07-progress', 'en', {}, [['tap', w.progress]]);
    add('08-settings', 'en', {}, [['tap', w.settings]]);
    add('09-settings-appearance', 'en', {}, [['tap', w.settings], ['scroll', 5000]]);
    add('10-urdu-voice', 'en', { settings: { tarjumahLanguage: 'ur', tafsirLanguage: 'ur' } }, [['tap', w.settings], ['scroll', 420], ['tap', w.voice]]);
    add('11-choose-surah', 'en', {}, [['tap', w.settings], ['scroll', 700], ['tap', w.place]]);
    add('12-sources', 'en', {}, [['tap', w.settings], ['scroll', 5000], ['tap', w.sources]]);
    add('13-voice-offer', 'en', { settings: { tarjumahLanguage: 'ur', tafsirLanguage: 'ur', keepVoice: null } }, []);
    add('14-update-offer', 'en', { query: '?update=slow' }, []);
    add('15-update-downloading', 'en', { query: '?update=slow' }, [['tap', w.update]]);
    add('16-update-ready', 'en', { query: '?update=done' }, [['tap', w.update]]);
    add('17-circular-reveal', 'en', { query: '?reveal' }, [['reveal']]);
    add('18-home-urdu', 'ur', {}, []);
    add('19-reading-urdu', 'ur', {}, [['tap', words.ur.read]]);
    add('20-progress-urdu', 'ur', {}, [['tap', words.ur.progress]]);
    add('21-settings-urdu', 'ur', {}, [['tap', words.ur.settings], ['scroll', 620]]);
    add('22-settings-appearance-urdu', 'ur', {}, [['tap', words.ur.settings], ['scroll', 5000]]);
  }
  // Seen before a mode can be chosen.
  jobs.push({ name: 'dark/00-welcome', mode: 'dark', language: 'en', steps: [], settings: { onboarded: false } });

  const shoot = async ({ name, mode, language, steps, query = '', settings = {}, progress: more = {} }) => {
    const context = await browser.newContext({ viewport: { width: 393, height: 852 }, deviceScaleFactor: 2, hasTouch: true });
    await context.route(/gstatic\.com\/flutter-canvaskit/, (route) => {
      const file = path.join(root, 'canvaskit', route.request().url().split(/canvaskit\/[0-9a-f]+\//)[1]);
      return route.fulfill({ body: fs.readFileSync(file), contentType: types[path.extname(file)] });
    });
    await context.addInitScript(([s, p]) => {
      localStorage.setItem('flutter.settings', JSON.stringify(JSON.stringify(s)));
      localStorage.setItem('flutter.progress', JSON.stringify(JSON.stringify(p)));
    }, [{ onboarded: true, language, dark: mode === 'dark', keepVoice: false, tarjumah: 'irfan', reminderOn: true, reminder: 480, nudgeOn: true, nudge: 1260, arabicScale: 1, ...settings }, progress(more)]);
    const page = await context.newPage();
    page.on('pageerror', (error) => console.log(name, error.message.slice(0, 300)));
    await page.goto(`http://localhost:${server.address().port}/${query}`);
    // Flutter's description for screen readers finds the buttons by name.
    await page.waitForSelector('flt-semantics-placeholder', { state: 'attached', timeout: 30000 });
    await page.waitForTimeout(1800);
    await page.evaluate(() => document.querySelector('flt-semantics-placeholder').click());
    await page.waitForTimeout(800);
    for (const [kind, value] of steps) {
      if (kind === 'tap') {
        const box = await page.getByRole('button', { name: value }).last().boundingBox({ timeout: 8000 });
        await page.mouse.click(box.x + box.width / 2, box.y + box.height / 2);
      } else if (kind === 'scroll') {
        await page.mouse.move(200, 450);
        await page.mouse.wheel(0, value);
      } else if (kind === 'reveal') {
        const box = await page.getByRole('button', { name: /^(Light|Dark) mode$/ }).boundingBox({ timeout: 8000 });
        await page.mouse.click(box.x + box.width / 2, box.y + box.height / 2);
        await page.waitForTimeout(2000);
        continue;
      }
      await page.waitForTimeout(kind === 'wait' ? value : 900);
    }
    const file = path.join(out, `${name}.png`);
    fs.mkdirSync(path.dirname(file), { recursive: true });
    // Without this, what lies under the mouse is highlighted.
    await page.mouse.move(0, 0);
    await page.waitForTimeout(150);
    await page.screenshot({ path: file });
    await context.close();
  };
  const queue = jobs.filter((job) => job.name.includes(only));
  await Promise.all([0, 1, 2, 3].map(async () => {
    for (let job; (job = queue.shift()); ) await shoot(job).catch((error) => console.log(job.name, 'FAILED', error.message.slice(0, 200)));
  }));
  await browser.close();
  server.close();
})();
