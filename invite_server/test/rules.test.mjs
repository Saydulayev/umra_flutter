// Правила базы. Запуск: сначала ./start.sh, затем node --test
import { test, before } from 'node:test';
import assert from 'node:assert/strict';

const DOCS = 'projects/demo-umra/databases/(default)/documents';
const DB = `http://127.0.0.1:8080/v1/${DOCS}`;
const AUTH = 'http://127.0.0.1:9099/identitytoolkit.googleapis.com/v1';

const newCode = () =>
  Array.from({ length: 12 }, () => 'abcdefghijkmnpqrstuvwxyz23456789'[Math.floor(Math.random() * 32)]).join('');

async function call(url, body, token) {
  const response = await fetch(url, {
    method: body ? 'POST' : 'GET',
    headers: { 'Content-Type': 'application/json', ...(token && { Authorization: `Bearer ${token}` }) },
    body: body && JSON.stringify(body),
  });
  return { status: response.status, json: await response.json() };
}

async function signIn() {
  const { json } = await call(`${AUTH}/accounts:signUp?key=local`, { returnSecureToken: true });
  return { uid: json.localId, token: json.idToken };
}

const text = (v) => (v == null ? { nullValue: null } : { stringValue: v });
const list = (v) => ({ arrayValue: { values: v.map(text) } });

const change = (path, fields, { now, exists, mask }) => ({
  update: { name: `${DOCS}/${path}`, fields },
  updateTransforms: now.map((fieldPath) => ({ fieldPath, setToServerValue: 'REQUEST_TIME' })),
  ...(exists !== undefined && { currentDocument: { exists } }),
  ...(mask && { updateMask: { fieldPaths: mask } }),
});
const commit = async (writes, token) => (await call(`${DB}:commit`, { writes }, token)).status;

/** Пишет запись; поля из [now] получают время сервера. */
const write = (code, fields, { token, ...rest }) =>
  commit([change(`invites/${code}`, fields, rest)], token);

const start = (code, me, extra = {}) =>
  write(code, { parent: text(null), viewers: list([]), owner: text(me.uid), ...extra },
    { now: ['openedAt', 'installedAt', 'changedAt'], token: me.token, exists: false });

const guest = (code, parent, viewers, extra = {}) =>
  change(`invites/${code}`, { parent: text(parent), viewers: list(viewers), owner: text(null), installedAt: text(null), ...extra },
    { now: ['openedAt', 'changedAt'], exists: false });

/** Отметка в счётчике ссылки: ещё [add] человек. */
async function tally(code, parent, add = 1) {
  const { json } = await call(`${DB}/limits/${parent}`);
  const old = json.fields;
  const now = [], fields = { last: text(code) };
  for (const [start, count, length] of [['hourStart', 'hourCount', 3600e3], ['dayStart', 'dayCount', 86400e3]]) {
    const isNew = !old || Date.now() - Date.parse(old[start].timestampValue) >= length;
    if (isNew) now.push(start); else fields[start] = old[start];
    fields[count] = { integerValue: `${isNew ? 1 : Number(old[count].integerValue) + add}` };
  }
  return change(`limits/${parent}`, fields, { now });
}

const open = async (code, parent, viewers, extra) =>
  commit([guest(code, parent, viewers, extra), await tally(code, parent)]);

/** Ставит счётчик ссылки в обход правил: hours часов назад, count человек. */
const setTally = async (parent, { hours, hour, day }) => {
  const at = { timestampValue: new Date(Date.now() - hours * 3600e3).toISOString() };
  assert.equal(await commit([change(`limits/${parent}`, {
    last: text('x'), hourStart: at, dayStart: at,
    hourCount: { integerValue: `${hour}` }, dayCount: { integerValue: `${day}` },
  }, { now: [] })], 'owner'), 200);
};
const newLink = async () => {
  const person = await signIn(), code = newCode();
  assert.equal(await start(code, person), 200);
  return { code, viewers: [person.uid] };
};
const install = (code) =>
  write(code, {}, { now: ['installedAt', 'changedAt'], exists: true, mask: [] });
