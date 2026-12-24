// Run: node --test hooks/heavy-queue/heavy-queue.test.js
const { afterEach, test } = require('node:test');
const assert = require('node:assert/strict');
const { spawn, spawnSync } = require('node:child_process');
const fs = require('fs');
const os = require('os');
const path = require('path');
const { isHeavy, rewrite } = require('./heavy-queue.js');

const HEAVY = [
  'pnpm test',
  'cd "a b/c" && pnpm check 2>&1 | tail -5',
  'pnpm --dir "a b" run lint',
  'pnpm -C web build',
  'npm ci',
  'out=$(pnpm typecheck 2>&1); echo "$out"',
  '(node_modules/.bin/vitest run --silent | grep FAIL)',
  'export PATH="$(ls -d /x/*/bin | tail -1):$PATH"; pnpm exec tsc --noEmit',
  'time timeout 280 node_modules/.bin/eslint "app/**/*.tsx"',
  'node --import tsx scripts/test-db.ts run node ./node_modules/vitest/vitest.mjs run --project int',
  'node --import tsx scripts/test-db.ts run pnpm exec playwright test',
  'node ./node_modules/next/dist/bin/next build',
  "cat > a.ts <<'E'\nconst a = 'b';\nE\npnpm test",
  'pnpm build && (pnpm start & sleep 5; curl localhost:3000)',
  'dotnet test',
  'git diff --name-only | xargs pnpm exec eslint',
  'pnpm --filter web exec tsc',
  'pnpm -C web exec vitest run',
  'npm run -s test',
  'npm t',
  'npx vite build',
  'npx vitest run --watch=false',
  'pnpm start > s.log 2>&1 &\npnpm test:e2e',
];
const LIGHT = [
  'cat vitest.config.ts package.json',
  'grep -rn "pnpm test" docs; ls',
  "git commit -m 'Fix\n\npnpm test passes'",
  "cat > run.sh <<'E'\npnpm test\nE\nls",
  '# pnpm test\nls',
  'node ./node_modules/next/dist/bin/next dev --port 3000',
  'pnpm dev',
  'pnpm build && pnpm start',
  'pnpm exec playwright --version',
  'pnpm exec playwright install chromium',
  'npx vitest --watch',
  'npm run test:watch',
  'npx tsc -w',
  'pnpm exec playwright test --ui',
  'pnpm --filter web build && pnpm --filter web start',
  'pnpm build && pnpm start 2>&1 | tee log',
  'npm run build && npx vite preview',
  'node walk.cjs 1440',
  'gh pr checks 3',
  'git status',
];
for (const command of HEAVY) test(`heavy: ${command.slice(0, 60)}`, () => assert.equal(isHeavy(command), true));
for (const command of LIGHT) test(`light: ${command.slice(0, 60)}`, () => assert.equal(isHeavy(command), false));

test('the rewrite keeps the other fields and gives the wait its own time', () => {
  const input = { command: 'pnpm test', description: 'Run tests', timeout: 300000 };
  assert.deepEqual(rewrite(input, '/q.sh'), {
    command: 'HEAVY_WAIT=240 . "/q.sh"; pnpm test', description: 'Run tests', timeout: 540000 });
  assert.equal(rewrite({ command: 'pnpm test' }, '/q.sh').timeout, 360000);
  assert.equal(rewrite({ command: 'pnpm test', timeout: 600000 }, '/q.sh').timeout, 600000);
  assert.equal(rewrite({ command: 'pnpm test', timeout: 900000 }, '/q.sh').timeout, 900000);
  const background = rewrite({ command: 'pnpm test', run_in_background: true }, '/q.sh');
  assert.deepEqual(background, { command: 'HEAVY_WAIT=1200 . "/q.sh"; pnpm test', run_in_background: true });
});

