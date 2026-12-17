/* All user-supplied text is escaped. Only the bundled layout files contain markup. */
(() => {
  'use strict';
  const root = document.getElementById('root');
  const fail = document.getElementById('failure');
  const D = JSON.parse(document.getElementById('resume-data').textContent);
  const pages = Number(root.dataset.pages);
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
      current + '　/　0' + pages + '</b></footer>';
    root.append(sheet);
    return sheet;
  }

  // Measure each column against its actual printable rectangle. Keep whole entries
  // together when possible. A long entry may split only between complete bullets.
  function layout(sheets, selector, rows, headers, side) {
    const frames = sheets.map(sheet => sheet.querySelector(selector));
    const flows = frames.map(frame => frame.firstElementChild);
    const limits = frames.map(frame => frame.getBoundingClientRect().height - 4);
    function style(el, t) {
      el.style.setProperty('--size', ((side ? 11.3 : 11.65) + 4.5 * Math.min(1,t)) + 'px');
      el.style.setProperty('--leading', (1.32 + .34 * t).toFixed(3));
      el.style.setProperty('--gap', (.52 + .86 * t) + 'em');
      el.style.setProperty('--small', (.12 + .35 * t) + 'em');
    }
    function place(cut) {
      flows[0].innerHTML = headers[0] + sections(rows.slice(0, cut));
      if (pages === 2) flows[1].innerHTML = headers[1] + sections(rows.slice(cut));
    }
    if (pages === 1) place(rows.length);
    else {
      const start = side ? 0 : 1;
      const end = rows.length - (side && !rows.length ? 0 : 1);
      if (end < start) throw Error('内容不足，请指定 -Pages 1 或补充分段。');
      let best = Infinity, selected = -1;
      // Compare cuts at the same reference size, then fit each page more precisely.
      flows.forEach(el => style(el,.35));
      for (let i = start; i <= end; i++) {
        place(i);
        const [a,b] = flows.map((el,j) => el.getBoundingClientRect().height / limits[j]);
        const splitsEntry = rows[i]?.index > 0;
        const splitsSection = i && rows[i]?.key === rows[i-1]?.key;
        const cost = Math.max(a,b) + (splitsEntry ? .145 : splitsSection ? .018 : 0);
        if (cost >= best) continue;
        flows.forEach(el => style(el,0));
        const fits = flows.every((el,j) => el.getBoundingClientRect().height <= limits[j]);
        flows.forEach(el => style(el,.35));
        if (fits) { best = cost; selected = i; }
      }
      if (selected === -1) throw Error('两页放不下。请精简内容或选择更紧凑的版式。');
      place(selected);
    }
    flows.forEach((el,i) => {
      let lo = 0, hi = 1.2;
      for (let n = 0; n < 10; n++) {
        const t = (lo + hi) / 2;
        style(el,t);
        if (el.getBoundingClientRect().height <= limits[i]) lo = t; else hi = t;
      }
      style(el,lo);
      if (el.getBoundingClientRect().height > limits[i] || [...el.querySelectorAll("section")].some(s => s.scrollWidth > s.clientWidth + 1))
        throw Error('内容溢出，请精简内容、检查长链接或调整页数。');
    });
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
    const sheets = Array.from({length:pages}, (_, i) => createPage(i));
    const headers = [header(), '<div class="running"><b>' + esc(M.name) + '</b>' + span(M.role) + '</div>'];
    if (sidebar) {
      let sideRows = allRows.filter(row => ['skills','education','evaluation'].includes(row.key));
      if (allRows.length - sideRows.length < pages) sideRows = [];
      const main = allRows.filter(row => !sideRows.includes(row));
      layout(sheets, 'aside', sideRows, headers, true);
      layout(sheets, 'main', main, ['', ''], false);
    } else layout(sheets, 'main', allRows, headers, false);
    for (const sheet of sheets) {
      const footer = sheet.querySelector('footer');
      if (footer.getBoundingClientRect().top <= sheet.querySelector('main').getBoundingClientRect().bottom ||
          sheet.scrollWidth > sheet.clientWidth + 1) throw Error('页脚或行宽超出安全区域。');
    }
    fail.remove();
    root.dataset.ready = 'true';
  }
  try { render(); } catch (error) {
    root.replaceChildren();
    fail.firstElementChild.textContent = error.message;
  }
})();
