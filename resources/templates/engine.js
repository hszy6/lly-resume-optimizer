/* All user-supplied text is escaped. Only the bundled layout files contain markup. */
(() => {
  'use strict';
  const root = document.getElementById('root');
  const fail = document.getElementById('failure');
  const D = JSON.parse(document.getElementById('resume-data').textContent);
  const requested = Number(root.dataset.pages);
  const M = D.meta;
  const sidebar = !!document.getElementById('sidebar');
  const labels = {summary:'个人概述', skills:'专业技能', work:'工作经历', projects:'项目经历',
    education:'教育背景', evaluation:'自我评价'};
  const order = [...new Set([...(D.sectionOrder || []), ...Object.keys(labels)])];
  const html = id => document.getElementById(id).innerHTML.trim();
  const headerTemplate = html('header'), entryTemplate = html('entry');
  const fill = (template, values) => template.replace(/\{\{(\w+)\}\}/g, (_, key) => values[key] || '');
  const esc = s => String(s ?? '').replaceAll('&','&amp;').replaceAll('<','&lt;')
    .replaceAll('>','&gt;').replaceAll('"','&quot;');
  const fmt = s => esc(s).replace(/\*\*(.+?)\*\*/g,'<b>$1</b>')
    .replace(/(\[(?:待核对|(?:请)?补充)[^\]]*\]|【(?:待核对|(?:请)?补充)[^】]*】)/g,'<mark>$1</mark>');
  // Keep short Chinese sentence endings together even when Chromium leaves a one-character line.
  const prose = s => fmt(s).replace(/([\u4e00-\u9fff]{4}[。！？；]?)$/u, '<span class="tail">$1</span>');
  const array = x => x == null || x === '' ? [] : Array.isArray(x) ? x : [x];
  const span = s => s ? '<span>' + fmt(s) + '</span>' : '';
  const item = x => typeof x === 'string' ? prose(x) : (x.title ?
    '<b class="key">' + fmt(x.title) + '<span class="sep">：</span></b>' : '') + prose(x.desc);
  function header() {
    const contacts = [
      M.phone && '电话：' + M.phone, M.email && '邮箱：' + M.email, M.location,
      ...array(M.links).map(x => typeof x === 'string' ? x : (x.label ? x.label + '：' : '') + x.value)
    ].filter(Boolean).map(span).join('');
    const photo = M.photo && /^data:image\/(png|jpeg|webp);base64,[a-z0-9+/=]+$/i.test(M.photo)
      ? '<img class="portrait" alt="" src="' + M.photo + '">' : '';
    return fill(headerTemplate, {
      name: '<h1>' + esc(M.name) + '</h1>', photo,
      role: M.role ? '<div class="role">' + esc(M.role) + '</div>' : '',
      info: '<div class="info">' + array(M.items).map(span).join('') + '</div>',
      contacts: '<div class="contacts">' + contacts + '</div>'
    });
  }
  function entry(e, parts, continued) {
    const date = e.date || [e.start, e.end].filter(Boolean).join(' – ');
    const index = array(D.projects).indexOf(e);
    const number = index >= 0 && !/^(?:[一二三四五六七八九十]+、|\d+[.、])/.test(e.title)
      ? ' data-number="' + String(index + 1).padStart(2, '0') + '"' : '';
    const title = '<h3' + number + '>' + fmt(e.title) + (continued ? '<span class="continued">（续）</span>' : '') + '</h3>';
    const body = parts.join('').replaceAll('</ul><ul>', '');
    return '<article>' + fill(entryTemplate, {title, body, role: continued ? '' : span(e.role),
      date: date && !continued ? '<time>' + fmt(date) + '</time>' : ''}) + '</article>';
  }
  function sectionRows(key) {
    const rows = [];
    for (const e of array(D[key])) {
      if (!['work','education','projects'].includes(key)) {
        const text = item(e);
        const part = key === 'summary' ? '<p>' + text + '</p>' : '<ul><li>' + text + '</li></ul>';
        rows.push({key, part});
        continue;
      }
      const stack = array(e.stack).map(fmt).join('、');
      const intro = (e.summary ? '<p>' + prose(e.summary) + '</p>' : '') +
        (stack ? '<div class="stack"><b>技术栈</b>　' + stack + '</div>' : '');
      const parts = array(e.bullets).map(x => '<ul><li>' + item(x) + '</li></ul>');
      if (!parts.length) parts.push('');
      parts[0] = intro + parts[0];
      if (e.result) parts[parts.length - 1] += '<div class="result"><b>项目成果</b>　' + prose(e.result) + '</div>';
      parts.forEach((part, index) => rows.push({key, entry:e, part, index}));
    }
    return rows;
  }
  const allRows = order.filter(k => Object.hasOwn(labels, k)).flatMap(sectionRows);
  function sections(rows) {
    let out = '';
    for (let i = 0; i < rows.length;) {
      const first = rows[i], key = first.key;
      const name = D.labels?.[key] || labels[key];
      out += '<section class="' + key + '"><h2><span>' + esc(name) + '</span></h2>';
      let content = '';
      while (i < rows.length && rows[i].key === key) {
        const row = rows[i++];
        if (!row.entry) { content += row.part; continue; }
        const parts = [row.part];
        while (rows[i]?.entry === row.entry) parts.push(rows[i++].part);
        content += entry(row.entry, parts, row.index > 0);
      }
      out += content.replaceAll('</ul><ul>', '') + '</section>';
    }
    return out;
  }
  function createPage(i) {
    const sheet = document.createElement('div');
    sheet.className = 'sheet';
    const id = [M.name, M.role].filter(Boolean).map(esc).join('　/　');
    const current = String(i + 1).padStart(2, '0');
    sheet.innerHTML = (sidebar ? '<aside><div class="flow"></div></aside>' : '') +
      '<main><div class="flow"></div></main><footer><span>' + id + '</span><b>' +
      current + '　/　</b></footer>';
    root.append(sheet);
    return sheet;
  }

function style(el, t, side) {
    el.style.setProperty('--size', ((side ? 11.3 : 11.65) + 4.5 * Math.min(1,t)) + 'px');
    el.style.setProperty('--leading', (1.32 + .34 * t).toFixed(3));
    el.style.setProperty('--gap', (.52 + .86 * t) + 'em');
    el.style.setProperty('--small', (.12 + .35 * t) + 'em');
  }

  // Measure a real page at reading size. reach[k] is the longest prefix that
  // fits on k sheets. Work backwards within these bounds to balance short tails.
  function column(sheet, selector, rows, headers) {
    const frame = sheet.querySelector(selector), flow = frame.firstElementChild;
    const side = selector === 'aside', limit = frame.getBoundingClientRect().height - 4;
    const markup = (start, end, first) => headers[first ? 0 : 1] + sections(rows.slice(start,end));
    function measure(t) {
      style(flow,t,side);
      function height(start, end, first = start === 0) {
        flow.innerHTML = markup(start,end,first);
        return flow.getBoundingClientRect().height;
      }
      const reach = [0];
      while (reach.at(-1) < rows.length) {
        const start = reach.at(-1);
        let lo = start, hi = rows.length;
        while (lo < hi) {
          const mid = Math.ceil((lo + hi) / 2);
          if (height(start,mid) <= limit) lo = mid; else hi = mid - 1;
        }
        if (lo === start) return null;
        reach.push(lo);
      }
      return {reach, height, t};
    }
    let plan = measure(.34);
    if (!plan || (requested && plan.reach.length - 1 > requested)) {
      plan = measure(0);
    } else if (!requested && plan.reach.length > 2) {
      // Avoid adding a page for a few lines when modest tightening suffices.
      const compact = measure(.20);
      if (compact && compact.reach.length < plan.reach.length) plan = compact;
    }
    if (!plan) throw Error('单条内容超过一页，请拆成多个完整要点或更换版式。');
    const {reach, height, t} = plan, minimum = reach.length - 1;
    function fill(sheets) {
      style(flow,t,side);
      const count = Math.min(sheets.length, rows.length);
      if (count < minimum) throw Error('指定页数放不下全部内容，请改用自动分页。');
      const cuts = Array(count + 1).fill(0);
      cuts[count] = rows.length;
      const running = height(0,0,false);
      for (let k = count; k > 1; k--) {
        const end = cuts[k];
        const target = (height(0,end) + (k - 1) * running) / k;
        let best = Infinity;
        for (let i = Math.min(reach[k-1] ?? end-1, end-1); i >= k-1; i--) {
          const h = height(i,end);
          if (h > limit) break;
          const penalty = rows[i].index > 0 ? .15 : rows[i].key === rows[i-1].key ? .02 : 0;
          const cost = Math.abs(target - h) / limit + penalty;
          if (cost < best) { best = cost; cuts[k-1] = i; }
          if (h > target + best * limit) break;
        }
        if (!cuts[k-1]) throw Error('无法按完整要点分页，请检查段落或调整页数。');
      }
      sheets.forEach((page,i) => {
        const el = page.querySelector(selector).firstElementChild;
        el.innerHTML = markup(cuts[i] ?? rows.length, cuts[i+1] ?? rows.length, i === 0);
        let lo = t, hi = 1.2;
        for (let n = 0; n < 10; n++) {
          const mid = (lo + hi) / 2;
          style(el,mid,side);
          if (el.getBoundingClientRect().height <= limit) lo = mid; else hi = mid;
        }
        style(el,lo,side);
        if (el.getBoundingClientRect().height > limit ||
            [...el.querySelectorAll('section')].some(s => s.scrollWidth > s.clientWidth + 1))
          throw Error('内容溢出，请检查长链接、单条内容或指定的页数。');
      });
    }
    return {minimum, fill};
  }
  function render() {
    const theme = D.theme || {};
    const swatches = [
      ['#354569','#98502f','#eef1fa'], ['#1f4e52','#176f66','#e7f4ef'],
      ['#503653','#8c4261','#f7edf3']
    ];
    ['primary','accent','tint'].forEach((k,i) => {
      const palette = Number(root.dataset.palette);
      const val = palette ? swatches[palette-1][i] : theme[k];
      if (val && /^#[a-f0-9]{6}$/i.test(val)) document.documentElement.style.setProperty('--'+k, val);
    });
    if (!allRows.length) throw Error('至少填写一项简历内容。');
const trial = createPage(0);
    const headers = [header(), '<div class="running"><b>' + esc(M.name) + '</b>' + span(M.role) + '</div>'];
    const plain = ['', ''];
    let main, side, pages;
    if (sidebar) {
      const sideRows = allRows.filter(row => ['skills','education','evaluation'].includes(row.key));
      const body = allRows.filter(row => !sideRows.includes(row));
      // A narrow column should never force an empty main page.
      if (body.length && body.length >= requested) {
        try { side = column(trial, 'aside', sideRows, headers); }
        catch { side = null; } // Retry long sidebar items in the wider column.
        if (side && side.minimum <= (requested || body.length)) {
          main = column(trial, 'main', body, plain);
          pages = requested || Math.max(main.minimum, side.minimum);
        }
      }
      if (!main) side = column(trial, 'aside', [], headers);
    }
    if (!main) {
      main = column(trial, 'main', allRows, sidebar ? plain : headers);
      pages = requested || main.minimum;
    }
    if (pages > allRows.length) throw Error('条目不足以分成指定页数，请改用自动分页。');
    const sheets = Array.from({length:pages}, (_,i) => i ? createPage(i) : trial);
    for (const sheet of sheets) sheet.querySelector('footer b').append(String(pages).padStart(2,'0'));
    main.fill(sheets);
    if (side) side.fill(sheets);
    for (const sheet of sheets) {
      const footer = sheet.querySelector('footer');
      if (footer.getBoundingClientRect().top <= sheet.querySelector('main').getBoundingClientRect().bottom ||
          sheet.scrollWidth > sheet.clientWidth + 1) throw Error('页脚或行宽超出安全区域。');
    }
    fail.remove();
    root.dataset.readyPages = String(pages);
  }
  try { render(); } catch (error) {
    root.replaceChildren();
    fail.firstElementChild.textContent = error.message;
  }
})();
