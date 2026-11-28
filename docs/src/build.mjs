// Génère les livrables PDF de FasoSkills :
//   docs/design.pdf  <- design.md
//   docs/report.pdf  <- report.md
//   docs/slides.pdf  <- slides.md (Marp)
// Usage : cd docs/src && npm install && node build.mjs [design|report|slides]
// Chrome/Chromium est requis : CHROME_PATH=/chemin/vers/chrome (macOS : détecté automatiquement).
import { readFileSync, writeFileSync, existsSync, mkdirSync } from 'node:fs';
import { execFileSync } from 'node:child_process';
import { dirname, join, resolve } from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';
import { marked } from 'marked';
import { chromium } from 'playwright-core';

const here = dirname(fileURLToPath(import.meta.url));
const docs = resolve(here, '..');
const chromePath =
  process.env.CHROME_PATH ||
  ['/Applications/Google Chrome.app/Contents/MacOS/Google Chrome', '/usr/bin/google-chrome', '/usr/bin/chromium']
    .find((p) => existsSync(p));
if (!chromePath) throw new Error('Chrome introuvable : définissez CHROME_PATH');

const documents = {
  design: { src: 'design.md', out: 'design.pdf', footer: 'FasoSkills · Design Document (Milestone 1)' },
  report: { src: 'report.md', out: 'report.pdf', footer: 'FasoSkills · Final Engineering Report (Milestone 4)' },
};

async function buildDocument(name) {
  const { src, out, footer } = documents[name];
  const css = readFileSync(join(here, 'style.css'), 'utf8');
  const body = marked.parse(readFileSync(join(here, src), 'utf8'));
  const html = `<!doctype html><html lang="en"><head><meta charset="utf-8"><style>${css}</style></head><body>${body}</body></html>`;
  mkdirSync(join(here, '.build'), { recursive: true });
  const htmlPath = join(here, '.build', `${name}.html`);
  writeFileSync(htmlPath, html);
  const browser = await chromium.launch({ executablePath: chromePath });
  const page = await browser.newPage();
  await page.goto(pathToFileURL(htmlPath).href, { waitUntil: 'networkidle' });
  await page.pdf({
    path: join(docs, out),
    format: 'A4',
    printBackground: true,
    margin: { top: '14mm', bottom: '16mm', left: '15mm', right: '15mm' },
    displayHeaderFooter: true,
    headerTemplate: '<span></span>',
    footerTemplate: `<div style="width:100%;font-size:8px;color:#64748B;padding:0 15mm;display:flex;justify-content:space-between;font-family:Helvetica,Arial,sans-serif"><span>${footer}</span><span><span class="pageNumber"></span> / <span class="totalPages"></span></span></div>`,
  });
  await browser.close();
  console.log(`docs/${out} généré`);
}

function buildSlides() {
  const marp = join(here, 'node_modules', '.bin', 'marp');
  execFileSync(marp, ['slides.md', '--pdf', '--html', '--allow-local-files', '-o', join(docs, 'slides.pdf')], {
    cwd: here,
    env: { ...process.env, CHROME_PATH: chromePath },
    stdio: 'inherit',
  });
}

const targets = process.argv.slice(2);
const wanted = targets.length ? targets : ['design', 'report', 'slides'];
for (const t of wanted) {
  if (t === 'slides') buildSlides();
  else await buildDocument(t);
}
