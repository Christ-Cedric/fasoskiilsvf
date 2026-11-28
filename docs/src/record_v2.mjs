import { chromium } from './node_modules/playwright-core/index.mjs';
import path from 'path';
import fs from 'fs';
import { fileURLToPath } from 'url';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

const chromePath = '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome';
const outputDir = path.resolve(__dirname, '../video_motion');

if (!fs.existsSync(outputDir)) {
  fs.mkdirSync(outputDir, { recursive: true });
}

async function recordMotionVideo() {
  console.log('🚀 Launching Chrome for Motion Design Demo Recording (V2 with Voiceover)...');
  const browser = await chromium.launch({
    executablePath: chromePath,
    headless: true,
    args: [
      '--window-size=1280,720',
      '--autoplay-policy=no-user-gesture-required',
      '--disable-gpu',
      '--no-sandbox'
    ]
  });

  const context = await browser.newContext({
    viewport: { width: 1280, height: 720 },
    recordVideo: {
      dir: outputDir,
      size: { width: 1280, height: 720 }
    }
  });

  const page = await context.newPage();
  const htmlPath = 'file://' + path.resolve(__dirname, 'motion_player.html');
  console.log(`Loading player: ${htmlPath}`);
  await page.goto(htmlPath);

  console.log('🎬 Starting 6-Act Motion Sequence synchronized with Voiceover...');
  await page.evaluate(() => window.startMotionSequence());

  // Wait until animationFinished is true (timeout 180s)
  await page.waitForFunction(() => window.animationFinished === true, null, { timeout: 180000 });
  console.log('✅ Motion sequence completed!');

  await page.waitForTimeout(1000);

  await page.close();
  await context.close();
  await browser.close();

  const files = fs.readdirSync(outputDir).filter(f => f.endsWith('.webm'));
  if (files.length > 0) {
    const latestVideo = files.sort((a, b) => {
      return fs.statSync(path.join(outputDir, b)).mtimeMs - fs.statSync(path.join(outputDir, a)).mtimeMs;
    })[0];
    const finalDest = path.resolve(__dirname, 'raw_motion.webm');
    fs.copyFileSync(path.join(outputDir, latestVideo), finalDest);
    console.log(`Saved raw video to: ${finalDest}`);
  } else {
    console.error('⚠️ No video file generated.');
    process.exit(1);
  }
}

recordMotionVideo().catch(err => {
  console.error('❌ Error recording motion video:', err);
  process.exit(1);
});
