const {test} = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const file = p => fs.readFileSync(path.join(__dirname, '../..', p), 'utf8');

test('the fixed funnel maps to real calls or explicitly disabled integrations', () => {
  const api = file('platform/analytics.gd');
  const names = Array.from(api.split('const FUNNEL_EVENTS')[1].split('= [')[1].split(']')[0].matchAll(/&"([^"]+)"/g), m=>m[1]);
  const calls = Array.from(file('game/flow/flow_main.gd').matchAll(/analytics\.log_event\(&"([^"]+)"/g), m=>m[1]);
  const intentionallyDisconnected = {
    iap_attempt: 'No signed payment SDK or live purchase flow',
    iap_success: 'Sandbox or local grants cannot establish a verified sale',
    rewarded_ad_claim: 'No real ad provider or verified callback'
  };
  assert.equal(names.length, new Set(names).size);
  assert.deepEqual([...new Set(calls), ...Object.keys(intentionallyDisconnected)].sort(), names.sort());
  for (const event of ['stage_start','stage_fail','stage_complete'])
    assert.ok(file('game/flow/flow_main.gd').includes('log_event(&"' + event + '", _stage_fields())'));
  assert.match(api, /const ENABLED: bool = false/);
});

test('only the first visit exposes the offline slip', () => {
  assert.match(file('platform/play_log.gd'), /get\('visit'\) === 'first'/);
  for (const ui of ['ui/screens/results.gd','ui/screens/failure.gd','ui/pause/pause.gd']) {
    assert.match(file(ui), /if PlayLog\.first_visit:/);
    assert.match(file(ui), /first_receipt\.gd/);
  }
});
