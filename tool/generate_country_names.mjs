// Generate opt-in country-name libraries from the local Node/ICU CLDR data.
// Usage: node tool/generate_country_names.mjs
// See UNICODE-LICENSE.txt. Re-generation may change names with ICU/CLDR updates.
import { execFileSync } from 'node:child_process';
import { mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';

const source = readFileSync('lib/src/phone/model/mre_country_names.dart', 'utf8');
const codes = [...source.matchAll(/^\s*'([A-Z]{2})':/gm)].map((match) => match[1]);
if (codes.length < 200) throw new Error('Could not read the phone region codes');
const candidates = [];
for (let first = 97; first <= 122; first++) {
  for (let second = 97; second <= 122; second++) {
    candidates.push(String.fromCharCode(first, second));
  }
}
candidates.push('zh-Hant', 'pt-BR', 'pt-PT');
const locales = [...new Set(Intl.DisplayNames.supportedLocalesOf(candidates))]
  .filter((locale) => locale !== 'en')
  .sort();
const english = new Intl.DisplayNames(['en'], { type: 'region' });
const out = 'lib/country_names';
mkdirSync(out, { recursive: true });

function literal(value) {
  return JSON.stringify(value).replaceAll('$', '\\$');
}
for (const locale of locales) {
  const names = new Intl.DisplayNames([locale], { type: 'region' });
  const suffix = locale.split('-').map((part) =>
    part[0].toUpperCase() + part.slice(1).toLowerCase()).join('');
  const fileName = locale.toLowerCase().replaceAll('-', '_');
  const entries = codes.flatMap((code) => {
    const name = names.of(code);
    // Skip missing/English-only entries: MRECountry.name is the fallback.
    if (!name || name === code || name === english.of(code)) return [];
    return [`  ${literal(code)}: ${literal(name)},`];
  });
  const content = `// Generated from Unicode CLDR ${process.versions.cldr} (ICU ${process.versions.icu}).\n` +
    `// Regenerate with tool/generate_country_names.mjs. See UNICODE-LICENSE.txt.\n` +
    `import '../src/phone/model/mre_country.dart';\n\n` +
    `/// Optional localized country names for the ${locale} locale.\n` +
    `/// Untranslated entries use the package's English country name.\n` +
    `const Map<String, String> mreCountryNames${suffix} = {\n${entries.join('\n')}\n};\n\n` +
    `/// Country-name builder for the ${locale} locale.\n` +
    `String mreCountryName${suffix}(MRECountry country) =>\n` +
    `    mreCountryNames${suffix}[country.isoCode] ?? country.name;\n`;
  writeFileSync(join(out, `${fileName}.dart`), content);
}
writeFileSync(join(out, 'README.md'),
  `# Optional country names\n\n` +
  `Import only the locale libraries your app uses. English is built in.\n` +
  `Missing entries fall back to the English name. Data: Unicode CLDR ${process.versions.cldr}; ` +
  `see ../../UNICODE-LICENSE.txt.\n\n` +
  `Available locales: ${locales.map((locale) => `\`${locale}\``).join(', ')}.\n`);
execFileSync('dart', ['format', out], { stdio: 'ignore' });
console.log(`Generated ${locales.length} optional locales for ${codes.length} regions (CLDR ${process.versions.cldr}).`);
