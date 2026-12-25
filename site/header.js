// The top bar shared by the site's pages. It also remembers the chosen design and theme.
import { icon } from './icons.js';

const root = document.documentElement.dataset;
const store = {
  get: (k) => { try { return localStorage.getItem(k); } catch { return null; } },
  set: (k, v) => { try { localStorage.setItem(k, v); } catch { /* lasts for this page only */ } },
};
const themes = { system: 'Auto', light: 'Light', dark: 'Dark' };
let design = store.get('su-design') === 'retro' ? 'retro' : 'sharp';
let theme = Object.hasOwn(themes, store.get('su-theme')) ? store.get('su-theme') : 'system';

const file = location.pathname.split('/').pop();
const page = file === 'components.html' ? file : file === '' || file === 'index.html' ? './' : null;
const links = [
  ['./', 'Overview', 'home'],
  ['components.html', 'Components', 'blocks'],
  ['gallery/', 'Flutter gallery', 'phone'],
  ['./#about', 'About', 'info'],
];

const bar = document.querySelector('header.bar');
bar.innerHTML = `
  <div class="bar-in">
    <a class="brand" href="./">
      <svg width="24" height="24" viewBox="0 0 24 24" aria-hidden="true"><rect x="1" y="1" width="22" height="22"/><rect x="7" y="7" width="10" height="10"/></svg>
      Sutra UI
    </a>
    <nav aria-label="Site">
      ${links.map(([href, label, name]) => `<a href="${href}"${href === page ? ' aria-current="page"' : ''}>${icon(name)}${label}</a>`).join('')}
    </nav>
    <div class="tools">
      <su-segmented id="design" label="Design" value="${design}" options='[["sharp","Sharp"],["retro","Retro"]]'></su-segmented>
      <su-button id="theme" kind="ghost"></su-button>
      <a class="repo" href="https://github.com/subhn23/sutra_ui">${icon('code')}GitHub</a>
    </div>
  </div>`;

const toggle = bar.querySelector('#theme');
function apply() {
  root.style = design;
  if (theme === 'system') delete root.theme;
  else root.theme = theme;
  toggle.innerHTML = `${icon(theme === 'system' ? 'auto' : theme)} ${themes[theme]}`;
  toggle.setAttribute('label', `Theme: ${themes[theme]}. Change theme`);
  store.set('su-design', design);
  store.set('su-theme', theme);
}
bar.querySelector('#design').addEventListener('su-change', (e) => { design = e.detail.value; apply(); });
toggle.addEventListener('click', () => {
  const order = Object.keys(themes);
  theme = order[(order.indexOf(theme) + 1) % order.length];
  apply();
});
apply();

const foot = document.querySelector('footer.foot');
if (foot) {
  foot.innerHTML = `
    <div class="foot-in">
      <span>Made by <a href="https://subhendra.com">Subhendra Kumar Satapathy</a></span>
      <nav aria-label="Footer">
        <a href="https://github.com/subhn23/sutra_ui">${icon('code')}Source</a>
        <a href="privacy.html">Privacy policy</a>
        <a href="terms.html">Terms of use</a>
      </nav>
    </div>`;
}
