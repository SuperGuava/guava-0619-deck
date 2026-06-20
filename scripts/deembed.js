// de-embed: output/index.html(완전 임베드) → site/index.html + site/media/* (외부참조)
// 웹배포(GitHub Pages)용 경량 빌드. 90MB 단일파일은 카톡/메일 공유용으로 별도 유지.
// 사용법: node scripts/deembed.js
const fs = require('fs');
const path = require('path');

const SRC = path.join(__dirname, '..', 'output', 'index.html');
const OUT_DIR = path.join(__dirname, '..', 'site');
const MEDIA_DIR = path.join(OUT_DIR, 'media');
fs.mkdirSync(MEDIA_DIR, { recursive: true });

const EXT = { 'video/mp4': 'mp4', 'audio/mpeg': 'mp3', 'image/jpeg': 'jpg', 'image/png': 'png', 'font/woff2': 'woff2' };

let html = fs.readFileSync(SRC, 'utf8');

// 1) 오디오: 7MB짜리 base64 맵(window.__AUDIO__)을 제거하면 코드가 자동으로
//    파일 fallback('../assets/audio/'+t+'.mp3')을 탄다. 경로만 media/로 바꾸고 mp3 원본 복사.
html = html.replace(/<script id="audio-data">[\s\S]*?<\/script>/, '');
html = html.replace(/'\.\.\/assets\/audio\/'\+t\+'\.mp3'/, "'media/'+t+'.mp3'");
const AUDIO_SRC = path.join(__dirname, '..', 'assets', 'audio');
let mp3 = 0;
for (const f of fs.readdirSync(AUDIO_SRC)) {
  if (f.endsWith('.mp3')) { fs.copyFileSync(path.join(AUDIO_SRC, f), path.join(MEDIA_DIR, f)); mp3++; }
}
console.log(`copied ${mp3} audio files -> site/media/`);

// 2) 나머지 미디어: data:URI(비디오/이미지/폰트)를 외부 파일로 추출
const re = /data:([\w/.+-]+);base64,([A-Za-z0-9+/=]+)/g;

let n = 0, saved = 0;
html = html.replace(re, (full, mime, b64) => {
  const ext = EXT[mime] || mime.split('/')[1].replace(/[^\w]/g, '');
  const name = `asset${String(++n).padStart(2, '0')}.${ext}`;
  const buf = Buffer.from(b64, 'base64');
  fs.writeFileSync(path.join(MEDIA_DIR, name), buf);
  saved += buf.length;
  return `media/${name}`;
});

fs.writeFileSync(path.join(OUT_DIR, 'index.html'), html, 'utf8');
console.log(`extracted ${n} media files (${(saved / 1048576).toFixed(1)}MB) -> site/media/`);
console.log(`site/index.html: ${(Buffer.byteLength(html) / 1024).toFixed(0)}KB`);

// self-check: 실제 임베드된 payload(100자+ base64)가 남아있으면 실패.
// trackSrc의 'data:audio/mpeg;base64,'+d 같은 리터럴은 payload가 아니므로 제외.
const leftover = (html.match(/data:[a-z]+\/[a-z0-9.+-]+;base64,[A-Za-z0-9+/=]{100,}/g) || []).length;
if (leftover) { console.error(`FAIL: ${leftover} data URIs still embedded`); process.exit(1); }
console.log('OK: no embedded data URIs remain');