const claim = (code, me, now = ['installedAt', 'changedAt']) =>
  write(code, { owner: text(me.uid) }, { now, token: me.token, exists: true, mask: ['owner'] });
const find = async (uid, token) => {
  const { status, json } = await call(`${DB}:runQuery`, {
    structuredQuery: {
      from: [{ collectionId: 'invites' }],
      ...(uid && { where: { fieldFilter: { field: { fieldPath: 'viewers' }, op: 'ARRAY_CONTAINS', value: text(uid) } } }),
    },
  }, token);
  return { status, codes: Array.isArray(json) ? json.filter((r) => r.document).map((r) => r.document.name.split('/').pop()) : [] };
};

let me, friend, stranger;
const root = newCode();
before(async () => {
  [me, friend, stranger] = await Promise.all([signIn(), signIn(), signIn()]);
  assert.equal(await start(root, me), 200);
});

test('ссылку открыли, потом нажали кнопку магазина', async () => {
  const code = newCode();
  assert.equal(await open(code, root, [me.uid]), 200);
  assert.equal(await install(code), 200);
  assert.equal(await install(code), 403, 'второй раз не засчитываем');
  assert.ok((await find(me.uid, me.token)).codes.includes(code));
});

test('друг делится дальше, и его люди видны обоим', async () => {
  const code = newCode(), next = newCode();
  await open(code, root, [me.uid]);
  assert.equal(await open(next, code, [me.uid]), 403, 'друг ещё не делился');
  assert.equal(await claim(code, friend), 200);
  assert.equal(await claim(code, stranger), 403, 'чужую запись не забрать');
  assert.equal(await open(next, code, [me.uid, friend.uid]), 200);
  assert.ok((await find(me.uid, me.token)).codes.includes(next));
  assert.deepEqual((await find(friend.uid, friend.token)).codes, [next]);
});

test('свою же ссылку не засчитать себе', async () => {
  const code = newCode();
  await open(code, root, [me.uid]);
  assert.equal(await claim(code, me), 403);
});

test('когда забирают запись, дата установки не меняется', async () => {
  const code = newCode();
  await open(code, root, [me.uid]);
  await install(code);
  assert.equal(await claim(code, friend), 403);
  assert.equal(await claim(code, friend, ['changedAt']), 200);
});

test('подделки не проходят', async () => {
  assert.equal(await open(newCode(), newCode(), [me.uid]), 403, 'нет такой ссылки');
  assert.equal(await open(newCode(), root, [stranger.uid]), 403, 'чужое дерево');
  assert.equal(await open(newCode(), root, []), 403);
  assert.equal(await open('short', root, [me.uid]), 403);
  assert.equal(await open(newCode(), root, [me.uid], { name: text('Ахмад') }), 403, 'лишнее поле');
  assert.equal(await start(newCode(), { uid: me.uid, token: stranger.token }), 403);
  assert.equal(await start(newCode(), { uid: me.uid }), 403, 'без входа');
});

test('чужие деревья не посмотреть', async () => {
  assert.equal((await find(me.uid, stranger.token)).status, 403);
  assert.equal((await find(me.uid)).status, 403);
  assert.equal((await find(null, me.token)).status, 403);
});

test('длинная цепочка не обрывается', async () => {
  let parent = root, viewers = [me.uid];
  for (let i = 0; i < 32; i++) {
    const person = await signIn();
    const code = newCode();
    assert.equal(await open(code, parent, viewers), 200, `шаг ${i}`);
    assert.equal(await claim(code, person), 200, `шаг ${i}`);
    parent = code;
    viewers = [...viewers.slice(viewers.length < 30 ? 0 : 1), person.uid];
  }
  assert.equal(viewers.length, 30);
});

