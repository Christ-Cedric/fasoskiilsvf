import { chromium } from './node_modules/playwright-core/index.mjs';
import path from 'path';
import fs from 'fs';
import { fileURLToPath } from 'url';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

const chromePath = '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome';
const outputDir = path.resolve(__dirname, '../video');

if (!fs.existsSync(outputDir)) {
  fs.mkdirSync(outputDir, { recursive: true });
}

async function recordMotionVideo() {
  console.log('🚀 Launching Chrome for Motion Design Demo Recording...');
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
  const htmlPath = 'file://' + path.resolve(__dirname, 'video_player.html');
  console.log(`Loading player: ${htmlPath}`);
  await page.goto(htmlPath);

  console.log('🎬 Starting Motion Sequence (44 screens)...');
  await page.evaluate(() => window.startDemoMotion());

  // Wait until animationFinished is true
  await page.waitForFunction(() => window.animationFinished === true, null, { timeout: 180000 });
  console.log('✅ Motion sequence completed!');

  // Small delay to ensure last frame is flushed
  await page.waitForTimeout(1000);

  // Close context to finish writing the video
  await page.close();
  await context.close();
  await browser.close();

  // Find the generated video file and rename it
  const files = fs.readdirSync(outputDir).filter(f => f.endsWith('.webm'));
  if (files.length > 0) {
    const latestVideo = files.sort((a, b) => {
      return fs.statSync(path.join(outputDir, b)).mtimeMs - fs.statSync(path.join(outputDir, a)).mtimeMs;
    })[0];
    const finalDest = path.resolve(__dirname, '../demo_video.webm');
    fs.copyFileSync(path.join(outputDir, latestVideo), finalDest);
    console.log(`🎉 Demo video successfully saved to: ${finalDest}`);
    console.log(`Video File Size: ${(fs.statSync(finalDest).size / (1024 * 1024)).toFixed(2)} MB`);
  } else {
    console.error('⚠️ No .webm video was generated.');
  }
}

recordMotionVideo().catch(err => {
  console.error('❌ Error recording motion video:', err);
  process.exit(1);
});
