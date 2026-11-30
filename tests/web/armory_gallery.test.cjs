const test = require('node:test');
const assert = require('node:assert/strict');
const { createHash } = require('node:crypto');
const { readFileSync } = require('node:fs');
const path = require('node:path');

test('the three switchable fittings show the matching before and after native captures', () => {
  const root = path.join(__dirname, '../..');
  const proof = path.join(root, 'docs/validation/fitting-room');
  const record = JSON.parse(readFileSync(path.join(proof, 'gallery.json'), 'utf8'));
  const page = readFileSync(path.join(root, 'export/web/armory/index.html'), 'utf8');
  const shell = readFileSync(path.join(root, 'export/web/shell.html'), 'utf8');
  assert.match(shell, /href="armory\/"/);
  for (const role of ['knight', 'mage', 'archer']) {
    assert.equal(record[role].before.source, record[role].after.source);
    assert.notEqual(record[role].before.rgb_sha256, record[role].after.rgb_sha256);
    for (const version of ['before', 'after']) {
      const name = role + '-' + version + '.webp';
      assert.ok(page.includes('src="' + name + '"'));
      const bytes = readFileSync(path.join(proof, 'gallery', name));
      assert.equal(createHash('sha256').update(bytes).digest('hex'), record[role][version].webp_sha256);
    }
  }
});
