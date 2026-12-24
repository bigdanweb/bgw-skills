// PreToolUse hook for Bash. Puts heavy-queue.sh in front of commands that run a test suite,
// a linter, a type check, a build or an install, so only a few run at once on this machine.
// Never blocks a command: any failure is silent and the command runs as it was.
const fs = require('fs');

const WAIT = 240; // seconds
const WAIT_BACKGROUND = 1200;
const MAX_TIMEOUT = 600000; // the longest a foreground Bash command may ask for

const FLAGS = String.raw`(?: (?:-[CF]|--(?:filter|dir|prefix)) \S+| -\S+)*`;
const RUNNER = String.raw`(?:(?:pnpm|npm|npx|yarn)${FLAGS}(?: exec)?${FLAGS} )?(?:\S*node_modules/\.bin/)?`;
const HEAVY = [
  new RegExp(`^(pnpm|npm|yarn)${FLAGS}( run)?${FLAGS} (t|test|check|lint|typecheck|type-check|build)(:\\S+)?( |$)`),
  new RegExp(`^(pnpm|npm|yarn)${FLAGS} (install|i|ci|add)( |$)`),
  new RegExp(`^${RUNNER}(vitest|jest|eslint|tsc|playwright test|(next|vite) build|expo export)( |$)`),
  /^node .*node_modules\/\S*(vitest|jest|eslint|typescript|playwright)\S*( |$)/,
  /^node .*(next build|playwright test|vitest run)( |$)/,
  /^node .*--test( |$)/,
  /^dotnet (test|build)( |$)/,
];
const LIGHT = /--(version|help)\b| -v$/;
// Runs until someone stops it: a server, or tests and types in watch mode.
const ENDLESS = new RegExp(
  `^(pnpm|npm|yarn)${FLAGS}( run)?${FLAGS} ((start|dev|preview)(:\\S+)?|\\S+:watch)( |$)` +
  String.raw`|\b(next|vite) (dev|start|preview)\b|\bvitest\S* (watch|dev)\b|\btsc\b.* -w\b| --watch( |$)| --ui( |$)`);
const PREFIX = /^((do|then|else|time|if|!|exec|nohup|env|xargs( -\S+)*|timeout( -\S+)*( \d+\w?)?|\w+=\S*) +)+/;

function parts(command) {
  return command
    .replace(/<<-?\s*(['"]?)(\w+)\1([^\n]*)\n[\s\S]*?\n[ \t]*\2(?=\n|$)/g, ' $3\n')
    // Text in quotes and comments is not a command. A quoted path or word stays readable.
    .replace(/(^|\s)#[^\n]*|'([^']*)'|"((?:[^"\\]|\\[\s\S])*)"/g, (all, space, single, double) => {
      if (space !== undefined) return space;
      const text = single ?? double;
      return /[\s;|&()`]/.test(text) ? '""' : text;
    })
    // `end` is what follows the part: a lone & sends it to the background.
    .split(/(&&|\|\||[;|\n(){}`]|(?<![>&])&(?![>&]))/)
    .flatMap((text, i, list) => (i % 2 ? [] : [{ text: text.trim().replace(PREFIX, ''), end: list[i + 1] }]))
    .filter((part) => part.text);
}

function isHeavy(command) {
  const all = parts(command);
  // `build && start` would keep its slot for as long as the server runs.
  if (all.some((part) => part.end !== '&' && ENDLESS.test(part.text))) return false;
  return all.some(({ text }) => HEAVY.some((rule) => rule.test(text)) && !LIGHT.test(text));
}

function rewrite(input, script) {
  const wait = input.run_in_background ? WAIT_BACKGROUND : WAIT;
  const changed = { ...input, command: `HEAVY_WAIT=${wait} . "${script}"; ${input.command}` };
  if (!input.run_in_background) {
    // Time for the wait on top of the command's own, as far as the maximum allows. Never less than it asked for.
    const own = input.timeout || 120000;
    changed.timeout = Math.max(own, Math.min(MAX_TIMEOUT, own + WAIT * 1000));
  }
  return changed;
}

module.exports = { isHeavy, parts, rewrite };

if (require.main === module) {
  try {
    const { tool_name: tool, tool_input: input } = JSON.parse(fs.readFileSync(0, 'utf8'));
    if (tool === 'Bash' && !input.command.includes('heavy-queue.sh') && isHeavy(input.command)) {
      const script = `${__dirname.replace(/\\/g, '/')}/heavy-queue.sh`;
      // No permissionDecision: the changed command still goes through the normal permission checks.
      const hookSpecificOutput = { hookEventName: 'PreToolUse', updatedInput: rewrite(input, script) };
      process.stdout.write(JSON.stringify({ hookSpecificOutput }));
    }
  } catch {
    // A queue is never worth stopping a command for.
  }
}
