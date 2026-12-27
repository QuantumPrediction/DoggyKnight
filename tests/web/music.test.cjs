const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const test = require('node:test');
const vm = require('node:vm');

const html = fs.readFileSync(path.join(__dirname, '../../export/web/music.html'), 'utf8');
const script = html.match(/<script>([\s\S]*?)<\/script>/)[1];

function room(play) {
  function element(dataset = {}) {
    return { dataset, attributes: {}, textContent: '', setAttribute(key, val) { this.attributes[key] = val; },
      addEventListener(key, fn) { this[key] = fn; } };
  }
  const songs = [
    element({ cue: 'field', chapter: 1, place: '石中劍', kind: '探索', title: '小徑上的金色腳印' }),
    element({ cue: 'boss_3', chapter: 3, place: '湖中仙女', kind: '頭目', title: '鏡塔裡的兩個名字' }),
    element({ cue: 'field_6', chapter: 6, place: '卡姆蘭之戰', kind: '探索', title: '旗影下的歸途' }),
    element({ cue: 'bow_lock', sample: 'true', place: '遠射', kind: '箭線固定', title: '弓兵鎖定' }),
    element({ cue: 'camp', cover: '../camp/company.webp', place: '旅途小憩', kind: '營火', title: '爐火旁的晚風' }),
  ];
  const nodes = Object.fromEntries(['audio', 'art', 'place', 'name', 'error'].map(key => [key, element()]));
  nodes.audio.play = play;
  nodes.audio.src = 'field.mp3';
  vm.runInNewContext(script, { document: {
    querySelector: id => nodes[id.slice(1)], querySelectorAll: () => [songs[4], ...songs.slice(0, 4)],
  } });
  return {songs, ...nodes};
}

test('audition waits for input and switches one player, artwork and active score together', () => {
  let calls = 0;
  const r = room(() => { calls++; return Promise.resolve(); });
  assert.match(html.match(/<audio\b[^>]*>/)[0], /preload="none"/);
  assert.doesNotMatch(html.match(/<audio\b[^>]*>/)[0], /autoplay/);
  assert.equal(calls, 0);
  r.songs[1].click();
  assert.equal(calls, 1);
  assert.equal(r.audio.src, 'boss_3.mp3');
  assert.equal(r.art.src, 'chapter-3.webp');
  assert.equal(r.place.textContent, '湖中仙女 · 頭目');
  assert.equal(r.songs[0].attributes['aria-pressed'], 'false');
  assert.equal(r.songs[1].attributes['aria-pressed'], 'true');
  assert.equal(r.audio.attributes['aria-label'], r.name.textContent);
  r.audio.currentTime = 12;
  r.songs[1].click();
  assert.equal(r.audio.currentTime, 12);
});

test('a late playback failure cannot replace the currently selected cue status', async () => {
  const pending = [];
  const r = room(() => new Promise((_, reject) => pending.push(reject)));
  r.songs[1].click();
  r.songs[2].click();
  pending[0](new Error('interrupted old cue'));
  await new Promise(setImmediate);
  assert.equal(r.error.textContent, '');
  assert.equal(r.audio.src, 'field_6.mp3');
  pending[1](new Error('failed current cue'));
  await new Promise(setImmediate);
  assert.ok(r.error.textContent.includes('重試'));
});

test('a combat sample replays from its onset, then yields the same player to the score', () => {
  const r = room(() => Promise.resolve());
  r.songs[3].click();
  assert.equal(r.audio.src, 'bow_lock.wav');
  assert.equal(r.art.src, 'bow_lock.webp');
  r.audio.currentTime = 0.10;
  r.songs[3].click();
  assert.equal(r.audio.currentTime, 0);
  r.songs[0].click();
  assert.equal(r.audio.src, 'field.mp3');
  assert.equal(r.art.className, '');
  assert.equal(r.songs[3].attributes['aria-pressed'], 'false');
});

test('the opening selection matches the player even with the quiet pieces listed first', () => {
  const r = room(() => Promise.resolve());
  assert.equal(r.songs[0].attributes['aria-pressed'], 'true');
  r.songs[4].click();
  assert.equal(r.audio.src, 'camp.mp3');
  assert.equal(r.art.src, '../camp/company.webp');
  assert.equal(r.songs[0].attributes['aria-pressed'], 'false');
  r.songs[1].click();
  assert.equal(r.art.src, 'chapter-3.webp');
});
