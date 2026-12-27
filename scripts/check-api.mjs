import { copyFileSync, cpSync, mkdtempSync, mkdirSync, readFileSync, rmSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join, dirname, resolve } from 'node:path';
import { calcit, checkPublic, inventory, root, runtimes } from './api-lib.mjs';

const args = process.argv.slice(2);
let compile;
let sourceSnapshot = join(root, 'calcit.cirru');
while (args.length) {
  const flag = args.shift();
  if (flag === '--compile' && ['node', 'browser'].includes(args[0])) compile = args.shift();
  else if (flag === '--snapshot' && args[0]) sourceSnapshot = resolve(args.shift());
  else throw new Error('Usage: check-api.mjs [--compile node|browser] [--snapshot path]');
}
if (!compile) {
  for (const runtime of ['node', 'browser']) {
    const report = checkPublic(runtime, sourceSnapshot);
    console.log(`${runtime}: ${report.data.summary.definitions_checked} public definitions checked without execution`);
  }
  process.exit(0);
}

const definitions = inventory(sourceSnapshot);
const recipes = JSON.parse(readFileSync(join(root, 'examples/recipes.json'), 'utf8'));
for (const runtime of [compile]) {
  const dir = mkdtempSync(join(tmpdir(), 'js-ffi-api-'));
  try {
    const snapshot = join(dir, 'calcit.cirru');
    copyFileSync(sourceSnapshot, snapshot);
    copyFileSync(join(dirname(sourceSnapshot), 'deps.cirru'), join(dir, 'deps.cirru'));
    cpSync(join(root, 'js-ffi-assets'), join(dir, 'js-ffi-assets'), { recursive: true });
    const edit = args => calcit([snapshot, ...args], dir);
    const selected = definitions.filter(def => runtimes(def.namespace).includes(runtime));
    const refs = selected.map(def => def.id.replace('js-ffi.', ''));
    const target = `js-ffi.${runtime}-test/check-api!`;
    if (runtime === 'browser') {
      edit(['edit', 'add-import', `js-ffi.${runtime}-test`, '--code', 'quote $ js-ffi.canvas-batches :as canvas-batches']);
      edit(['edit', 'add-import', `js-ffi.${runtime}-test`, '--code', 'quote $ js-ffi.webgpu-capabilities :as webgpu-capabilities']);
    }
    edit(['edit', 'add-import', `js-ffi.${runtime}-test`, '--code', 'quote $ js-ffi.ajax :as ajax']);
    edit(['edit', 'add-import', `js-ffi.${runtime}-test`, '--code', 'quote $ js-ffi.typed-arrays :as typed-arrays']);
    edit(['edit', 'def', target, '--code', `quote $ defn check-api! ()\n  ${refs.map(ref => `, ${ref}`).join('\n  ')}\n  , &unit`]);
    edit(['edit', 'schema', target, '--code', "quote $ Fn (-> Unit) (:features :io :state)"]);
    edit(['tree', 'insert', `js-ffi.${runtime}-test/main!`, '--path', '@3', '--at', 'before', '--code', 'quote $ check-api!']);
    // Recipes are normal Calcit consumers, injected only into the temporary build snapshot.
    for (const recipe of recipes.filter(recipe => recipe.runtimes.includes(runtime))) {
      edit(['edit', 'add-ns', recipe.namespace]);
      for (const rule of recipe.imports) edit(['edit', 'add-import', recipe.namespace, '--code', `quote $ ${rule}`]);
      edit(['edit', 'def', `${recipe.namespace}/${recipe.name}`, '--file', join(root, recipe.source)]);
      edit(['edit', 'schema', `${recipe.namespace}/${recipe.name}`, '--code', `quote $ ${recipe.schema}`]);
      edit(['edit', 'add-import', `js-ffi.${runtime}-test`, '--code', `quote $ ${recipe.namespace} :refer $ ${recipe.name}`]);
      edit(['tree', 'insert', `js-ffi.${runtime}-test/main!`, '--path', '@3', '--at', 'before', '--code', `quote ${recipe.name}`]);
    }
    edit(['edit', 'schema', `js-ffi.${runtime}-test/main!`, '--code', "quote $ Fn (-> Unit) (:features :io :state)"]);
    mkdirSync(join(root, 'js-out'), { recursive: true });
    edit(['--entry', runtime, '--emit-path', join(root, 'js-out'), 'js']);
    console.log(`${runtime}: ${selected.length} public definitions and consumer recipes compiled`);
  } finally { rmSync(dir, { recursive: true, force: true }); }
}
