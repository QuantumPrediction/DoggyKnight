const test = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const { runInNewContext } = require('node:vm');

const root = path.join(__dirname, '../../export/web/chapters');
const source = fs.readFileSync(path.join(root, 'spell-replay.js'), 'utf8');

test('the tower alone loads its two verified takes and leaving stops playback', () => {
  const buttons = ['mirrors', 'moon'].map(spell => ({
    dataset: { spell },
    addEventListener(type, handler) { assert.equal(type, 'click'); this.click = handler; },
    setAttribute(key, value) { this[key] = value; }
  }));
  const video = {
    stops: 0, resets: 0,
    pause() { this.stops++; },
    load() { this.resets++; },
    removeAttribute(key) { delete this[key]; }
  };
  const caption = {}, link = {};
  const panel = {
    querySelector: selector => selector === 'video' ? video : caption,
    querySelectorAll: () => buttons
  };
  const replay = runInNewContext(source + '\ncreateSpellReplay(panel, link)', { panel, link });
  replay.show(false);
  assert.equal(link.hidden, true);
  assert.equal(video.src, undefined);
  assert.equal(video.resets, 0);
  replay.show(true);
  assert.equal(panel.hidden, false);
  for (const [index, spell] of ['mirrors', 'moon'].entries()) {
    buttons[index].click();
    assert.equal(buttons[index]['aria-pressed'], 'true');
    assert.equal(buttons[1 - index]['aria-pressed'], 'false');
    assert.equal(video.src, spell + '.mp4');
    assert.equal(video.poster, spell + '.webp');
    assert.match(caption.textContent, index ? /扇形/ : /分身/);
    assert.equal(fs.readFileSync(path.join(root, video.src)).toString('ascii', 4, 8), 'ftyp');
    assert.equal(fs.readFileSync(path.join(root, video.poster)).toString('ascii', 8, 12), 'WEBP');
    const stops = video.stops;
    replay.show(true);
    assert.equal(video.stops, stops);
  }
  replay.show(false);
  assert.equal(panel.hidden, true);
  assert.equal(video.src, undefined);
  assert.equal(video.poster, undefined);
  assert.equal(video.resets, 1);
  replay.show(true);
  assert.equal(video.src, 'mirrors.mp4');
});