test('накрутка: за час по ссылке приходит не больше 60 человек', async () => {
  const { code, viewers } = await newLink();
  for (let i = 0; i < 60; i++) assert.equal(await open(newCode(), code, viewers), 200, `${i + 1}`);
  assert.equal(await open(newCode(), code, viewers), 403);
  await setTally(code, { hours: 1.01, hour: 60, day: 60 });
  assert.equal(await open(newCode(), code, viewers), 200, 'через час снова можно');
});

test('накрутка: за сутки по ссылке приходит не больше 200 человек', async () => {
  const { code, viewers } = await newLink();
  await setTally(code, { hours: 23, hour: 5, day: 200 });
  assert.equal(await open(newCode(), code, viewers), 403);
  await setTally(code, { hours: 24.01, hour: 5, day: 200 });
  assert.equal(await open(newCode(), code, viewers), 200, 'через сутки снова можно');
});

test('накрутка: счётчик не обойти', async () => {
  const { code, viewers } = await newLink();
  const other = await newLink();
  await open(newCode(), code, viewers);
  const a = newCode(), b = newCode();
  assert.equal(await commit([guest(a, code, viewers)]), 403, 'без отметки');
  assert.equal(await commit([guest(a, code, viewers), guest(b, code, viewers), await tally(a, code)]), 403, 'двое за одну отметку');
  assert.equal(await commit([guest(a, code, viewers), await tally(a, code, 0)]), 403, 'счётчик стоит');
  assert.equal(await commit([guest(a, code, viewers), await tally(a, code, -1)]), 403, 'счётчик назад');
  assert.equal(await commit([guest(a, code, viewers), await tally(a, other.code)]), 403, 'отметка у чужой ссылки');
  assert.equal(await commit([await tally(a, code)]), 403, 'отметка без человека');
  assert.equal(await commit([change(`limits/${code}`, {}, { now: ['hourStart'], mask: [] })]), 403, 'сброс времени');
  assert.equal((await call(`${DB}/limits`)).status, 403, 'список счётчиков');
  assert.equal(await open(a, code, viewers), 200);
});

const remove = (path) => ({ delete: `${DOCS}/${path}` });
const leave = (code, uid) => ({
  update: { name: `${DOCS}/invites/${code}` },
  updateMask: { fieldPaths: [] },
  updateTransforms: [{ fieldPath: 'viewers', removeAllFromArray: { values: [text(uid)] } }],
  currentDocument: { exists: true },
});

test('своё дерево можно удалить целиком', async () => {
  const code = newCode(), mine = newCode(), next = newCode();
  const person = await signIn(), child = await signIn();
  await open(code, root, [me.uid]);
  await claim(code, person);
  await open(mine, code, [me.uid, person.uid]);
  await claim(mine, child);

  assert.equal(await commit([remove(`invites/${code}`), remove(`limits/${code}`)], person.token), 200);
  assert.equal(await open(newCode(), code, [me.uid, person.uid]), 403, 'ссылка больше не считает');
  assert.equal(await commit([leave(mine, person.uid)], person.token), 200);
  assert.deepEqual((await find(person.uid, person.token)).codes, []);

  // Дерево друга и дерево пригласившего растут дальше, уже без этого человека.
  assert.equal(await open(next, mine, [me.uid, person.uid, child.uid]), 403);
  assert.equal(await open(next, mine, [me.uid, child.uid]), 200);
  assert.ok((await find(me.uid, me.token)).codes.includes(next));
  assert.deepEqual((await find(child.uid, child.token)).codes, [next]);
});

test('чужое не удалить', async () => {
  const { code, viewers } = await newLink();
  const guestCode = newCode();
  await open(guestCode, code, viewers);
  assert.equal(await commit([remove(`invites/${code}`)], stranger.token), 403);
  assert.equal(await commit([remove(`invites/${code}`)]), 403, 'без входа');
  assert.equal(await commit([remove(`invites/${guestCode}`)], stranger.token), 403, 'почку');
  assert.equal(await commit([remove(`limits/${code}`)], stranger.token), 403);
  assert.equal(await commit([leave(guestCode, viewers[0])], stranger.token), 403, 'чужой вход');
  assert.equal(await commit([leave(guestCode, stranger.uid)], stranger.token), 403, 'не на своём дереве');
});

