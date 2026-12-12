const {test} = require('node:test');
const assert = require('node:assert/strict');
const {execFileSync} = require('node:child_process');
const {mkdtempSync, readFileSync, writeFileSync, rmSync} = require('node:fs');
const {join} = require('node:path');
const {tmpdir} = require('node:os');
const source = path => readFileSync(join(__dirname, '../..', path), 'utf8');

test('native first-visit copy keeps the entire real DK1 slip on denial or an unconfirmed write', () => {
  const html = source('export/web/shell.html');
  const receipt = source('docs/validation/first-minute/robot.txt').trimEnd();
  assert.match(receipt.split('\n').at(-1), /^DK1:.{40,}$/);
  const fragment = html.match(/<dialog id="slip"[\s\S]*?<\/script>/)[0];
  const dir = mkdtempSync(join(tmpdir(), 'slip-'));
  try {
    const file = join(dir, 'probe.html');
    writeFileSync(file, `<!doctype html><meta charset="UTF-8"><canvas id="canvas" tabindex="0"></canvas>
      ${fragment}<script>
      (async () => {
        const text = ${JSON.stringify(receipt)};
        const dialog = document.querySelector('dialog'), field = document.querySelector('textarea');
        let count = 0;
        for (const method of ['denied', 'absent', 'void', 'timeout', 'ok']) {
          let attempted;
          Object.defineProperty(navigator, 'clipboard', {configurable:true, value:
            method === 'absent' ? undefined : {writeText(value) {
              attempted = value;
              if (method === 'denied') return Promise.reject(new DOMException('Denied','NotAllowedError'));
              if (method === 'timeout') return new Promise(() => {});
              if (method === 'ok') return Promise.resolve();
            }}});
          copyFirstVisit(text, '長按文字複製', '戻る', 'Copied');
          await new Promise(r => setTimeout(r, method === 'timeout' ? 1800 : 60));
          if (method !== 'absent' && attempted !== text) break;
          if (method === 'ok') {
            if (dialog.open || document.querySelector('output').hidden) break;
          } else {
            if (!dialog.open || !field.readOnly || !field.getBoundingClientRect().height ||
                field.value !== text || field.selectionStart || field.selectionEnd !== text.length) break;
            dialog.querySelector('button').click();
            await new Promise(r => setTimeout(r, 60));
            if (dialog.open || field.value) break;
          }
          ++count;
        }
        document.title = 'verified-' + count;
      })();
      </script>`);
    if (process.env.SLIP_ENGINE === 'webkit') {
      const title = execFileSync('python3', [join(__dirname, 'slip_webkit.py'), file], {timeout:30000});
      assert.equal(title.toString().trim(), 'verified-5');
      return;
    }
    const dom = execFileSync(process.env.CHROME || 'chromium', ['--headless', '--no-sandbox',
      '--disable-gpu', '--disable-background-networking', '--user-data-dir=' + dir,
      '--virtual-time-budget=5000', '--dump-dom', 'file://' + file], {stdio:['ignore','pipe','pipe'], timeout:30000});
    assert.match(dom.toString(), /<title>verified-5<\/title>/);
  } finally {
    rmSync(dir, {recursive:true, force:true});
  }
});
