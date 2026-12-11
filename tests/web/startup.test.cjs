const { test } = require('node:test');
const assert = require('node:assert/strict');
const { readFileSync } = require('node:fs');
const { join } = require('node:path');
const { runInNewContext } = require('node:vm');

const html = readFileSync(join(__dirname, '../../export/web/shell.html'), 'utf8');
const script = html.match(/<script>([\s\S]+?)<\/script>/)[1].replace('$GODOT_CONFIG', '{}');
const offline = new TypeError('Failed to fetch');

async function visit(options = {}) {
  const values = options.values || new Map();
  const controls = Object.fromEntries(['stage', 'canvas', 'cover', 'status', 'progress', 'retry'].map(id =>
    [id, { hidden: id === 'retry', getBoundingClientRect: () => ({ width: 360 }), focus() {} }]));
  const events = {};
  const timers = [];
  const page = { reloads: 0, controls, values, events, timers };
  class Engine {
    static getMissingFeatures() { return options.missing || []; }
    async startGame(config) {
      page.persistentPaths = config.persistentPaths && Array.from(config.persistentPaths);
      page.exit = config.onExit;
      page.args = Array.from(config.args);
      if (options.start) await options.start(page);
    }
  }
  runInNewContext(script, {
    document: { getElementById: id => controls[id] }, URLSearchParams, Engine,
    ResizeObserver: class { observe() {} }, devicePixelRatio: 1,
    location: { pathname: '/play/', search: options.search || '', assign: path => { page.destination = path; }, reload: () => page.reloads++ },
    navigator: { onLine: options.online !== false },
    sessionStorage: {
      getItem: key => values.get(key),
      setItem(key, value) {
        if (options.denyStorage) throw new Error('Storage disabled');
        values.set(key, value);
      },
      removeItem: key => values.delete(key),
    },
    window: { addEventListener: (name, handler) => { events[name] = handler; },
      checkGameFiles: async () => { throw offline; } },
    console: { error() {}, warn() {} }, setTimeout: f => timers.push(f),
  });
  await new Promise(setImmediate);
  timers.forEach(f => f());
  return page;
}

const failFetch = async () => { throw offline; };

test('a startup fetch rejection reopens once, then offers manual retry on persistent failure', async () => {
  const first = await visit({ start: failFetch });
  assert.equal(first.reloads, 1);
  assert.equal(first.controls.retry.hidden, true);
  const second = await visit({ start: failFetch, values: first.values });
  assert.equal(second.reloads, 0);
  assert.equal(second.controls.retry.hidden, false);
});

test('successful startup clears the retry and keeps the running game and its exit screen visible', async () => {
  const failed = await visit({ start: failFetch });
  const game = await visit({ values: failed.values, start: async page => {
    page.events.unhandledrejection({ reason: offline });
  } });
  assert.equal(game.reloads, 0);
  assert.equal(game.values.size, 0);
  assert.equal(game.controls.cover.hidden, true);
  game.events.error({ error: offline });
  game.exit(0);
  assert.equal(game.controls.cover.hidden, false);
  assert.equal(game.controls.status.textContent, '已離開遊戲。');
  assert.equal(game.reloads, 0);
});

test('offline, denied storage, missing graphics, diagnostics and non-network errors offer manual controls', async () => {
  for (const opts of [{ online: false }, { denyStorage: true }, { missing: ['WebGL 2'] },
    { search: '?check=1' }, { start: async () => { throw new Error('Invalid game data'); } }]) {
    const result = await visit({ start: failFetch, ...opts });
    assert.equal(result.reloads, 0);
    assert.equal(result.controls.retry.hidden, false);
  }
});

test('an exit during startup cancels a scheduled reload and keeps its status', async () => {
  const page = await visit({ start: async current => {
    current.events.error({ error: offline });
    current.exit(1);
  } });
  assert.equal(page.reloads, 0);
  assert.match(page.controls.status.textContent, /遊戲中斷/);
});

