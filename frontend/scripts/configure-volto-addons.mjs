#!/usr/bin/env node
import fs from 'node:fs';
import path from 'node:path';

function splitList(raw = '') {
  return raw
    .split(',')
    .map((item) => item.trim())
    .filter(Boolean);
}

function parseAddonSpec(raw) {
  if (raw.startsWith('@')) {
    const atPos = raw.lastIndexOf('@');
    if (atPos > 0) {
      return { name: raw.slice(0, atPos), version: raw.slice(atPos + 1) || '*' };
    }
    return { name: raw, version: '*' };
  }

  const atPos = raw.lastIndexOf('@');
  if (atPos > 0) {
    return { name: raw.slice(0, atPos), version: raw.slice(atPos + 1) || '*' };
  }
  return { name: raw, version: '*' };
}

function ensureAddon(pkg, name, version) {
  pkg.dependencies ||= {};
  pkg.addons ||= [];
  pkg.dependencies[name] = pkg.dependencies[name] || version;
  if (!pkg.addons.includes(name)) {
    pkg.addons.push(name);
  }
}

function writeVoltoConfig(pkgPath, addons, theme) {
  const configPath = path.join(path.dirname(pkgPath), 'volto.config.js');
  const configBody = `const addons = ${JSON.stringify(addons, null, 2)};\nconst theme = ${JSON.stringify(theme)};\n\nmodule.exports = {\n  addons,\n  theme,\n};\n`;
  fs.writeFileSync(configPath, configBody, 'utf8');
}

const pkgPath = process.argv[2];
const extraAddonsRaw = process.argv[3] || '';

if (!pkgPath) {
  throw new Error('Usage: node configure-volto-addons.mjs <package.json> [comma-separated-addons]');
}

const pkg = JSON.parse(fs.readFileSync(pkgPath, 'utf8'));

// Local monorepo addon always installed and activated.
ensureAddon(pkg, 'volto-demo', 'file:src/addons/volto-demo');

// Keep the demo theme explicitly enabled at project level so Volto loads all
// of its frontend customizations (not only transitive JS imports).
ensureAddon(pkg, '@kitconcept/volto-light-theme', '^7.7.0');
pkg.theme = '@kitconcept/volto-light-theme';

// Additional addons (for example @kitconcept/volto-light-theme) are optional.
for (const raw of splitList(extraAddonsRaw)) {
  const { name, version } = parseAddonSpec(raw);
  ensureAddon(pkg, name, version);
}

fs.writeFileSync(pkgPath, `${JSON.stringify(pkg, null, 2)}\n`, 'utf8');
writeVoltoConfig(pkgPath, pkg.addons || [], pkg.theme || '');

console.log('Configured Volto addons:', pkg.addons.join(', '));
