const $ = selector => document.querySelector(selector);
const codeTabs = [...document.querySelectorAll('.code-tab')];
const categoryList = $('#categoryList');
const articlesRoot = $('#articles');
const searchInput = $('#searchInput');
const classFilter = $('#classFilter');
const escapeHtml = value => String(value ?? '').replace(/[&<>"']/g, ch => ({ '&':'&amp;', '<':'&lt;', '>':'&gt;', '"':'&quot;', "'":'&#39;' }[ch]));
const normalize = value => String(value ?? '').normalize('NFD').replace(/[\u0300-\u036f]/g, '').toLocaleLowerCase('fr');
const favoritesKey = 'san-andreas-law-favorites-v1';
let favorites = new Set();
try { favorites = new Set(JSON.parse(localStorage.getItem(favoritesKey) || '[]')); } catch { favorites = new Set(); }
let activeCode = 'home';
let activeCategory = 'all';
let favoritesOnly = false;
let pendingHashTarget = '';

function saveFavorites() {
  try { localStorage.setItem(favoritesKey, JSON.stringify([...favorites])); } catch { /* Storage can be disabled by the browser. */ }
  $('#favoriteCount').textContent = favorites.size;
  $('#favoriteCountAlt').textContent = favorites.size;
}

function readHash() {
  const [route, article] = decodeURIComponent(location.hash.slice(1)).split('/');
  if (route === 'penal' || route === 'procedure') activeCode = route;
  else activeCode = 'home';
  return article || '';
}

function articleMatches(article, query) {
  return normalize([article.article, article.title, article.description, article.class, ...(article.sanctions || []), ...(article.rules || []), ...(article.actes || [])].join(' ')).includes(query);
}

function updateNavigation() {
  document.querySelectorAll('.portal-link').forEach(button => {
    const selected = button.dataset.code === activeCode || (activeCode === 'home' && button.dataset.code === 'home');
    button.classList.toggle('selected', selected);
    button.setAttribute('aria-current', selected ? 'page' : 'false');
  });
}

function renderHome() {
  $('#homeView').hidden = false;
  $('#codeView').hidden = true;
  document.title = 'Code des Lois — Paris 93 RP';
  const query = normalize(searchInput.value.trim());
  const rows = [...document.querySelectorAll('.code-row')];
  let matches = 0;
  rows.forEach(row => {
    const code = window.LAW_CODES[row.dataset.openCode];
    const articles = code.categories.flatMap(category => category.articles);
    const found = query ? articles.filter(article => articleMatches(article, query)) : [];
    const visible = !query || normalize(`${code.title} ${code.description}`).includes(query) || found.length;
    row.hidden = !visible;
    if (query && found.length) {
      row.querySelector('small').textContent = `${found.length} article${found.length > 1 ? 's' : ''} correspondant${found.length > 1 ? 's' : ''} · ${code.description}`;
    } else row.querySelector('small').textContent = code.description;
    matches += found.length;
  });
  let feedback = $('#homeSearchFeedback');
  if (query) {
    if (!feedback) { feedback = document.createElement('p'); feedback.id = 'homeSearchFeedback'; feedback.className = 'home-search-feedback'; $('.codes-panel').after(feedback); }
    feedback.textContent = matches ? `${matches} article${matches > 1 ? 's trouvés' : ' trouvé'} dans les codes. Ouvrez un code pour consulter les résultats.` : 'Aucun article ne correspond à cette recherche.';
  } else feedback?.remove();
}

function renderCode() {
  const code = window.LAW_CODES?.[activeCode];
  if (!code) return;
  $('#homeView').hidden = true;
  $('#codeView').hidden = false;
  document.title = `${code.title} — Codes | Paris 93 RP`;
  $('#pageTitle').textContent = code.title;
  $('#pageDescription').textContent = code.description;
  $('#crumbTitle').textContent = code.title;
  const query = normalize(searchInput.value.trim());
  const selectedClass = classFilter.value;
  $('#clearSearch').hidden = !searchInput.value && !favoritesOnly && selectedClass === 'all';
  $('#favoritesToggle').classList.toggle('is-active', favoritesOnly);
  $('#favoritesToggle').setAttribute('aria-pressed', String(favoritesOnly));

  categoryList.innerHTML = `<button class="category-link ${activeCategory === 'all' ? 'selected' : ''}" data-category="all">Toutes les catégories <span class="qty">${code.categories.reduce((n, c) => n + c.articles.length, 0)}</span></button>` + code.categories.map((cat, i) => `<button class="category-link ${activeCategory === String(i) ? 'selected' : ''}" data-category="${i}">${escapeHtml(cat.title)} <span class="qty">${cat.articles.length}</span></button>`).join('');
  const groups = code.categories.map((cat, index) => ({ ...cat, index })).filter(cat => activeCategory === 'all' || activeCategory === String(cat.index));
  let shown = 0;
  articlesRoot.innerHTML = groups.map(cat => {
    const filtered = cat.articles.filter(article => (!query || articleMatches(article, query)) && (!selectedClass || selectedClass === 'all' || article.class === selectedClass) && (!favoritesOnly || favorites.has(`${activeCode}/${article.article}`)));
    if (!filtered.length) return '';
    shown += filtered.length;
    return `<section class="law-section" id="section-${cat.index}"><div class="section-head"><div><span class="section-kicker">CHAPITRE ${String(cat.index + 1).padStart(2, '0')}</span><h2>${escapeHtml(cat.title)}</h2></div><span class="section-total">${filtered.length} article${filtered.length > 1 ? 's' : ''}</span></div>${filtered.map((article, itemIndex) => {
      const key = `${activeCode}/${article.article}`;
      const extra = activeCode === 'penal' ? article.sanctions : article.rules;
      const klass = normalize(article.class || '').includes('crime') ? 'crime' : normalize(article.class || '').includes('delit') ? 'délit' : normalize(article.class || '').includes('amende forfaitaire') ? 'afd' : 'contravention';
      const bookmarked = favorites.has(key);
      return `<article class="article" style="--item-index:${Math.min(itemIndex, 8)}" id="article-${escapeHtml(article.article)}"><div class="article-top"><span class="article-code">${escapeHtml(article.article)}</span><div class="article-heading"><h3>${escapeHtml(article.title)}</h3><p>${escapeHtml(article.description)}</p></div><div class="article-actions">${article.class ? `<span class="class-badge ${klass}">${escapeHtml(article.class)}</span>` : ''}<button class="icon-action favorite-button ${bookmarked ? 'saved' : ''}" data-favorite="${escapeHtml(key)}" aria-label="${bookmarked ? 'Retirer des' : 'Ajouter aux'} favoris" title="${bookmarked ? 'Retirer des favoris' : 'Ajouter aux favoris'}">${bookmarked ? '★' : '☆'}</button><button class="icon-action copy-button" data-copy="${escapeHtml(key)}" aria-label="Copier le lien" title="Copier le lien">↗</button></div></div>${extra?.length || article.actes?.length ? `<div class="article-extra">${extra?.length ? `<p class="extra-title">${activeCode === 'penal' ? 'Sanctions prévues' : 'Règles applicables'}</p><ul class="extra-list">${extra.map(rule => `<li>${escapeHtml(rule)}</li>`).join('')}</ul>` : ''}${article.actes?.length ? `<div class="required-acts"><span>ACTES DE PROCÉDURE REQUIS</span>${article.actes.map(act => `<b>${escapeHtml(act)}</b>`).join('')}</div>` : ''}</div>` : ''}</article>`;
    }).join('')}</section>`;
  }).join('') || `<div class="article-empty"><div class="empty-mark">§</div><b>${favoritesOnly ? 'Aucun favori dans cette sélection' : 'Aucun article trouvé'}</b><p>${favoritesOnly ? 'Ajoutez des articles avec ☆ pour les retrouver ici.' : 'Essayez un autre mot-clé ou retirez un filtre.'}</p><button class="reset-button" id="resetFilters">Effacer les filtres</button></div>`;
  $('#resultCount').textContent = `${shown} article${shown === 1 ? '' : 's'} affiché${shown > 1 ? 's' : ''}`;
  if (pendingHashTarget) requestAnimationFrame(() => document.getElementById(`article-${CSS.escape(pendingHashTarget)}`)?.scrollIntoView({ block: 'center', behavior: 'smooth' }));
  pendingHashTarget = '';
}

function render() {
  updateNavigation();
  saveFavorites();
  if (activeCode === 'home') renderHome();
  else renderCode();
}

function openCode(code, article = '') {
  activeCode = code;
  activeCategory = 'all';
  favoritesOnly = false;
  history.pushState(null, '', `#${code}${article ? `/${encodeURIComponent(article)}` : ''}`);
  pendingHashTarget = article;
  render();
  window.scrollTo({ top: 0, behavior: 'smooth' });
  $('#sidebar').classList.remove('open');
}

function runSearch() {
  if (!searchInput.value.trim()) { render(); return; }
  if (activeCode === 'home') {
    const query = normalize(searchInput.value.trim());
    const order = ['penal', 'procedure'];
    for (const id of order) {
      const first = window.LAW_CODES[id].categories.flatMap(category => category.articles).find(article => articleMatches(article, query));
      if (first) { openCode(id, first.article); return; }
    }
    renderHome();
    return;
  }
  renderCode();
}

document.querySelectorAll('.portal-link').forEach(button => button.addEventListener('click', () => {
  if (button.dataset.code === 'home') {
    activeCode = 'home'; activeCategory = 'all'; favoritesOnly = false; history.pushState(null, '', '#codes'); render();
  } else openCode(button.dataset.code);
}));
document.querySelectorAll('[data-open-code]').forEach(button => button.addEventListener('click', () => openCode(button.dataset.openCode)));
categoryList.addEventListener('click', event => {
  const button = event.target.closest('[data-category]');
  if (button) { activeCategory = button.dataset.category; renderCode(); }
});
articlesRoot.addEventListener('click', async event => {
  if (event.target.closest('#resetFilters')) { searchInput.value = ''; classFilter.value = 'all'; favoritesOnly = false; activeCategory = 'all'; renderCode(); return; }
  const favorite = event.target.closest('[data-favorite]');
  if (favorite) { const key = favorite.dataset.favorite; favorites.has(key) ? favorites.delete(key) : favorites.add(key); renderCode(); saveFavorites(); return; }
  const copy = event.target.closest('[data-copy]');
  if (copy) {
    const key = copy.dataset.copy;
    try { await navigator.clipboard.writeText(`${location.href.split('#')[0]}#${key}`); copy.classList.add('copied'); copy.textContent = '✓'; setTimeout(() => { if (copy.isConnected) { copy.classList.remove('copied'); copy.textContent = '↗'; } }, 1400); }
    catch { history.replaceState(null, '', `#${key}`); }
  }
});
searchInput.addEventListener('input', () => activeCode === 'home' ? renderHome() : renderCode());
searchInput.addEventListener('keydown', event => { if (event.key === 'Enter') runSearch(); });
$('#searchSubmit').addEventListener('click', runSearch);
classFilter.addEventListener('change', () => { if (activeCode !== 'home') renderCode(); });
$('#favoritesToggle').addEventListener('click', () => { favoritesOnly = !favoritesOnly; if (activeCode === 'home') openCode('penal'); else renderCode(); });
$('#favoritesToggleAlt').addEventListener('click', () => { favoritesOnly = !favoritesOnly; renderCode(); });
$('#advancedSearch').addEventListener('click', () => { const panel = $('#advancedPanel'); panel.hidden = !panel.hidden; $('#advancedSearch').classList.toggle('open', !panel.hidden); });
$('#clearSearch').addEventListener('click', () => { searchInput.value = ''; classFilter.value = 'all'; favoritesOnly = false; renderCode(); });
$('#menuToggle').addEventListener('click', () => $('#sidebar').classList.toggle('open'));
window.addEventListener('hashchange', () => { pendingHashTarget = readHash(); render(); });
window.addEventListener('popstate', () => { pendingHashTarget = readHash(); render(); });
document.addEventListener('keydown', event => {
  if ((event.metaKey || event.ctrlKey) && event.key.toLowerCase() === 'k') { event.preventDefault(); searchInput.focus(); }
  if (event.key === '/' && !['INPUT', 'TEXTAREA', 'SELECT'].includes(document.activeElement.tagName)) { event.preventDefault(); searchInput.focus(); }
  if (event.key === 'Escape' && document.activeElement === searchInput) { searchInput.value = ''; activeCode === 'home' ? renderHome() : renderCode(); searchInput.blur(); }
});

pendingHashTarget = readHash();
render();