test('each camp game starts an isolated visit with a fixed activity argument', async () => {
  for (const game of ['scroll', 'wake', 'fish', 'unknown', 'constructor']) {
    const route = '?visit=pastime&game=' + game;
    const chosen = ['scroll', 'wake', 'fish'].includes(game) ? game : 'scroll';
    assert.deepEqual((await visit({ search: route })).args, ['res://game/camp/pastime_visit.tscn', '--', chosen]);
  }
  const unsupported = await visit({ search: '?visit=pastime&game=fish', missing: ['WebGL 2'] });
  unsupported.controls.retry.onclick();
  assert.equal(unsupported.destination, 'camp/#pastimes');
});

test('seasonal fishing opens the requested shore and ignores invalid chapter values', async () => {
  for (const chapter of ['4', '5', '6']) {
    const visitGame = await visit({ search: '?visit=pastime&game=fish&chapter=' + chapter });
    assert.deepEqual(visitGame.args, ['res://game/camp/pastime_visit.tscn', '--', 'fish', chapter]);
  }
  for (const chapter of ['1', '7', 'autumn']) {
    const visitGame = await visit({ search: '?visit=pastime&game=fish&chapter=' + chapter });
    assert.deepEqual(visitGame.args, ['res://game/camp/pastime_visit.tscn', '--', 'fish']);
  }
  const other = await visit({ search: '?visit=pastime&game=scroll&chapter=6' });
  assert.deepEqual(other.args, ['res://game/camp/pastime_visit.tscn', '--', 'scroll']);
});

test('training opens its own visit and offers the matching illustrated fallback', async () => {
  const training = await visit({ search: '?visit=training' });
  assert.deepEqual(training.args, ['res://game/camp/pastime_visit.tscn', '--', 'training']);
  training.exit(0);
  assert.match(training.controls.status.textContent, /訓練短訪/);
  const fallback = await visit({ search: '?visit=training', missing: ['WebGL 2'] });
  fallback.controls.retry.onclick();
  assert.equal(fallback.destination, 'camp/#training');
});

test('the fixed camp visit returns to the ordinary adventure on a clean exit', async () => {
  const camp = await visit({ search: '?visit=camp' });
  assert.deepEqual(camp.args, ['res://game/camp/fireside_visit.tscn']);
  camp.exit(0);
  assert.equal(camp.controls.status.textContent, '營火探訪已結束。');
  assert.equal(camp.controls.retry.textContent, '開始冒險');
  camp.controls.retry.onclick();
  assert.equal(camp.destination, '/play/');
  for (const search of ['', '?visit=res://tests/test_runner.tscn', '?visit=other']) {
    assert.deepEqual((await visit({ search })).args, []);
  }
  assert.equal((await visit({ search: '?check=1&visit=camp' })).args, undefined);
  const unsupported = await visit({ search: '?visit=camp', missing: ['WebGL 2'] });
  assert.equal(unsupported.controls.retry.textContent, '看營地實拍');
  unsupported.controls.retry.onclick();
  assert.equal(unsupported.destination, 'camp/');
  const interrupted = await visit({ search: '?visit=camp' });
  interrupted.exit(1);
  assert.match(interrupted.controls.status.textContent, /遊戲中斷/);
});

test('the fixed journal opens read-only and offers all chapters without WebGL', async () => {
  const journal = await visit({ search: '?visit=journal' });
  assert.deepEqual(journal.args, ['res://ui/illustrated/chapter_journal.tscn']);
  journal.exit(0);
  assert.equal(journal.controls.status.textContent, '已收起旅途圖鑑。');
  journal.controls.retry.onclick();
  assert.equal(journal.destination, '/play/');
  const fallback = await visit({ search: '?visit=journal', missing: ['WebGL 2'] });
  assert.equal(fallback.controls.retry.textContent, '翻閱六章圖鑑');
  fallback.controls.retry.onclick();
  assert.equal(fallback.destination, 'chapters/');
  assert.equal((await visit({ search: '?check=1&visit=journal' })).args, undefined);
  assert.deepEqual((await visit({ search: '?visit=constructor' })).args, []);
});