const hook = (input) => spawnSync(process.execPath, [path.join(__dirname, 'heavy-queue.js')], { input, encoding: 'utf8' });
test('the hook changes heavy commands only, and only once', () => {
  const run = (command, tool = 'Bash') => hook(JSON.stringify({ tool_name: tool, tool_input: { command } })).stdout;
  const { updatedInput, permissionDecision } = JSON.parse(run('pnpm test')).hookSpecificOutput;
  assert.match(updatedInput.command, /heavy-queue\.sh"; pnpm test$/);
  assert.equal(permissionDecision, undefined);
  assert.equal(run('ls'), '');
  assert.equal(run('pnpm test', 'PowerShell'), '');
  assert.equal(run(updatedInput.command), '');
  assert.notEqual(run('cat heavy-queue.sh; pnpm test'), '');
});
test('the hook lets the command through when its input is broken', () => {
  const result = hook('not json');
  assert.equal(result.status, 0);
  assert.equal(result.stdout, '');
});

// The queue itself, with real shells. Each test has its own log. A broken queue waits, so each has a limit.
const LIMIT = { timeout: 15000 };
const script = path.join(__dirname, 'heavy-queue.sh').replace(/\\/g, '/');
const newLog = () => path.join(fs.mkdtempSync(path.join(os.tmpdir(), 'heavy-queue-')), 'q.log').replace(/\\/g, '/');
const started = [];
// A failed test must not leave a waiting shell behind.
afterEach(() => started.splice(0).forEach((child) => child.kill('SIGKILL')));
function shell(body, env) {
  const child = spawn('bash', ['-c', `. "${script}"; ${body}`], { env: { ...process.env, HEAVY_TICKET: '', ...env } });
  started.push(child);
  const result = { child, out: '', err: '' };
  child.stdout.on('data', (d) => (result.out += d));
  child.stderr.on('data', (d) => (result.err += d));
  result.done = new Promise((resolve) => child.on('close', (code) => resolve({ ...result, out: result.out, err: result.err, code })));
  return result;
}
const until = async (check) => {
  for (let i = 0; i < 200; i++) {
    if (check()) return;
    await new Promise((r) => setTimeout(r, 50));
  }
  throw new Error('timed out');
};
const holders = async (n, env) => {
  const all = Array.from({ length: n }, () => shell('echo in; read -r _', env));
  await until(() => all.every((h) => h.out.includes('in')));
  return all;
};

test('a fourth command waits until one of three ends', LIMIT, async () => {
  const env = { HEAVY_LOG: newLog() };
  const three = await holders(3, env);
  const fourth = shell('echo in; exit 3', env);
  await until(() => fourth.err.includes('3 heavy commands ahead'));
  assert.equal(fourth.out, '');
  three[0].child.stdin.end('\n');
  const { out, code } = await fourth.done;
  assert.equal(out.trim(), 'in');
  assert.equal(code, 3);
  three.forEach((h) => h.child.stdin.end('\n'));
});
test('a killed command frees its slot', LIMIT, async () => {
  const env = { HEAVY_LOG: newLog(), HEAVY_SLOTS: '1' };
  const [holder] = await holders(1, env);
  const next = shell('echo in', env);
  await until(() => next.err.includes('waiting'));
  holder.child.kill('SIGKILL');
  assert.equal((await next.done).out.trim(), 'in');
});
test('after the limit the command runs anyway', LIMIT, async () => {
  const env = { HEAVY_LOG: newLog(), HEAVY_SLOTS: '1' };
  const [holder] = await holders(1, env);
  const { out, err } = await shell('echo in', { ...env, HEAVY_WAIT: '1' }).done;
  assert.equal(out.trim(), 'in');
  assert.match(err, /running anyway/);
  holder.child.stdin.end('\n');
});
test('a heavy command inside a heavy command does not wait for its parent', LIMIT, async () => {
  // The last `:` keeps the outer shell alive: bash would hand its own process to a last command.
  const { out, err } = await shell(`bash -c '. "${script}"; echo inner'; :`, { HEAVY_LOG: newLog(), HEAVY_SLOTS: '1' }).done;
  assert.equal(out.trim(), 'inner');
  assert.equal(err, '');
});
test('a line older than an hour no longer counts', LIMIT, async () => {
  const env = { HEAVY_LOG: newLog(), HEAVY_SLOTS: '1', HEAVY_WAIT: '1' };
  const [holder] = await holders(1, env);
  const [at, pid] = fs.readFileSync(env.HEAVY_LOG, 'utf8').trim().split(' ');
  fs.writeFileSync(env.HEAVY_LOG, `${at - 3700} ${pid}\n`);
  const { err } = await shell('echo in', env).done;
  assert.equal(err, '');
  holder.child.stdin.end('\n');
});
test('a wrong HEAVY_SLOTS falls back to three', LIMIT, async () => {
  for (const HEAVY_SLOTS of ['0', 'three']) {
    const { err } = await shell('echo in', { HEAVY_LOG: newLog(), HEAVY_SLOTS }).done;
    assert.equal(err, '');
  }
});
test('the wait does not count in SECONDS', LIMIT, async () => {
  const env = { HEAVY_LOG: newLog(), HEAVY_SLOTS: '1', HEAVY_WAIT: '3' };
  const [holder] = await holders(1, env);
  assert.ok(Number((await shell('echo $SECONDS', env).done).out) < 2);
  holder.child.stdin.end('\n');
});
test('a long or unfinished command is read quickly', () => {
  const start = Date.now();
  isHeavy(`pnpm${' --aa'.repeat(2000)}`);
  isHeavy(`cat <<E\n${'\n'.repeat(20000)}`);
  assert.ok(Date.now() - start < 1500);
});
test('a log that cannot be written does not stop the command', LIMIT, async () => {
  const { out } = await shell('echo in', { HEAVY_LOG: '/dev/null/x/q.log' }).done;
  assert.equal(out.trim(), 'in');
});