/** Переносит открытие ссылки в прошлое в обход правил. */
const age = async (code, days) => assert.equal(await commit([change(`invites/${code}`, {
  openedAt: { timestampValue: new Date(Date.now() - days * 86400e3).toISOString() },
}, { now: [], mask: ['openedAt'] })], 'owner'), 200);

test('кто только открыл ссылку, стирается через 30 дней', async () => {
  const person = await signIn();
  const [friendCode, fresh, past, installed, claimed] = Array.from({ length: 5 }, newCode);
  const viewers = [me.uid, person.uid];
  await open(friendCode, root, [me.uid]);
  await claim(friendCode, person);
  for (const code of [fresh, past, installed, claimed]) {
    assert.equal(await open(code, friendCode, viewers), 200);
  }
  await install(installed);
  await claim(claimed, friend);
  await age(fresh, 29.9);
  for (const code of [past, installed, claimed]) await age(code, 30.1);

  const erase = (code, token) => commit([remove(`invites/${code}`)], token);
  assert.equal(await erase(fresh, me.token), 403, 'срок не вышел');
  assert.equal(await erase(installed, me.token), 403, 'скачал');
  assert.equal(await erase(claimed, me.token), 403, 'сам делится');
  assert.equal(await erase(past), 403, 'без входа');
  assert.equal(await erase(past, stranger.token), 403, 'чужое дерево');

  // Тот же запрос, что в InviteService.
  const { json } = await call(`${DB}:runQuery`, { structuredQuery: {
    select: { fields: [{ fieldPath: '__name__' }] },
    from: [{ collectionId: 'invites' }],
    where: { compositeFilter: { op: 'AND', filters: [
      { fieldFilter: { field: { fieldPath: 'viewers' }, op: 'ARRAY_CONTAINS', value: text(person.uid) } },
      { unaryFilter: { field: { fieldPath: 'installedAt' }, op: 'IS_NULL' } },
      { fieldFilter: { field: { fieldPath: 'openedAt' }, op: 'LESS_THAN', value: { timestampValue: new Date(Date.now() - 30 * 86400e3).toISOString() } } },
    ] } },
    limit: 300,
  } }, person.token);
  assert.deepEqual(json.map((row) => row.document?.name.split('/').pop()), [past]);
  assert.equal(await erase(past, me.token), 200, 'стирает любой, на чьём дереве он рос');
});

test('уходя, человек стирает тех, кого больше никто не увидит', async () => {
  const { code, viewers } = await newLink();
  const guestCode = newCode();
  await open(guestCode, code, viewers);
  assert.equal(await commit([remove(`invites/${guestCode}`)], stranger.token), 403);
  const person = await signIn();
  const [mine, bud, leaf, sharing] = Array.from({ length: 4 }, newCode);
  await start(mine, person);
  await open(bud, mine, [person.uid]);
  await open(leaf, mine, [person.uid]);
  await install(leaf);
  await open(sharing, mine, [person.uid]);
  await claim(sharing, await signIn());
  assert.equal(await commit([remove(`invites/${leaf}`)], stranger.token), 403, 'чужое дерево');
  assert.equal(await commit([remove(`invites/${sharing}`)], person.token), 403, 'сам делится');
  assert.equal(await commit([remove(`invites/${bud}`), remove(`invites/${leaf}`)], person.token), 200);
});

test('накрутка: счётчик не сбросить отдельно от ссылки', async () => {
  const person = await signIn(), code = newCode();
  await start(code, person);
  await open(newCode(), code, [person.uid]);
  assert.equal(await commit([remove(`limits/${code}`)], person.token), 403);
  assert.equal(await commit([remove(`limits/${code}`), remove(`invites/${code}`)], person.token), 200);
});