test('wheat field practice opens a permitted class and the illustrated fallback', async () => {
  for (const role of ['knight', 'mage', 'archer', 'constructor', 'res://elsewhere']) {
    const view = await visit({ search: '?visit=field&role=' + role });
    const expected = ['mage', 'archer'].includes(role) ? role : 'knight';
    assert.deepEqual(view.args, ['res://game/flow/field_visit.tscn', '--', expected]);
  }
  const fallback = await visit({ search: '?visit=field&role=archer', missing: ['WebGL 2'] });
  fallback.controls.retry.onclick();
  assert.equal(fallback.destination, 'fieldbook/');
  assert.deepEqual((await visit({ search: '?role=mage' })).args, []);
});

test('bridge opens the first chapter boss with its isolated knight save', async () => {
  const run = await visit({ search: '?visit=bridge&role=mage' });
  assert.deepEqual(run.args, ['res://game/flow/field_visit.tscn', '--', 'knight', 'bridge']);
});

test('forest and tide visits open their own campaign room with the selected class', async () => {
  for (const destination of ['lantern', 'tides']) {
    const run = await visit({ search: '?visit=' + destination + '&role=mage' });
    assert.deepEqual(run.args, ['res://game/flow/field_visit.tscn', '--', 'mage', destination]);
    assert.deepEqual(run.persistentPaths, []);
  }
});

test('later boss visits isolate storage and select one of four chapter finales', async () => {
  for (const chapter of ['3', '4', '5', '6', '', '2', 'constructor']) {
    const view = await visit({ search: '?visit=boss&chapter=' + chapter + '&role=archer' });
    assert.deepEqual(view.args, ['res://game/flow/field_visit.tscn', '--', 'archer', 'boss',
      ['3', '4', '5', '6'].includes(chapter) ? chapter : '3']);
    assert.deepEqual(view.persistentPaths, []);
  }
});

test('boss visits return an unsupported browser to the selected finale in the journal', async () => {
  const view = await visit({ search: '?visit=boss&chapter=5', missing: ['WebGL 2'] });
  view.controls.retry.onclick();
  assert.equal(view.destination, 'chapters/?chapter=5&room=6');
});

test('chapel opens the isolated second chapter boss with the chosen role', async () => {
  const run = await visit({ search: '?visit=chapel&role=archer' });
  assert.deepEqual(run.args, ['res://game/flow/field_visit.tscn', '--', 'archer', 'chapel']);
  const unsupported = await visit({ search: '?visit=chapel', missing: ['WebGL 2'] });
  unsupported.controls.retry.onclick();
  assert.equal(unsupported.destination, './');
});

test('trial uses the isolated game scene and sends unsupported devices back to the trial gallery', async () => {
  for (const role of ['knight', 'mage', 'archer']) {
    const run = await visit({ search: '?visit=trial&role=' + role });
    assert.deepEqual(run.args, ['res://game/flow/field_visit.tscn', '--', role, 'trial']);
  }
  const failed = await visit({ search: '?visit=trial', missing: ['WebGL 2'] });
  failed.controls.retry.onclick();
  assert.equal(failed.destination, 'trials/');
});

test('shop is a fixed isolated mock visit and cannot inject an arbitrary scene', async () => {
  const shop = await visit({ search: '?visit=shop' });
  assert.deepEqual(shop.args, ['res://game/flow/shop_visit.tscn']);
  assert.equal((await visit({ search: '?check=1&visit=shop' })).args, undefined);
  assert.deepEqual((await visit({ search: '?visit=shop/../../tests/test_runner.tscn' })).args, []);
  const unsupported = await visit({ search: '?visit=shop', missing: ['WebGL 2'] });
  assert.match(unsupported.controls.status.textContent, /WebGL 2/);
  assert.equal(unsupported.args, undefined);
});

test('first-session study starts the ordinary title on a volatile filesystem', async () => {
  const blind = await visit({ search: '?visit=first&role=archer' });
  assert.deepEqual(blind.args, []);
  assert.deepEqual(blind.persistentPaths, []);
  assert.equal((await visit()).persistentPaths, undefined);
  assert.equal((await visit({ search: '?visit=bridge' })).persistentPaths, undefined);
});


test('recruitment visit opens the story reward with an isolated save', async () => {
  const view = await visit({ search: '?visit=recruit' });
  assert.deepEqual(view.args, ['res://game/flow/field_visit.tscn', '--', 'knight', 'recruit']);
  assert.deepEqual(view.persistentPaths, []);
});
