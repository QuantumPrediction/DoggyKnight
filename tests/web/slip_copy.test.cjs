const {test} = require('node:test');
const assert = require('node:assert/strict');
const {readFileSync} = require('node:fs');
const {join} = require('node:path');
const {runInNewContext} = require('node:vm');
const source = path => readFileSync(join(__dirname, '../..', path), 'utf8');

test('first-visit Web bridge passes the original slip and three localized messages, then cleans up', async () => {
  const html = source('export/web/shell.html');
  const gd = source('ui/pause/first_receipt.gd');
  assert.match(gd, /browser\.copyFirstVisit\(summary\.text, tr\("UI_FIRST_MANUAL"\), tr\("UI_FIRST_CLOSE"\), tr\("UI_FIRST_COPIED"\)\)/);
  assert.match(html, /<textarea id="slip-text" readonly/);
  const slip = source('docs/validation/first-minute/robot.txt').trimEnd();
  const textarea = {focus() {}, select() { this.selected = true; }};
  const button = {}, label = {}, window = {};
  const dialog = {
    querySelector: k => ({button, label, textarea})[k],
    showModal() { this.open = true; },
    close() { this.open = false; this.onclose(); }
  };
  const context = {window, document: {getElementById: k => ({slip:dialog, copied:{}, canvas:{focus(){}}})[k]},
    setTimeout, clearTimeout, navigator: {clipboard:{writeText: async () => { throw Error('denied'); }}}};
  runInNewContext(html.match(/<script id="slip-copy">([\s\S]*?)<\/script>/)[1], context);
  await window.copyFirstVisit(slip, '長按文字複製', '返回', '已複製');
  assert.ok(dialog.open && textarea.selected);
  assert.equal(textarea.value, slip);
  assert.equal(label.textContent, '長按文字複製');
  assert.equal(button.textContent, '返回');
  button.onclick();
  assert.equal(textarea.value, '');
  assert.equal(dialog.open, false);
});
