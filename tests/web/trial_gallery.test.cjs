const test = require('node:test');
const assert = require('node:assert/strict');
const { createHash } = require('node:crypto');
const { readFileSync } = require('node:fs');
const path = require('node:path');
const { runInNewContext } = require('node:vm');

test('the trial gallery selects only recorded frames and describes the correct wave outcome', () => {
  const root = path.join(__dirname, '../..');
  const proof = path.join(root, 'docs/validation/endless-record');
  const records = JSON.parse(readFileSync(path.join(proof, 'frames.json'), 'utf8'));
  const page = readFileSync(path.join(root, 'export/web/trials/index.html'), 'utf8');
  const controls = { frame: {}, caption: {}, full: {}, picker: {
    hidden: true,
    addEventListener(type, callback) { assert.equal(type, 'change'); this.change = callback; }
  }};
  runInNewContext(page.match(/<script>([\s\S]+?)<\/script>/)[1], {
    document: { getElementById: id => controls[id] }
  });
  assert.equal(controls.picker.hidden, false);
  for (const [key, expected] of Object.entries({ record: /43.*2 波/, below: /37.*4 波/, tie: /41.*追平/, first: /1 波.*第一/ })) {
    const name = key + '.webp';
    assert.ok(page.includes('value="' + key + '"'));
    controls.picker.change({target: {value: key}});
    assert.equal(controls.frame.src, name);
    assert.equal(controls.full.href, name);
    assert.match(controls.caption.textContent, expected);
    assert.equal(controls.frame.alt, controls.caption.textContent);
    assert.equal(createHash('sha256').update(readFileSync(path.join(proof, 'frames', name))).digest('hex'), records[name].webp_sha256);
  }
});
