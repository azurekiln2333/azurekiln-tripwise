const { spawnSync } = require('child_process');
const target = 'D:\\MyNewProjects\\tripwise\\ohos\\.hvigor\\dependencyMap';
const cases = [
  ['exact DevEco path (spaces)', '"D:\\ProgramFiles\\Huawei\\DevEco Studio\\tools\\ohpm\\bin\\ohpm.bat" i --all --target_path ' + target],
  ['junction path', '"D:\\dev-ohpm\\ohpm.bat" i --all --target_path ' + target],
  ['8.3 short path', '"D:\\PROGRA~1\\Huawei\\DEVECO~1\\tools\\ohpm\\bin\\ohpm.bat" i --all --target_path ' + target],
];
for (const [name, s] of cases) {
  console.log(`\n>>> ${name}`);
  const r = spawnSync(process.env.ComSpec || 'cmd', ['/d', '/c', s], { windowsVerbatimArguments: true, stdio: 'inherit', cwd: 'D:\\MyNewProjects\\tripwise\\ohos' });
  console.log(`<<< status=${r.status} err=${r.error ? r.error.message : 'none'}`);
}
