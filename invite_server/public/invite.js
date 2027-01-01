// Отмечает на дереве пригласившего, что ссылку открыли и что нажали кнопку
// магазина. Имени, телефона и адреса не узнаёт. Если отметить не вышло,
// страница работает как обычно.
(() => {
  const agent = navigator.userAgent;
  // iPad представляется компьютером Mac, но у Mac нет сенсорного экрана.
  const isApple = /iPhone|iPad|iPod/.test(agent)
    || (/Macintosh/.test(agent) && navigator.maxTouchPoints > 1);
  if (isApple) document.documentElement.classList.add('ios');
  else if (/Android/.test(agent)) document.documentElement.classList.add('android');

  // На компьютере разработчика страница работает с пробной базой.
  const isLocal = ['localhost', '127.0.0.1'].includes(location.hostname);
  const PROJECT = isLocal ? 'demo-umra' : 'umra-guide-8ba28';
  const DOCS = `projects/${PROJECT}/databases/(default)/documents`;
  const API = isLocal ? 'http://127.0.0.1:8080/v1/' : 'https://firestore.googleapis.com/v1/';

  // Программа, а не человек.
  if (navigator.webdriver) return;

  const inviter = location.pathname.match(/^\/i\/([A-Za-z0-9]{12})\/?$/)?.[1];
  if (!inviter) return;

  // Для проверки на компьютере: каждый ?friend=… — как будто другой телефон.
  const friend = (isLocal && new URLSearchParams(location.search).get('friend')) || '';
  const memory = `invite:${inviter}:${friend}`;
  // Кто только открыл ссылку, того база через 30 дней забывает, и страница
  // тоже: вернувшийся позже считается заново. После кнопки магазина срока нет.
  const LIFE = 30 * 86400e3;
  const remembered = () => {
    try {
      const [code, openedAt] = (localStorage.getItem(memory) ?? '').split(' ');
      return code && !(Date.now() - openedAt >= LIFE) ? code : null;
    } catch { return null; }
  };
  const remember = (...parts) => {
    try { localStorage.setItem(memory, parts.join(' ')); } catch { /* частный режим */ }
  };

  function newCode() {
    const letters = 'ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz23456789';
    let code = '';
    while (code.length < 12) {
      const [byte] = crypto.getRandomValues(new Uint8Array(1));
      // Лишние значения пропускаем, чтобы буквы выпадали одинаково часто.
      if (byte < 256 - (256 % letters.length)) code += letters[byte % letters.length];
    }
    return code;
  }

  async function request(action, body) {
    const response = await fetch(`${API}${DOCS}:${action}`, {
      method: 'POST',
      // Обычный текст: так браузер не делает лишний запрос перед отправкой.
      headers: { 'Content-Type': 'text/plain' },
      keepalive: true,
      signal: AbortSignal.timeout(8000),
      body: JSON.stringify(body),
    });
    if (!response.ok) throw new Error(`${response.status}`);
    return response.json();
  }

  const now = (...fields) =>
    fields.map((fieldPath) => ({ fieldPath, setToServerValue: 'REQUEST_TIME' }));

  /** Пределы новых людей по одной ссылке, те же, что в правилах базы. */
  const LIMITS = [
    { start: 'hourStart', count: 'hourCount', length: 3600e3, most: 60 },
    { start: 'dayStart', count: 'dayCount', length: 86400e3, most: 200 },
  ];

  /** Счётчик ссылки с ещё одним человеком; null — предел достигнут. */
  function counted(limits, time, code) {
    const fields = { last: { stringValue: code } };
    const renewed = [];
    for (const { start, count, length, most } of LIMITS) {
      const since = limits?.fields[start].timestampValue;
      if (!since || Date.parse(time) - Date.parse(since) >= length) {
        renewed.push(start);
        fields[count] = { integerValue: '1' };
        continue;
      }
      const next = Number(limits.fields[count].integerValue) + 1;
      if (next > most) return null;
      fields[start] = { timestampValue: since };
      fields[count] = { integerValue: `${next}` };
    }
    return {
      update: { name: `${DOCS}/limits/${inviter}`, fields },
      updateTransforms: now(...renewed),
    };
  }

  async function tryOpen() {
    const [invites, limits] = [`${DOCS}/invites/${inviter}`, `${DOCS}/limits/${inviter}`];
    const rows = await request('batchGet', { documents: [invites, limits] });
    const found = (name) => rows.find((row) => row.found?.name === name)?.found;
    const from = found(invites)?.fields;
    if (!from?.owner.stringValue) return null;
    const code = newCode();
    const count = counted(found(limits), rows[0].readTime, code);
    if (!count) return null;
    // Цепочка не длиннее 30 человек, см. правила базы.
    const viewers = (from.viewers.arrayValue.values ?? []).slice(-29);
    await request('commit', {
      writes: [{
        update: {
          name: `${DOCS}/invites/${code}`,
          fields: {
            parent: { stringValue: inviter },
            viewers: { arrayValue: { values: [...viewers, from.owner] } },
            owner: { nullValue: null },
            installedAt: { nullValue: null },
          },
        },
        updateTransforms: now('openedAt', 'changedAt'),
        currentDocument: { exists: false },
      }, count],
    });
    return code;
  }

  const pause = (ms) => new Promise((resolve) => setTimeout(resolve, ms));

  /** Отмечает, что ссылку открыли. Второй раз с того же телефона — не новый человек. */
  async function open() {
    const known = remembered();
    if (known) return known;
    for (let attempt = 1; ; attempt++) {
      try {
        const code = await tryOpen();
        if (!code) throw new Error('ссылка не засчитывается');
        remember(code, Date.now());
        return code;
      } catch (error) {
        // 403 и 409: кто-то открыл ту же ссылку в тот же миг, пробуем ещё.
        if (!/^4(03|09)$/.test(error.message) || attempt === 8) throw error;
        await pause(Math.random() * 300 * attempt);
      }
    }
  }

  const install = (code) => request('commit', {
    writes: [{
      update: { name: `${DOCS}/invites/${code}` },
      updateMask: { fieldPaths: [] },
      updateTransforms: now('installedAt', 'changedAt'),
      currentDocument: { exists: true },
    }],
  });

  // Браузер может загрузить страницу заранее, пока человек её не видит.
  const seen = new Promise((resolve) => {
    const check = () => document.visibilityState === 'visible' && resolve();
    check();
    document.addEventListener('visibilitychange', check);
  });
  const visit = seen.then(open);
  visit.then(
    () => document.documentElement.classList.add('invited'),
    (error) => console.warn('Приглашение не отмечено:', error.message),
  );

  // Google Play передаст это приложению после установки, см. PlayInvitation.
  visit.then((code) => {
    for (const button of document.querySelectorAll('.play')) {
      button.href += `&referrer=invite-${code}`;
    }
  }, () => { /* уже сообщили выше */ });

  /**
   * App Store не передаёт приложению, по какой ссылке пришёл человек. Поэтому
   * на iPhone копируем приглашение: приложение попросит вставить его, если
   * человек сам захочет поделиться. Safari разрешает копировать только прямо
   * во время нажатия, поэтому ждать здесь нельзя.
   */
  function copyInvitation() {
    if (!isApple || !navigator.clipboard) return;
    const text = visit.then((code) =>
      new Blob([`${location.origin}/i/${code}`], { type: 'text/plain' }));
    navigator.clipboard.write([new ClipboardItem({ 'text/plain': text })])
      .catch((error) => console.warn('Приглашение не скопировано:', error.message));
  }

  for (const button of document.querySelectorAll('[data-store]')) {
    button.addEventListener('click', async (event) => {
      event.preventDefault();
      copyInvitation();
      const marked = visit
        .then(async (code) => {
          // 403: отмечено в прошлый раз.
          await install(code).catch((error) => { if (error.message !== '403') throw error; });
          remember(code);
        })
        .catch(() => { /* уже отмечено или нет связи: в магазин всё равно пускаем */ });
      // Магазин важнее отметки: дольше секунды человека не держим.
      await Promise.race([marked, pause(1000)]);
      location.href = button.href;
    });
  }
})();
