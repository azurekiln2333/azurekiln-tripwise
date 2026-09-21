const { execSync } = require('child_process');
const cases = [
  ['unquoted PATH lookup', 'ohpm -v'],
  ['quoted bare name', '"ohpm" -v'],
  ['quoted space-free full path', '"D:\\dev-ohpm\\ohpm.bat" -v'],
];
for (const [name, cmd] of cases) {
  try {
    const r = execSync(cmd, { encoding: 'utf8', stdio: ['pipe', 'pipe', 'pipe'] });
    console.log(`OK   [${name}] -> ${r.trim().split('\n')[0]}`);
  } catch (e) {
    console.log(`FAIL [${name}] status=${e.status} err=${String(e.stderr || e.message).split('\n')[0].slice(0, 120)}`);
  }
}
