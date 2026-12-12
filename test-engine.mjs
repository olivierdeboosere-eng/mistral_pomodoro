import { readFileSync, writeFileSync } from 'fs';

const html = readFileSync(new URL('./index.html', import.meta.url), 'utf8');
const m = html.match(/\/\*__ENGINE_BEGIN__\*\/([\s\S]*?)\/\*__ENGINE_END__\*\//);
if (!m) throw new Error('Engine markers not found');
writeFileSync('/tmp/engine-under-test.mjs', m[1] + '\nexport { PomodoroEngine };\n');
const { PomodoroEngine } = await import('/tmp/engine-under-test.mjs');

let failures = 0;
function check(name, cond) {
  if (cond) console.log('PASS ' + name);
  else { console.log('FAIL ' + name); failures++; }
}

let t = 1_000_000;
const now = () => t;
const e = new PomodoroEngine({ work: 25 * 60, short: 5 * 60, long: 15 * 60, longEvery: 4, now });

function runWork() { t += e.config.work * 1000; e.tick(); }
function runBreak() { t += e.config[e.phase] * 1000; e.tick(); }

check('initial phase is work with 1500s', e.phase === 'work' && e.remaining === 1500 && !e.running);

e.start();
t += 60 * 1000;
e.tick();
check('after 60s running, remaining 1440', e.remaining === 1440 && e.running);

e.pause();
check('pause freezes remaining', e.remaining === 1440 && !e.running);
t += 10 * 1000;
e.tick();
check('time passing while paused does not change remaining', e.remaining === 1440);

e.start();
t += 1440 * 1000;
e.tick();
check('work done -> short break, completedWork=1, still running', e.phase === 'short' && e.completedWork === 1 && e.remaining === 300 && e.running);

runBreak();
check('short break done -> work again', e.phase === 'work' && e.remaining === 1500);

runWork(); runBreak(); // completedWork=2
runWork(); runBreak(); // completedWork=3
check('3 work sessions -> short breaks so far', e.phase === 'work' && e.completedWork === 3);
runWork(); // 4th work session completes
check('4th work done -> long break of 900s', e.phase === 'long' && e.remaining === 900 && e.completedWork === 4);

runBreak();
check('long break done -> back to work', e.phase === 'work' && e.completedWork === 4);

e.skip();
check('skip during work counts session and goes to break', e.phase === 'short' && e.completedWork === 5 && !e.running);
e.skip();
check('skip during break -> work, not running', e.phase === 'work' && !e.running && e.remaining === 1500);

e.setDurations(50, 10, 30);
check('setDurations updates config and resets current phase', e.config.work === 3000 && e.phase === 'work' && e.remaining === 3000 && !e.running);

const snap = e.snapshot();
check('snapshot exposes totals', snap.total === 3000 && snap.longEvery === 4 && snap.phase === 'work');

process.exit(failures ? 1 : 0);
