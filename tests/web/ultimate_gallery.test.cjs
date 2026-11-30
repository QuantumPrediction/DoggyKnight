const assert = require('node:assert/strict');
const { createHash } = require('node:crypto');
const fs = require('node:fs');
const path = require('node:path');
const test = require('node:test');

const root = path.join(__dirname, '../..');
const gallery = path.join(root, 'export/web/ultimates');
const evidence = JSON.parse(fs.readFileSync(path.join(root, 'docs/validation/ultimate-art/movies.json'), 'utf8'));

test('each on-demand film and poster belongs to its matched native take', () => {
  const page = fs.readFileSync(path.join(gallery, 'index.html'), 'utf8');
  const videos = page.match(/<video\b[^>]+>/g);
  assert.equal(videos.length, 3);
  for (const role of ['knight', 'mage', 'archer']) {
    const video = videos.find(tag => tag.includes('src="' + role + '.mp4"'));
    assert.ok(video);
    assert.ok(video.includes('poster="' + role + '.webp"'));
    assert.match(video, /\bcontrols\b/);
    assert.match(video, /preload="none"/);
    assert.doesNotMatch(video, /\bautoplay\b/);
    for (const [ext, key] of [['.mp4', 'mp4_sha256'], ['.webp', 'poster_sha256']]) {
      const hash = createHash('sha256').update(fs.readFileSync(path.join(gallery, role + ext))).digest('hex');
      assert.equal(hash, evidence[role][key]);
    }
    assert.deepEqual(Object.values(evidence[role].paired_native_rgb_identical), Array(7).fill(true));
  }
});
