// Builds both themes from design/tokens.json. Run: node scripts/build.js
const fs = require('fs');
const path = require('path');
const root = path.join(__dirname, '..');
const json = f => JSON.parse(fs.readFileSync(path.join(root, f), 'utf8'));
const tokens = json('design/tokens.json').color;
const template = json('scripts/theme.template.json');

const lum = h => [1, 3, 5].map(n => parseInt(h.slice(n, n + 2), 16) / 255)
  .map(c => (c <= .03928 ? c / 12.92 : ((c + .055) / 1.055) ** 2.4))
  .reduce((a, c, n) => a + c * [.2126, .7152, .0722][n], 0);
const ratio = (a, b) => { const [x, y] = [lum(a), lum(b)].sort((m, n) => n - m); return (x + .05) / (y + .05); };

['Ink', 'Bone'].forEach((variant, i) => {
  const color = ref => {
    const [name, alpha = ''] = (Array.isArray(ref) ? ref[i] : ref).split('/');
    if (name === 'none') return '#00000000';
    if (!tokens[name]) throw new Error('not a design token: ' + name);
    return tokens[name][i] + alpha;
  };
  const colors = Object.fromEntries(Object.entries(template.colors).map(([k, v]) => [k, color(v)]));
  const tokenColors = template.tokenColors.map(t => ({
    scope: t.scope,
    settings: { ...t.settings, ...(t.settings.foreground && { foreground: color(t.settings.foreground) }) },
  }));
  const semanticTokenColors = Object.fromEntries(Object.entries(template.semanticTokenColors).map(([k, v]) => [k, color(v)]));

  const used = [...tokenColors.map(t => t.settings.foreground), ...Object.values(semanticTokenColors)].filter(Boolean);
  const worst = Math.min(...used.map(c => ratio(c, colors['editor.background'])));
  console.log(`Kinetic ${variant}: worst syntax contrast ${worst.toFixed(2)}`);
  if (worst < 4.5) process.exitCode = 1;

  const theme = { name: `Kinetic ${variant}`, type: i ? 'light' : 'dark', semanticHighlighting: true, colors, tokenColors, semanticTokenColors };
  fs.writeFileSync(path.join(root, `themes/kinetic-${variant.toLowerCase()}-color-theme.json`), JSON.stringify(theme, null, 2) + '\n');
});

// Markdown Preview Enhanced cannot see the editor theme, so its copy is Ink only
const css = fs.readFileSync(path.join(root, 'media/markdown.css'), 'utf8').replace(/\r\n/g, '\n');
const vars = css.match(/Kinetic Ink"\] \{\n([\s\S]*?)\n\}/)[1];
const start = css.indexOf('body:is(');
fs.writeFileSync(path.join(root, 'extras/media/mpe-style.less'),
  '// Generated from media/markdown.css by scripts/build.js\n' +
  css.slice(start).replace(/body:is\([^)]*\) \{\n/, `.markdown-preview.markdown-preview {\n${vars}\n`));
