import { readFile, writeFile } from 'node:fs/promises';

const sources = [
  { id: 'procedure', file: new URL('../code-procedure-penale.lua', import.meta.url) },
  { id: 'penal', file: new URL('../code-penal.lua', import.meta.url) },
];

function calls(source, name) {
  const found = [];
  const marker = `${name}(`;
  let at = 0;
  while ((at = source.indexOf(marker, at)) !== -1) {
    let i = at + marker.length, depth = 1, quote = false, escaped = false;
    const start = i;
    for (; i < source.length && depth; i++) {
      const c = source[i];
      if (quote) {
        if (escaped) escaped = false;
        else if (c === '\\') escaped = true;
        else if (c === '"') quote = false;
      } else if (c === '"') quote = true;
      else if (c === '(' || c === '{' || c === '[') depth++;
      else if (c === ')' || c === '}' || c === ']') depth--;
    }
    found.push({ at, args: splitArgs(source.slice(start, i - 1)) });
    at = i;
  }
  return found;
}

function splitArgs(s) {
  const out = []; let start = 0, depth = 0, quote = false, escaped = false;
  for (let i = 0; i < s.length; i++) {
    const c = s[i];
    if (quote) { if (escaped) escaped = false; else if (c === '\\') escaped = true; else if (c === '"') quote = false; }
    else if (c === '"') quote = true;
    else if ('({['.includes(c)) depth++;
    else if (')}]'.includes(c)) depth--;
    else if (c === ',' && depth === 0) { out.push(s.slice(start, i).trim()); start = i + 1; }
  }
  out.push(s.slice(start).trim());
  return out;
}

function stringValue(raw) {
  const m = raw.match(/^\s*"((?:\\.|[^"\\])*)"/s);
  if (!m) return null;
  try { return JSON.parse(`"${m[1]}"`); } catch { return m[1].replace(/\\([\\"])/g, '$1'); }
}

function values(raw, constants) {
  const body = raw.trim();
  if (body.startsWith('{')) return [...body.matchAll(/"((?:\\.|[^"\\])*)"/gs)].map(m => {
    try { return JSON.parse(`"${m[1]}"`); } catch { return m[1]; }
  });
  if (Array.isArray(constants[body])) return constants[body];
  const pieces = body.split(/\s*\.\.\s*/);
  return pieces.map(piece => stringValue(piece) ?? constants[piece.trim()] ?? piece.trim()).join('');
}

const data = {};
for (const { id, file } of sources) {
  const source = await readFile(file, 'utf8');
  const constants = {};
  for (const m of source.matchAll(/local\s+(\w+)\s*=\s*"((?:\\.|[^"\\])*)"/g)) constants[m[1]] = JSON.parse(`"${m[2]}"`);
  for (const m of source.matchAll(/local\s+([\w\s,]+?)\s*=\s*((?:"(?:\\.|[^"\\])*"\s*,?\s*)+)/g)) {
    const names = m[1].split(',').map(name => name.trim());
    const strings = [...m[2].matchAll(/"((?:\\.|[^"\\])*)"/g)].map(value => JSON.parse(`"${value[1]}"`));
    names.forEach((name, i) => { if (strings[i] !== undefined) constants[name] = strings[i]; });
  }
  for (const m of source.matchAll(/local\s+(\w+)\s*=\s*\{([^{}]*)\}/g)) constants[m[1]] = values(`{${m[2]}}`, constants);
  const categoryMatches = [...source.matchAll(/\{\s*id\s*=\s*"[^"]+"\s*,\s*title\s*=\s*"((?:\\.|[^"\\])*)"\s*,\s*icon\s*=\s*"[^"]+"\s*,\s*description\s*=\s*"(?:\\.|[^"\\])*"\s*,\s*articles\s*=\s*\{/g)];
  const categories = categoryMatches.map(m => ({ title: JSON.parse(`"${m[1]}"`), articles: [] }));
  const all = [...calls(source, id === 'penal' ? 'Infraction' : 'Procedure')];
  for (const call of all) {
    const a = call.args;
    let ci = -1;
    for (let i = 0; i < categoryMatches.length; i++) if (categoryMatches[i].index < call.at) ci = i;
    if (ci < 0) continue;
    const item = { article: values(a[0], constants), title: values(a[id === 'penal' ? 2 : 1], constants), description: values(a[id === 'penal' ? 3 : 2], constants) };
    if (id === 'penal') {
      item.class = values(a[1], constants);
      item.sanctions = values(a[4] ?? '{}', constants);
      if (a[5]) item.actes = values(a[5], constants);
      else if (item.class === 'Crime') item.actes = constants.MAJOR_ACTS || ['PVI', 'PVG', 'PVA'];
      else {
        const prison = item.sanctions.find(s => s.toLowerCase().includes('prison')) || '';
        const years = Number(prison.match(/(\d+) ans?/)?.[1] || 0);
        const months = Number(prison.match(/(\d+) mois/)?.[1] || 0);
        item.actes = item.class === 'Délit' && years * 12 + months >= 24 ? (constants.MAJOR_ACTS || ['PVI', 'PVG', 'PVA']) : [];
      }
    }
    else item.rules = a[3] ? values(a[3], constants) : [];
    categories[ci].articles.push(item);
  }
  const codeTitle = id === 'penal' ? 'Code pénal' : 'Code de procédure pénale';
  const description = id === 'penal' ? 'Infractions, peines et actes de procédure obligatoires.' : 'Règles encadrant les contrôles, interpellations, peines et incarcérations.';
  data[id] = { title: codeTitle, description, categories };
}
await writeFile(new URL('../laws.js', import.meta.url), `window.LAW_CODES = ${JSON.stringify(data)};\n`);
console.log(Object.entries(data).map(([id, code]) => `${code.title}: ${code.categories.length} catégories, ${code.categories.reduce((n, c) => n + c.articles.length, 0)} articles`).join('\n'));
