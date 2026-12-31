import assert from 'node:assert/strict';
import { execFileSync, spawnSync } from 'node:child_process';
import { copyFileSync, cpSync, mkdtempSync, rmSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { fileURLToPath } from 'node:url';

const calcitBin = process.env.CALCIT_BIN ?? 'calcit';

// The state decoders and WebGPU bitflag structs are pure Calcit living in browser-scoped namespaces.
execFileSync(calcitBin, ['test', '--entry', 'browser', '--tag', 'state-decoder', '--require-match'], { stdio: 'inherit' });
execFileSync(calcitBin, ['test', '--entry', 'browser', '--ns', 'js-ffi.webgpu', '--require-match'], { stdio: 'inherit' });
execFileSync(calcitBin, ['test', '--entry', 'browser', '--ns', 'js-ffi.ajax', '--require-match'], { stdio: 'inherit' });

// Each invalid consumer uses a separate snapshot. Never mutate library sources.
const cases = [
  ['browser', 'canvas-batches/measure-text-ink (raise |context) 42', /E_FN_ARG_TYPE_MISMATCH/, undefined, true],
  ['node', 'js-ffi.canvas-batches/measure-text-ink (raise |context) |text', /E_TARGET_MISMATCH/],
  ['browser', 'let ((metrics (canvas-batches/measure-text-ink (raise |context) |text))) (calcit.js/js-set metrics :actual-bounding-box-left 0)', /readonly|read.only|not writable/i, undefined, true],
  ['node', 'node/path-basename 42', /E_FN_ARG_TYPE_MISMATCH/],
  ['browser', 'node/path-basename |index.js', /E_TARGET_MISMATCH/, 'js-ffi.node :as node'],
  ['node', 'node/path-join |src 42', /E_FN_ARG_TYPE_MISMATCH/],
  ['node', 'node/clear-timeout! 42', /E_FN_ARG_TYPE_MISMATCH/],
  ['node', 'node/clear-interval! 42', /E_FN_ARG_TYPE_MISMATCH/],
  ['node', 'node/set-interval! 42 1', /E_FN_ARG_TYPE_MISMATCH/],
  ['browser', 'node/clear-timeout! (node/set-timeout! (fn () &unit) 1)', /E_TARGET_MISMATCH/, 'js-ffi.node :as node'],
  ['browser', 'node/clear-interval! (node/set-interval! (fn () &unit) 1)', /E_TARGET_MISMATCH/, 'js-ffi.node :as node'],
  ['node', 'shared/console-info! 42', /E_FN_ARG_TYPE_MISMATCH/],
  ['node', 'shared/search-params-create 42', /E_FN_ARG_TYPE_MISMATCH/],
  ['browser', 'let ((params (shared/search-params-create |page=1))) (params .set! |q 42)', /Method `\.set!` arg 3 expects type `:string`, but got `:number`/, undefined, true],
  ['browser', 'node/path-join |src |index.js', /E_TARGET_MISMATCH/, 'js-ffi.node :as node'],
  ['node', 'shared/headers-get (shared/url-create |\/ |https:\/\/example.com) |x', /E_FN_ARG_TYPE_MISMATCH/],
  ['node', 'shared/url-parse 42', /E_FN_ARG_TYPE_MISMATCH/],
  ['node', 'shared/url-parse |https:\/\/example.com (Some 42)', /E_FN_ARG_TYPE_MISMATCH/],
  ['node', 'shared/url-parse |https:\/\/example.com |raw-string-not-option', /E_FN_ARG_TYPE_MISMATCH/],
  ['node', 'node/buffer-from-encoding 42 (node/BufferEncoding :base64)', /E_FN_ARG_TYPE_MISMATCH/],
  ['node', 'node/buffer-from-encoding |aGVsbG8= |base64', /E_FN_ARG_TYPE_MISMATCH/],
  ['node', 'node/buffer->string |not-a-buffer', /E_FN_ARG_TYPE_MISMATCH/],
  ['node', 'node/buffer->string-with-encoding (node/buffer-from-string |hi) |hex', /E_FN_ARG_TYPE_MISMATCH/],
  ['browser', 'node/node-buffer? |x', /E_TARGET_MISMATCH/, 'js-ffi.node :as node'],
  ['browser', 'node/buffer-host |x', /E_TARGET_MISMATCH/, 'js-ffi.node :as node'],
  ['browser', 'node/buffer-from-encoding |aGVsbG8= (node/BufferEncoding :base64)', /E_TARGET_MISMATCH/, 'js-ffi.node :as node'],
  ['browser', 'browser/clear-timeout! |not-a-handle', /E_FN_ARG_TYPE_MISMATCH/],
  ['browser', 'browser/storage-get 42', /E_FN_ARG_TYPE_MISMATCH/],
  ['browser', 'browser/decode-document-ready-state 42', /E_FN_ARG_TYPE_MISMATCH/],
  ['browser', 'browser/decode-visibility-state 42', /E_FN_ARG_TYPE_MISMATCH/],
  ['browser', 'calcit.js/js-set ((browser/create-element |div) :style) :css-text 42', /E_JS_FFI_CONTRACT/, undefined, true],
  ['browser', 'calcit.js/js-set (browser/create-element |div) :value |not-an-input', /E_JS_FFI_CONTRACT/, undefined, true],
  ['browser', 'calcit.js/js-set (browser/create-element |div) :placeholder |not-an-input', /E_JS_FFI_CONTRACT/, undefined, true],
  ['browser', 'calcit.js/js-set (browser/create-element |div) :inner-text |not-on-base-element', /E_JS_FFI_CONTRACT/, undefined, true],
  ['browser', 'browser/element-inner-text 42', /E_FN_ARG_TYPE_MISMATCH/],
  ['browser', 'browser/element-set-inner-text! (browser/create-element |div) 42', /E_FN_ARG_TYPE_MISMATCH/],
  ['browser', 'browser/element-files 42', /E_FN_ARG_TYPE_MISMATCH/],
  ['browser', 'browser/file-list-at 42 0', /E_FN_ARG_TYPE_MISMATCH/],
  ['browser', 'browser/file-list->list 42', /E_FN_ARG_TYPE_MISMATCH/],
  ['browser', 'browser/form-data-append-blob! (browser/form-data-create) |f |not-a-blob None', /E_FN_ARG_TYPE_MISMATCH/],
  ['browser', 'browser/form-data-append-file! (browser/form-data-create) |f (browser/blob-create |x) None', /E_FN_ARG_TYPE_MISMATCH/],
  ['browser', 'browser/form-data-append-blob! (browser/form-data-create) |f (browser/blob-create |x) (Some 42)', /E_FN_ARG_TYPE_MISMATCH/],
  ['browser', 'calcit.js/js-set (browser/file-host (raise |file)) :name |mutated', /FIELD_READONLY|read-only|not writable/, undefined, true],
  ['browser', 'browser/add-event-listener-with-options! |wheel (fn (e) &unit) 42', /E_FN_ARG_TYPE_MISMATCH/],
  ['browser', 'browser/element-add-event-listener-with-options! (browser/create-element |div) |wheel (fn (e) &unit) |not-options', /E_FN_ARG_TYPE_MISMATCH/],
  ['browser', 'browser/font-face-create 42 "|url(a.ttf)" None', /E_FN_ARG_TYPE_MISMATCH/],
  ['browser', 'browser/font-face-create |TestCJK 42 None', /E_FN_ARG_TYPE_MISMATCH/],
  ['browser', 'browser/font-face-create |TestCJK "|url(a.ttf)" (Some 42)', /E_FN_ARG_TYPE_MISMATCH/],
  ['browser', 'browser/font-face-status 42', /E_FN_ARG_TYPE_MISMATCH/],
  ['browser', 'browser/font-face-set-add! (browser/document-fonts) 42', /E_FN_ARG_TYPE_MISMATCH/],
  ['browser', 'browser/font-face-set-delete! 42 (browser/font-face-create |TestCJK "|url(a.ttf)" None)', /E_FN_ARG_TYPE_MISMATCH/],
  ['browser', 'browser/font-face-set-check? (browser/document-fonts) 42 None', /E_FN_ARG_TYPE_MISMATCH/],
  ['browser', 'browser/font-face-set-check? (browser/document-fonts) |16px (Some 42)', /E_FN_ARG_TYPE_MISMATCH/],
  ['browser', 'calcit.js/js-set (browser/font-face-create |TestCJK "|url(a.ttf)" None) :status |loaded', /FIELD_READONLY|read-only|not writable/, undefined, true],
  ['browser', 'calcit.js/js-set (browser/document-fonts) :size 0', /FIELD_READONLY|read-only|not writable/, undefined, true],
  ['browser', 'browser/font-face-host (browser/font-face-load! (browser/font-face-create |TestCJK "|url(a.ttf)" None))', /E_ASYNC_INVOCATION_REQUIRES_AWAIT/],
  ['browser', 'shared/normalize-error (browser/font-face-set-load! (browser/document-fonts) |16px None)', /E_ASYNC_INVOCATION_REQUIRES_AWAIT/],
  ['browser', 'browser/font-face-set-host (browser/font-face-set-ready! (browser/document-fonts))', /E_ASYNC_INVOCATION_REQUIRES_AWAIT/],
  ['node', 'browser/document-fonts', /E_TARGET_MISMATCH/, 'js-ffi.browser :as browser'],
  ['node', 'browser/font-face-create |TestCJK "|url(a.ttf)" None', /E_TARGET_MISMATCH/, 'js-ffi.browser :as browser'],
  ['browser', 'browser/request-animation-frame! 42', /E_FN_ARG_TYPE_MISMATCH/],
  ['browser', 'browser/keyboard-event-key (browser/event-host (raise |event))', /E_FN_ARG_TYPE_MISMATCH/],
  ['browser', 'webgpu/destroy-device! 42', /E_FN_ARG_TYPE_MISMATCH/],
  ['browser', 'webgpu/buffer-size (option:unwrap (webgpu/gpu))', /E_FN_ARG_TYPE_MISMATCH/],
  ['browser', 'webgpu/request-adapter! (option:unwrap (webgpu/gpu)) 42 42', /E_FN_ARG_TYPE_MISMATCH/],
  ['browser', 'webgpu/create-texture 42 (webgpu/TextureDescriptor :width 4 :height 4 :format |rgba8unorm :usage 6 :depth-or-array-layers None :mip-level-count None :sample-count None :dimension None)', /E_FN_ARG_TYPE_MISMATCH/],
  ['browser', 'webgpu/create-texture (raise |device) 42', /E_FN_ARG_TYPE_MISMATCH/],
  ['browser', 'webgpu/copy-external-image-to-texture! (raise |device) 42 (raise |texture) 4 4', /E_FN_ARG_TYPE_MISMATCH/],
  ['browser', 'webgpu/copy-external-image-to-texture! (raise |device) (browser/image-create) 42 4 4', /E_FN_ARG_TYPE_MISMATCH/],
  ['browser', 'webgpu/copy-external-image-to-texture! (raise |device) (browser/image-create) (raise |texture) |wide 4', /E_FN_ARG_TYPE_MISMATCH/],
  ['browser', 'webgpu/destroy-texture! 42', /E_FN_ARG_TYPE_MISMATCH/],
  ['browser', 'webgpu/queue-on-submitted-work-done! 42', /E_FN_ARG_TYPE_MISMATCH/],
  ['browser', 'shared/normalize-error (webgpu/queue-on-submitted-work-done! (raise |device))', /E_ASYNC_INVOCATION_REQUIRES_AWAIT/],
  ['browser', 'calcit.js/js-set (webgpu/create-texture (raise |device) (webgpu/TextureDescriptor :width 4 :height 4 :format |rgba8unorm :usage 6 :depth-or-array-layers None :mip-level-count None :sample-count None :dimension None)) :width 8', /FIELD_READONLY|read-only|not writable/, undefined, true],
  ['node', 'webgpu/destroy-texture! (raise |texture)', /E_TARGET_MISMATCH/, 'js-ffi.webgpu :as webgpu'],
  ['node', 'webgpu/queue-on-submitted-work-done! (raise |device)', /E_TARGET_MISMATCH/, 'js-ffi.webgpu :as webgpu'],
  ['browser', 'canvas-batches/clear-canvas! 42 40 30', /E_FN_ARG_TYPE_MISMATCH/],
  ['browser', 'browser/text-selection 42', /E_FN_ARG_TYPE_MISMATCH/],
  ['browser', 'browser/element-set-pointer-capture! 42 1', /E_FN_ARG_TYPE_MISMATCH/],
  ['browser', 'browser/element-release-pointer-capture! (browser/pointer-capture-element-host (raise |surface)) |id', /E_FN_ARG_TYPE_MISMATCH/],
  ['browser', 'browser/element-has-pointer-capture? (browser/pointer-capture-element-host (raise |surface))', /ARITY_MISMATCH|expected 2 args/],
  ['browser', 'calcit.js/js-set (browser/element-bounding-client-rect (browser/pointer-capture-element-host (raise |surface))) :width 10', /FIELD_READONLY|read-only|not writable/, undefined, true],
  ['node', 'js-ffi.canvas-batches/draw-image-at! (raise |context) (raise |image) 0 0', /E_TARGET_MISMATCH/],
  ['node', 'shared/response-host (shared/fetch-response |http:\/\/127.0.0.1)', /E_ASYNC_INVOCATION_REQUIRES_AWAIT/],
  ['node', 'let ((load shared/fetch-response)) (shared/response-host (load |http:\/\/127.0.0.1))', /E_ASYNC_INVOCATION_REQUIRES_AWAIT/],
  ['node', 'shared/regex-create 42 None', /E_FN_ARG_TYPE_MISMATCH/],
  ['node', 'shared/regex-create |a (Some 42)', /E_FN_ARG_TYPE_MISMATCH/],
  ['node', 'shared/regex-test? |not-a-regex |abc', /E_FN_ARG_TYPE_MISMATCH/],
  ['node', 'shared/regex-test? (shared/regex-create |a None) 42', /E_FN_ARG_TYPE_MISMATCH/],
  ['node', 'shared/regex-match-first 42 (shared/regex-create |a None)', /E_FN_ARG_TYPE_MISMATCH/],
  ['node', 'shared/regex-match-first |abc |not-a-regex', /E_FN_ARG_TYPE_MISMATCH/],
  ['node', 'shared/regex-replace-with 42 (shared/regex-create |a None) (fn (m) |x)', /E_FN_ARG_TYPE_MISMATCH/],
  ['node', 'shared/regex-replace-with |abc |not-a-regex (fn (m) |x)', /E_FN_ARG_TYPE_MISMATCH/],
  ['node', 'shared/regex-replace-with |abc (shared/regex-create |a None) (fn (m) 42)', /E_FN_ARG_TYPE_MISMATCH/],
  ['node', 'calcit.js/js-set (shared/regex-create |a None) :source |b', /FIELD_READONLY|read-only|not writable/, undefined, true],
  ['node', 'shared/promise-settled! (raise |p) 42 (fn (e) &unit)', /E_FN_ARG_TYPE_MISMATCH/],
  ['node', 'shared/decode-uri-component-safe 42', /E_FN_ARG_TYPE_MISMATCH/],
  ['browser', 'browser/style-set-property! 42 |--x |1px', /E_FN_ARG_TYPE_MISMATCH/],
  ['browser', 'browser/style-set-property-priority! (browser/create-element |div) |color |red 42', /E_FN_ARG_TYPE_MISMATCH/],
  ['browser', 'browser/stylesheet-replace-sync! 42 "|.a {}"', /E_FN_ARG_TYPE_MISMATCH/],
  ['browser', 'browser/document-adopt-stylesheet! (browser/create-element |div)', /E_FN_ARG_TYPE_MISMATCH/],
  ['browser', 'browser/dialog-close! (browser/create-element |dialog) 42', /E_FN_ARG_TYPE_MISMATCH/],
  ['browser', 'browser/popover-show! 42', /E_FN_ARG_TYPE_MISMATCH/],
  ['browser', 'browser/set-input-selection-range! (browser/create-element |input) |0 2', /E_FN_ARG_TYPE_MISMATCH/],
  ['browser', 'browser/event-composed-contains? (browser/create-element |div) (browser/create-element |div)', /E_FN_ARG_TYPE_MISMATCH/],
  ['browser', 'browser/element-add-event-listener-opts! (browser/create-element |div) |click (fn (e) &unit) |not-bool false false', /E_FN_ARG_TYPE_MISMATCH/],
  ['node', 'browser/adopted-stylesheets-supported?', /E_TARGET_MISMATCH/, 'js-ffi.browser :as browser'],
  ['node', 'browser/popover-supported?', /E_TARGET_MISMATCH/, 'js-ffi.browser :as browser'],
];
for (const [runtime, expression, diagnostic, extraImport, hostFeature] of cases) {
  const dir = mkdtempSync(join(tmpdir(), 'js-ffi-types-'));
  try {
    const snapshot = join(dir, 'calcit.cirru');
    copyFileSync(new URL('../calcit.cirru', import.meta.url), snapshot);
    copyFileSync(new URL('../deps.cirru', import.meta.url), join(dir, 'deps.cirru'));
    cpSync(fileURLToPath(new URL('../js-ffi-assets', import.meta.url)), join(dir, 'js-ffi-assets'), { recursive: true });
    const target = `js-ffi.${runtime}-test/invalid-call!`;
    const mutate = args => execFileSync(calcitBin, [snapshot, ...args], { cwd: dir, stdio: 'pipe' });
    if (runtime === 'browser') mutate(['edit', 'add-import', 'js-ffi.browser-test', '--code', 'quote $ js-ffi.canvas-batches :as canvas-batches']);
    if (extraImport) mutate(['edit', 'add-import', `js-ffi.${runtime}-test`, '--code', `quote $ ${extraImport}`]);
    mutate(['edit', 'def', target, '--code', `quote $ defn invalid-call! ()\n  do (${expression}) &unit`]);
    const feature = hostFeature ? ' (:features :js-ffi)' : '';
    mutate(['edit', 'schema', target, '--code', `quote $ Fn (-> Unit)${feature}`]);
    const result = spawnSync(calcitBin, [snapshot, '--entry', runtime, '--init-fn', target, '--check-only'], { cwd: dir, encoding: 'utf8' });
    assert.ifError(result.error);
    assert.notEqual(result.status, 0, `Invalid consumer unexpectedly passed: ${expression}`);
    assert.match(result.stdout + result.stderr, diagnostic, `Expected type mismatch for ${expression}`);
  } finally { rmSync(dir, { recursive: true, force: true }); }
}

// The generic predicate must accept distinct concrete input types while
// retaining a Boolean result at every call site.
{
  const dir = mkdtempSync(join(tmpdir(), 'js-ffi-promise-generic-'));
  try {
    const snapshot = join(dir, 'calcit.cirru');
    copyFileSync(new URL('../calcit.cirru', import.meta.url), snapshot);
    copyFileSync(new URL('../deps.cirru', import.meta.url), join(dir, 'deps.cirru'));
    cpSync(fileURLToPath(new URL('../js-ffi-assets', import.meta.url)), join(dir, 'js-ffi-assets'), { recursive: true });
    const target = 'js-ffi.node-test/generic-promise-calls?';
    const mutate = args => execFileSync(calcitBin, [snapshot, ...args], { cwd: dir, stdio: 'pipe' });
    mutate(['edit', 'def', target, '--code', 'quote $ defn generic-promise-calls? ()\n  and\n    not $ shared/promise? 42\n    not $ shared/promise? |text\n    not $ shared/promise? $ {} (:x 1)']);
    mutate(['edit', 'schema', target, '--code', "quote $ Fn (-> Bool)"]);
    const result = spawnSync(calcitBin, [snapshot, '--entry', 'node', '--init-fn', target, '--check-only'], { cwd: dir, encoding: 'utf8' });
    assert.ifError(result.error);
    assert.equal(result.status, 0, result.stdout + result.stderr);
  } finally { rmSync(dir, { recursive: true, force: true }); }
}

// Positive type contracts for browser FontFace / FontFaceSet sync and async APIs.
{
  const dir = mkdtempSync(join(tmpdir(), 'js-ffi-font-face-contract-'));
  try {
    const snapshot = join(dir, 'calcit.cirru');
    copyFileSync(new URL('../calcit.cirru', import.meta.url), snapshot);
    copyFileSync(new URL('../deps.cirru', import.meta.url), join(dir, 'deps.cirru'));
    cpSync(fileURLToPath(new URL('../js-ffi-assets', import.meta.url)), join(dir, 'js-ffi-assets'), { recursive: true });
    const target = 'js-ffi.browser-test/font-face-contract!';
    const mutate = args => execFileSync(calcitBin, [snapshot, ...args], { cwd: dir, stdio: 'pipe' });
    const body = `quote $ defn font-face-contract! ()
  fn-type $ Fn (-> Bool) (:features :js-ffi) (:async)
  let
      desc $ browser/FontFaceDescriptors :style (Some |normal) :weight (Some |400) :stretch None :unicode-range (Some |U+4E2D) :feature-settings None :display (Some |swap)
      f1 $ browser/font-face-create |TestCJK "|url(data:font/ttf;base64,AA==)"
      f2 $ browser/font-face-create |TestCJK "|url(data:font/ttf;base64,AA==)" (Some desc)
      fonts $ browser/document-fonts
      _added $ browser/font-face-set-add! fonts f2
      _loaded $ calcit.js/js-await $ browser/font-face-load! f1
      _set-loaded $ calcit.js/js-await $ browser/font-face-set-load! fonts |16px (Some |中)
      _ready $ calcit.js/js-await $ browser/font-face-set-ready! fonts
      _status $ browser/font-face-status f2
    and
      browser/font-face-set-has? fonts f2
      browser/font-face-set-check? fonts |16px
      browser/font-face-set-check? fonts |16px (Some |中)
      browser/font-face-set-delete! fonts f2`;
    mutate(['edit', 'def', target, '--code', body]);
    mutate(['edit', 'schema', target, '--code', 'quote $ Fn (-> Bool) (:features :js-ffi)']);
    const result = spawnSync(calcitBin, [snapshot, '--entry', 'browser', '--init-fn', target, '--check-only'], { cwd: dir, encoding: 'utf8' });
    assert.ifError(result.error);
    assert.equal(result.status, 0, result.stdout + result.stderr);
  } finally { rmSync(dir, { recursive: true, force: true }); }
}

// Positive type contracts for WebGPU texture creation, external image upload, queue fence, and destroy.
{
  const dir = mkdtempSync(join(tmpdir(), 'js-ffi-webgpu-texture-contract-'));
  try {
    const snapshot = join(dir, 'calcit.cirru');
    copyFileSync(new URL('../calcit.cirru', import.meta.url), snapshot);
    copyFileSync(new URL('../deps.cirru', import.meta.url), join(dir, 'deps.cirru'));
    cpSync(fileURLToPath(new URL('../js-ffi-assets', import.meta.url)), join(dir, 'js-ffi-assets'), { recursive: true });
    const target = 'js-ffi.browser-test/webgpu-texture-contract!';
    const mutate = args => execFileSync(calcitBin, [snapshot, ...args], { cwd: dir, stdio: 'pipe' });
    const body = `quote $ defn webgpu-texture-contract! (device)
  fn-type $ Fn webgpu/DeviceHost (-> Number) (:features :js-ffi) (:async)
  let
      desc $ webgpu/TextureDescriptor :width 16 :height 8 :format |rgba8unorm :usage 6 :depth-or-array-layers None :mip-level-count (Some 1) :sample-count None :dimension (Some |2d)
      tex $ webgpu/create-texture device desc
      img $ browser/image-create
      _upload $ webgpu/copy-external-image-to-texture! device img tex 16 8
      _done $ calcit.js/js-await $ webgpu/queue-on-submitted-work-done! device
      total $ + tex.:width tex.:height tex.:depth-or-array-layers tex.:mip-level-count tex.:sample-count tex.:usage
    webgpu/destroy-texture! tex
    , total`;
    mutate(['edit', 'def', target, '--code', body]);
    mutate(['edit', 'schema', target, '--code', 'quote $ Fn webgpu/DeviceHost (-> Number) (:features :js-ffi)']);
    mutate(['edit', 'def', 'js-ffi.browser-test/check-webgpu-texture!', '--code', 'quote $ defn check-webgpu-texture! ()\n  do webgpu-texture-contract! &unit']);
    mutate(['edit', 'schema', 'js-ffi.browser-test/check-webgpu-texture!', '--code', 'quote $ Fn (-> Unit)']);
    const result = spawnSync(calcitBin, [snapshot, '--entry', 'browser', '--init-fn', 'js-ffi.browser-test/check-webgpu-texture!', '--check-only'], { cwd: dir, encoding: 'utf8' });
    assert.ifError(result.error);
    assert.equal(result.status, 0, result.stdout + result.stderr);
  } finally { rmSync(dir, { recursive: true, force: true }); }
}

// Promise host handles do not prove the type of an awaited payload.
const stringCallback = "Fn String (-> Unit)";
const preciseExecutor = `shared/promise-create $ fn (resolve reject)\n    fn-type $ Fn (${stringCallback}) (${stringCallback}) (-> Unit)\n    resolve |ok\n    , &unit`;
const hostSetup = `let\n      host $ shared/promise-create $ fn (resolve reject)\n        fn-type $ Fn (${stringCallback}) (${stringCallback}) (-> Unit)\n        resolve |ok\n        , &unit`;
const promiseCases = [
  [preciseExecutor + '\n  , &unit', true],
  [preciseExecutor.replace(`(${stringCallback}) (${stringCallback})`, `(${stringCallback}) (Fn (JsNullish JsObject) (-> Unit))`) + '\n  , &unit', true],
  [preciseExecutor.replace('resolve |ok', 'resolve 42') + '\n  , &unit', false],
  [preciseExecutor.replace('resolve |ok', 'reject 42') + '\n  , &unit', false],
  [preciseExecutor.replace(`(${stringCallback}) (${stringCallback})`, `(${stringCallback}) AnyFn`) + '\n  , &unit', false],
  [preciseExecutor.replace(`(${stringCallback}) (${stringCallback})`, `(${stringCallback}) (JsNullish AnyFn)`) + '\n  , &unit', false],
  ["shared/promise-create $ fn (resolve)\n    fn-type $ Fn (" + stringCallback + ") (-> Unit)\n    resolve |ok\n    , &unit\n  , &unit", false],
  ["fn (host)\n    fn-type $ Fn js-ffi.shared/PromiseHost (-> Unit) (:features :js-ffi)\n    shared/promise-observe! host\n      fn (value)\n        fn-type $ Fn js-ffi.shared/PromiseHost (-> Unit) (:features :js-ffi)\n        value .then! $ fn (item) &unit\n        , &unit\n      fn (error) &unit\n  , &unit", false],
  ["shared/promise-observe! |ok\n    fn (value)\n      fn-type $ Fn String (-> Unit)\n      , &unit\n    fn (error) &unit", false],
  ["shared/promise-observe! |ok\n    fn (value) &unit\n    fn (error)\n      fn-type $ Fn String (-> Unit)\n      , &unit", false],
  [hostSetup + "\n    host .then! $ fn (value)\n      fn-type $ Fn String (-> Unit)\n      , &unit\n    , &unit", false, /Method `\.then!` arg 2 expects type `fn\(js-nullish<:js-object>\) -> :unit(?: \(:features[^`]*\))?`/],
  [hostSetup + "\n    host .catch! $ fn (error)\n      fn-type $ Fn String (-> Unit)\n      , &unit\n    , &unit", false, /Method `\.catch!` arg 2 expects type `fn\(js-nullish<:js-object>\) -> :unit(?: \(:features[^`]*\))?`/],
  ["let ((counter (ref 0)))\n    shared/promise-observe! |ok\n      fn (value)\n        fn-type $ Fn (JsNullish JsObject) (-> Unit) (:features :state)\n        swap! counter inc\n        , &unit\n      fn (error) &unit\n  , &unit", true],
  ["shared/promise-observe! |ok\n    fn (value)\n      fn-type $ Fn (JsNullish JsObject) (-> Unit) (:features :io)\n      println |observed\n      , &unit\n    fn (error) &unit\n  , &unit", true],
  ["shared/promise-observe! |ok\n    fn (value) &unit\n    fn (error) &unit\n  , &unit", false, /E_(?:IO|STATE)_FEATURE_REQUIRED/, "(:features :js-ffi)"],
];
for (const [body, accepted, diagnostic = /(?:TYPE_MISMATCH|ARITY_MISMATCH|CALL_ARGUMENT_UNPROVEN)/, features = "(:features :js-ffi :io :state)"] of promiseCases) {
  const dir = mkdtempSync(join(tmpdir(), 'js-ffi-promise-contract-'));
  try {
    const snapshot = join(dir, 'calcit.cirru');
    copyFileSync(new URL('../calcit.cirru', import.meta.url), snapshot);
    copyFileSync(new URL('../deps.cirru', import.meta.url), join(dir, 'deps.cirru'));
    cpSync(fileURLToPath(new URL('../js-ffi-assets', import.meta.url)), join(dir, 'js-ffi-assets'), { recursive: true });
    const target = 'js-ffi.node-test/promise-contract!';
    const mutate = args => execFileSync(calcitBin, [snapshot, ...args], { cwd: dir, stdio: 'pipe' });
    mutate(['edit', 'def', target, '--input-format', 'cirru', '--code', `quote $ defn promise-contract! ()\n  ${body}`]);
    mutate(['edit', 'schema', target, '--code', `quote $ Fn (-> Unit) ${features}`]);
    const result = spawnSync(calcitBin, [snapshot, '--entry', 'node', '--init-fn', target, '--check-only'], { cwd: dir, encoding: 'utf8' });
    assert.ifError(result.error);
    if (accepted) assert.equal(result.status, 0, result.stdout + result.stderr);
    else {
      assert.notEqual(result.status, 0, `Unproven Promise consumer passed: ${body}`);
      assert.match(result.stdout + result.stderr, diagnostic, result.stdout + result.stderr);
    }
  } finally { rmSync(dir, { recursive: true, force: true }); }
}

// Keyboard and mouse events require EventHost, so they flow into EventHost
// parameters without a cast; the reverse direction is rejected above.
{
  const dir = mkdtempSync(join(tmpdir(), 'js-ffi-event-upcast-'));
  try {
    const snapshot = join(dir, 'calcit.cirru');
    copyFileSync(new URL('../calcit.cirru', import.meta.url), snapshot);
    copyFileSync(new URL('../deps.cirru', import.meta.url), join(dir, 'deps.cirru'));
    cpSync(fileURLToPath(new URL('../js-ffi-assets', import.meta.url)), join(dir, 'js-ffi-assets'), { recursive: true });
    const target = 'js-ffi.browser-test/event-upcast!';
    const mutate = args => execFileSync(calcitBin, [snapshot, ...args], { cwd: dir, stdio: 'pipe' });
    mutate(['edit', 'def', target, '--code', 'quote $ defn event-upcast! ()\n  do\n    browser/event-stop-propagation! $ browser/keyboard-event-host $ raise |keyboard\n    browser/event-stop-propagation! $ browser/mouse-event-host $ raise |mouse\n    , &unit']);
    mutate(['edit', 'schema', target, '--code', "quote $ Fn (-> Unit) (:features :js-ffi)"]);
    const result = spawnSync(calcitBin, [snapshot, '--entry', 'browser', '--init-fn', target, '--check-only'], { cwd: dir, encoding: 'utf8' });
    assert.ifError(result.error);
    assert.equal(result.status, 0, result.stdout + result.stderr);
  } finally { rmSync(dir, { recursive: true, force: true }); }
}

// Positive type contracts for WebGPU texture creation, external image upload, queue fence, and destroy.
{
  const dir = mkdtempSync(join(tmpdir(), 'js-ffi-webgpu-texture-contract-'));
  try {
    const snapshot = join(dir, 'calcit.cirru');
    copyFileSync(new URL('../calcit.cirru', import.meta.url), snapshot);
    copyFileSync(new URL('../deps.cirru', import.meta.url), join(dir, 'deps.cirru'));
    cpSync(fileURLToPath(new URL('../js-ffi-assets', import.meta.url)), join(dir, 'js-ffi-assets'), { recursive: true });
    const target = 'js-ffi.browser-test/webgpu-texture-contract!';
    const mutate = args => execFileSync(calcitBin, [snapshot, ...args], { cwd: dir, stdio: 'pipe' });
    const body = `quote $ defn webgpu-texture-contract! (device)
  fn-type $ Fn webgpu/DeviceHost (-> Number) (:features :js-ffi) (:async)
  let
      desc $ webgpu/TextureDescriptor :width 16 :height 8 :format |rgba8unorm :usage 6 :depth-or-array-layers None :mip-level-count (Some 1) :sample-count None :dimension (Some |2d)
      tex $ webgpu/create-texture device desc
      img $ browser/image-create
      _upload $ webgpu/copy-external-image-to-texture! device img tex 16 8
      _done $ calcit.js/js-await $ webgpu/queue-on-submitted-work-done! device
      total $ + tex.:width tex.:height tex.:depth-or-array-layers tex.:mip-level-count tex.:sample-count tex.:usage
    webgpu/destroy-texture! tex
    , total`;
    mutate(['edit', 'def', target, '--code', body]);
    mutate(['edit', 'schema', target, '--code', 'quote $ Fn webgpu/DeviceHost (-> Number) (:features :js-ffi)']);
    mutate(['edit', 'def', 'js-ffi.browser-test/check-webgpu-texture!', '--code', 'quote $ defn check-webgpu-texture! ()\n  do webgpu-texture-contract! &unit']);
    mutate(['edit', 'schema', 'js-ffi.browser-test/check-webgpu-texture!', '--code', 'quote $ Fn (-> Unit)']);
    const result = spawnSync(calcitBin, [snapshot, '--entry', 'browser', '--init-fn', 'js-ffi.browser-test/check-webgpu-texture!', '--check-only'], { cwd: dir, encoding: 'utf8' });
    assert.ifError(result.error);
    assert.equal(result.status, 0, result.stdout + result.stderr);
  } finally { rmSync(dir, { recursive: true, force: true }); }
}

// Invalid typed Canvas consumers are checked without executing host effects.
const invalidCanvas = [
  'context .move-to! |x 2',
  'context .line-to! 1 |y',
  'context .stroke! 42',
  'context .fill! 42',
  'context .arc! |x 0 12 0 3 false',
  'context .arc! 0 0 12 0 3 0',
  'context .bezier-curve-to! 1 2 3 4 5 |bad',
  'context .bezier-curve-to! 1 2 3 4 5',
  'context .close-path! 42',
  'calcit.js/js-set context :stroke-style 42',
  'calcit.js/js-set context :line-width |wide',
  'calcit.js/js-set context :line-cap 42',
  'calcit.js/js-set context :line-join 42',
  'calcit.js/js-set context :miter-limit |eight',
  'context .fill-text! 42 1 2',
  'context .fill-text! |hello |x 2',
  'context .measure-text 42',
  'calcit.js/js-set (context .measure-text |hello) :width 42',
  'calcit.js/js-set context :font 42',
  'calcit.js/js-set context :text-align 42',
  'calcit.js/js-set context :text-baseline 42',
  'calcit.js/js-set context :direction 42',
  'js-ffi.canvas-batches/draw-image-crop! context 42 0 0 1 1 0 0 1 1',
  'js-ffi.canvas-batches/draw-image-crop! context (js-ffi.browser/image-create) |x 0 1 1 0 0 1 1',
  'js-ffi.canvas-batches/draw-image-at! context (js-ffi.browser/image-create) |x 0',
  'js-ffi.canvas-batches/draw-image-sized! context (js-ffi.browser/image-create) 0 0 1',
  'calcit.js/js-set context :global-alpha |half',
  'js-ffi.canvas-batches/offscreen-canvas-create |wide 8',
  'js-ffi.canvas-batches/dom-canvas-create 8 |high',
  'js-ffi.canvas-batches/surface-2d-context 42',
  'js-ffi.canvas-batches/clear-canvas! (js-ffi.canvas-batches/surface-2d-context (js-ffi.canvas-batches/dom-canvas-create 8 8)) 8 8',
  'js-ffi.canvas-batches/draw-surface-at! context (js-ffi.browser/image-create) 0 0',
  'js-ffi.canvas-batches/draw-surface-sized! context (js-ffi.canvas-batches/dom-canvas-create 8 8) 0 0 8',
  'js-ffi.canvas-batches/draw-surface-crop! context (js-ffi.canvas-batches/dom-canvas-create 8 8) |x 0 8 8 0 0 8 8',
];
for (const expression of invalidCanvas) {
  const dir = mkdtempSync(join(tmpdir(), 'js-ffi-canvas-types-'));
  try {
    const snapshot = join(dir, 'calcit.cirru');
    copyFileSync(new URL('../calcit.cirru', import.meta.url), snapshot);
    copyFileSync(new URL('../deps.cirru', import.meta.url), join(dir, 'deps.cirru'));
    cpSync(fileURLToPath(new URL('../js-ffi-assets', import.meta.url)), join(dir, 'js-ffi-assets'), { recursive: true });
    const mutate = args => execFileSync(calcitBin, [snapshot, ...args], { cwd: dir, stdio: 'pipe' });
    const target = 'js-ffi.browser-test/invalid-canvas!';
    mutate(['edit', 'def', target, '--code', `quote $ defn invalid-canvas! (context)\n  do (${expression}) &unit`]);
    mutate(['edit', 'schema', target, '--code', "quote $ Fn js-ffi.canvas-batches/CanvasContextHost (-> Unit) (:features :js-ffi)"]);
    mutate(['edit', 'def', 'js-ffi.browser-test/check-canvas!', '--code', 'quote $ defn check-canvas! ()\n  do invalid-canvas! &unit']);
    mutate(['edit', 'schema', 'js-ffi.browser-test/check-canvas!', '--code', "quote $ Fn (-> Unit)"]);
    const result = spawnSync(calcitBin, [snapshot, '--entry', 'browser', '--init-fn', 'js-ffi.browser-test/check-canvas!', '--check-only'], { cwd: dir, encoding: 'utf8' });
    assert.ifError(result.error);
    assert.notEqual(result.status, 0, `Invalid Canvas consumer passed: ${expression}`);
    assert.match(result.stdout + result.stderr, /(?:TYPE_MISMATCH|ARITY_MISMATCH|FIELD_READONLY|E_JS_FFI_CONTRACT|expects type|expects \d+ args|expected \d+ args)/, expression);
  } finally { rmSync(dir, { recursive: true, force: true }); }
}

// Passing an async definition to a synchronous callback slot must retain the
// invocation contract instead of silently treating its logical Result as sync.
{
  const dir = mkdtempSync(join(tmpdir(), 'js-ffi-async-callback-'));
  try {
    const snapshot = join(dir, 'calcit.cirru');
    copyFileSync(new URL('../calcit.cirru', import.meta.url), snapshot);
    copyFileSync(new URL('../deps.cirru', import.meta.url), join(dir, 'deps.cirru'));
    cpSync(fileURLToPath(new URL('../js-ffi-assets', import.meta.url)), join(dir, 'js-ffi-assets'), { recursive: true });
    const mutate = args => execFileSync(calcitBin, [snapshot, ...args], { cwd: dir, stdio: 'pipe' });
    mutate(['edit', 'def', 'js-ffi.node-test/accept-sync-loader', '--code', 'quote $ defn accept-sync-loader (loader) &unit']);
    mutate(['edit', 'schema', 'js-ffi.node-test/accept-sync-loader', '--code', "quote $ Fn (Fn String (-> (Result js-ffi.shared/ResponseHost js-ffi.shared/JsError))) (-> Unit)"]);
    mutate(['edit', 'def', 'js-ffi.node-test/invalid-call!', '--code', 'quote $ defn invalid-call! ()\n  accept-sync-loader shared/fetch-response']);
    mutate(['edit', 'schema', 'js-ffi.node-test/invalid-call!', '--code', "quote $ Fn (-> Unit)"]);
    const result = spawnSync(calcitBin, [snapshot, '--entry', 'node', '--init-fn', 'js-ffi.node-test/invalid-call!', '--check-only'], { cwd: dir, encoding: 'utf8' });
    assert.ifError(result.error);
    assert.notEqual(result.status, 0, 'Async callback unexpectedly passed a synchronous callback slot');
    assert.match(result.stdout + result.stderr, /E_FN_ARG_TYPE_MISMATCH/);
  } finally { rmSync(dir, { recursive: true, force: true }); }
}

// The response-text wrapper carries the checked async contract while the raw
// trait member remains an opaque Promise-like JsObject.
{
  const dir = mkdtempSync(join(tmpdir(), 'js-ffi-async-method-'));
  try {
    const snapshot = join(dir, 'calcit.cirru');
    copyFileSync(new URL('../calcit.cirru', import.meta.url), snapshot);
    copyFileSync(new URL('../deps.cirru', import.meta.url), join(dir, 'deps.cirru'));
    cpSync(fileURLToPath(new URL('../js-ffi-assets', import.meta.url)), join(dir, 'js-ffi-assets'), { recursive: true });
    const mutate = args => execFileSync(calcitBin, [snapshot, ...args], { cwd: dir, stdio: 'pipe' });
    mutate(['edit', 'def', 'js-ffi.node-test/fake-response', '--code', 'quote $ defn fake-response ()\n  raise |not-executed']);
    mutate(['edit', 'schema', 'js-ffi.node-test/fake-response', '--code', "quote $ Fn (-> js-ffi.shared/ResponseHost)"]);
    mutate(['edit', 'def', 'js-ffi.node-test/invalid-call!', '--code', 'quote $ defn invalid-call! ()\n  shared/normalize-error $ shared/response-text (fake-response)']);
    mutate(['edit', 'schema', 'js-ffi.node-test/invalid-call!', '--code', "quote $ Fn (-> js-ffi.shared/JsError)"]);
    const result = spawnSync(calcitBin, [snapshot, '--entry', 'node', '--init-fn', 'js-ffi.node-test/invalid-call!', '--check-only'], { cwd: dir, encoding: 'utf8' });
    assert.ifError(result.error);
    assert.notEqual(result.status, 0, 'Unawaited response-text unexpectedly passed');
    assert.match(result.stdout + result.stderr, /E_ASYNC_INVOCATION_REQUIRES_AWAIT/);
  } finally { rmSync(dir, { recursive: true, force: true }); }
}

console.log(`Type contracts: ${cases.length + invalidCanvas.length + 2 + promiseCases.filter(([, accepted]) => !accepted).length} invalid consumers rejected`);

// Real event callbacks may update state and perform IO; removing them must
// accept the same callback identity. Pure callbacks remain valid too.
{
  const dir = mkdtempSync(join(tmpdir(), 'js-ffi-effectful-listener-'));
  try {
    const snapshot = join(dir, 'calcit.cirru');
    copyFileSync(new URL('../calcit.cirru', import.meta.url), snapshot);
    copyFileSync(new URL('../deps.cirru', import.meta.url), join(dir, 'deps.cirru'));
    cpSync(fileURLToPath(new URL('../js-ffi-assets', import.meta.url)), join(dir, 'js-ffi-assets'), { recursive: true });
    const target = 'js-ffi.browser-test/effectful-listener-contract!';
    const mutate = args => execFileSync(calcitBin, [snapshot, ...args], { cwd: dir, stdio: 'pipe' });
    const body = `quote $ defn effectful-listener-contract! ()
  let
      *count $ ref 0
      handler $ fn (event)
        fn-type $ Fn browser/EventHost (-> Unit) (:features :io :state :js-ffi)
        reset! *count $ + 1 @*count
        println |event
        , &unit
      pure-handler $ fn (event)
        fn-type $ Fn browser/EventHost (-> Unit)
        , &unit
      element $ browser/create-element |div
    browser/add-event-listener! |click handler
    browser/remove-event-listener! |click handler
    browser/document-add-event-listener! |click handler
    browser/document-remove-event-listener! |click handler
    browser/element-add-event-listener! element |click handler
    browser/element-remove-event-listener! element |click handler
    browser/add-event-listener! |click pure-handler
    browser/remove-event-listener! |click pure-handler
    browser/set-before-unload! handler
    browser/set-before-unload! pure-handler
    , &unit`;
    mutate(['edit', 'def', target, '--code', body]);
    mutate(['edit', 'schema', target, '--code', 'quote $ Fn (-> Unit) (:features :io :state :js-ffi)']);
    const result = spawnSync(calcitBin, [snapshot, '--entry', 'browser', '--init-fn', target, '--check-only'], { cwd: dir, encoding: 'utf8' });
    assert.ifError(result.error);
    assert.equal(result.status, 0, result.stdout + result.stderr);
  } finally { rmSync(dir, { recursive: true, force: true }); }
}

// Positive type contracts for WebGPU texture creation, external image upload, queue fence, and destroy.
{
  const dir = mkdtempSync(join(tmpdir(), 'js-ffi-webgpu-texture-contract-'));
  try {
    const snapshot = join(dir, 'calcit.cirru');
    copyFileSync(new URL('../calcit.cirru', import.meta.url), snapshot);
    copyFileSync(new URL('../deps.cirru', import.meta.url), join(dir, 'deps.cirru'));
    cpSync(fileURLToPath(new URL('../js-ffi-assets', import.meta.url)), join(dir, 'js-ffi-assets'), { recursive: true });
    const target = 'js-ffi.browser-test/webgpu-texture-contract!';
    const mutate = args => execFileSync(calcitBin, [snapshot, ...args], { cwd: dir, stdio: 'pipe' });
    const body = `quote $ defn webgpu-texture-contract! (device)
  fn-type $ Fn webgpu/DeviceHost (-> Number) (:features :js-ffi) (:async)
  let
      desc $ webgpu/TextureDescriptor :width 16 :height 8 :format |rgba8unorm :usage 6 :depth-or-array-layers None :mip-level-count (Some 1) :sample-count None :dimension (Some |2d)
      tex $ webgpu/create-texture device desc
      img $ browser/image-create
      _upload $ webgpu/copy-external-image-to-texture! device img tex 16 8
      _done $ calcit.js/js-await $ webgpu/queue-on-submitted-work-done! device
      total $ + tex.:width tex.:height tex.:depth-or-array-layers tex.:mip-level-count tex.:sample-count tex.:usage
    webgpu/destroy-texture! tex
    , total`;
    mutate(['edit', 'def', target, '--code', body]);
    mutate(['edit', 'schema', target, '--code', 'quote $ Fn webgpu/DeviceHost (-> Number) (:features :js-ffi)']);
    mutate(['edit', 'def', 'js-ffi.browser-test/check-webgpu-texture!', '--code', 'quote $ defn check-webgpu-texture! ()\n  do webgpu-texture-contract! &unit']);
    mutate(['edit', 'schema', 'js-ffi.browser-test/check-webgpu-texture!', '--code', 'quote $ Fn (-> Unit)']);
    const result = spawnSync(calcitBin, [snapshot, '--entry', 'browser', '--init-fn', 'js-ffi.browser-test/check-webgpu-texture!', '--check-only'], { cwd: dir, encoding: 'utf8' });
    assert.ifError(result.error);
    assert.equal(result.status, 0, result.stdout + result.stderr);
  } finally { rmSync(dir, { recursive: true, force: true }); }
}

// Scheduled callbacks can mutate state and perform IO while preserving the
// browser numeric handles and the separate Node timer handle contract.
for (const [entry, calls] of [
  ['browser', 'browser/clear-timeout! $ browser/set-timeout! timeout 1\n    browser/cancel-animation-frame! $ browser/request-animation-frame! frame\n    browser/clear-timeout! $ browser/set-timeout! pure-timeout 1'],
  ['node', 'node/clear-timeout! $ node/set-timeout! timeout 1\n    node/clear-timeout! $ node/set-timeout! pure-timeout 1'],
]) {
  const dir = mkdtempSync(join(tmpdir(), 'js-ffi-effectful-schedule-'));
  try {
    const snapshot = join(dir, 'calcit.cirru');
    copyFileSync(new URL('../calcit.cirru', import.meta.url), snapshot);
    copyFileSync(new URL('../deps.cirru', import.meta.url), join(dir, 'deps.cirru'));
    cpSync(fileURLToPath(new URL('../js-ffi-assets', import.meta.url)), join(dir, 'js-ffi-assets'), { recursive: true });
    const target = `js-ffi.${entry}-test/effectful-schedule-contract!`;
    const mutate = args => execFileSync(calcitBin, [snapshot, ...args], { cwd: dir, stdio: 'pipe' });
    const body = `quote $ defn effectful-schedule-contract! ()
  let
      *count $ ref 0
      timeout $ fn ()
        fn-type $ Fn (-> Unit) (:features :io :state)
        reset! *count $ + 1 @*count
        println |timeout
        , &unit
      pure-timeout $ fn () &unit
      frame $ fn (timestamp)
        fn-type $ Fn Number (-> Unit) (:features :io :state)
        reset! *count $ + 1 @*count
        println timestamp
        , &unit
    ${calls}
    shared/queue-microtask! timeout
    shared/queue-microtask! pure-timeout
    , &unit`;
    mutate(['edit', 'def', target, '--code', body]);
    mutate(['edit', 'schema', target, '--code', 'quote $ Fn (-> Unit) (:features :io :state :js-ffi)']);
    const result = spawnSync(calcitBin, [snapshot, '--entry', entry, '--init-fn', target, '--check-only'], { cwd: dir, encoding: 'utf8' });
    assert.ifError(result.error);
    assert.equal(result.status, 0, result.stdout + result.stderr);
  } finally { rmSync(dir, { recursive: true, force: true }); }
}

// Positive type contracts for 1-arg/2-arg url-create and checked Node Buffer helpers.
{
  const dir = mkdtempSync(join(tmpdir(), 'js-ffi-url-buffer-contract-'));
  try {
    const snapshot = join(dir, 'calcit.cirru');
    copyFileSync(new URL('../calcit.cirru', import.meta.url), snapshot);
    copyFileSync(new URL('../deps.cirru', import.meta.url), join(dir, 'deps.cirru'));
    cpSync(fileURLToPath(new URL('../js-ffi-assets', import.meta.url)), join(dir, 'js-ffi-assets'), { recursive: true });
    const target = 'js-ffi.node-test/url-and-buffer-contract';
    const mutate = args => execFileSync(calcitBin, [snapshot, ...args], { cwd: dir, stdio: 'pipe' });
    const body = `quote $ defn url-and-buffer-contract ()
  let
      u1 $ shared/url-parse |https://news.ycombinator.com/item?id=1
      u2 $ shared/url-parse |/item (Some |https://news.ycombinator.com)
      u3 $ shared/url-create |/item |https://news.ycombinator.com
      b1 $ node/buffer-from-encoding |aGVsbG8= (node/BufferEncoding :base64)
      b2 $ node/buffer-host b1
    and
      node/node-buffer? b2
      not $ node/node-buffer? |text
      = (u1 :host) (u2 :host)
      = (u2 :host) (u3 :host)
      = (node/buffer->string b2) (node/buffer->string-with-encoding b1 (node/BufferEncoding :utf8))`;
    mutate(['edit', 'def', target, '--code', body]);
    mutate(['edit', 'schema', target, '--code', 'quote $ Fn (-> Bool) (:features :js-ffi)']);
    const result = spawnSync(calcitBin, [snapshot, '--entry', 'node', '--init-fn', target, '--check-only'], { cwd: dir, encoding: 'utf8' });
    assert.ifError(result.error);
    assert.equal(result.status, 0, result.stdout + result.stderr);
  } finally { rmSync(dir, { recursive: true, force: true }); }
}

// Positive type contracts for browser FontFace / FontFaceSet sync and async APIs.
{
  const dir = mkdtempSync(join(tmpdir(), 'js-ffi-font-face-contract-'));
  try {
    const snapshot = join(dir, 'calcit.cirru');
    copyFileSync(new URL('../calcit.cirru', import.meta.url), snapshot);
    copyFileSync(new URL('../deps.cirru', import.meta.url), join(dir, 'deps.cirru'));
    cpSync(fileURLToPath(new URL('../js-ffi-assets', import.meta.url)), join(dir, 'js-ffi-assets'), { recursive: true });
    const target = 'js-ffi.browser-test/font-face-contract!';
    const mutate = args => execFileSync(calcitBin, [snapshot, ...args], { cwd: dir, stdio: 'pipe' });
    const body = `quote $ defn font-face-contract! ()
  fn-type $ Fn (-> Bool) (:features :js-ffi) (:async)
  let
      desc $ browser/FontFaceDescriptors :style (Some |normal) :weight (Some |400) :stretch None :unicode-range (Some |U+4E2D) :feature-settings None :display (Some |swap)
      f1 $ browser/font-face-create |TestCJK "|url(data:font/ttf;base64,AA==)"
      f2 $ browser/font-face-create |TestCJK "|url(data:font/ttf;base64,AA==)" (Some desc)
      fonts $ browser/document-fonts
      _added $ browser/font-face-set-add! fonts f2
      _loaded $ calcit.js/js-await $ browser/font-face-load! f1
      _set-loaded $ calcit.js/js-await $ browser/font-face-set-load! fonts |16px (Some |中)
      _ready $ calcit.js/js-await $ browser/font-face-set-ready! fonts
      _status $ browser/font-face-status f2
    and
      browser/font-face-set-has? fonts f2
      browser/font-face-set-check? fonts |16px
      browser/font-face-set-check? fonts |16px (Some |中)
      browser/font-face-set-delete! fonts f2`;
    mutate(['edit', 'def', target, '--code', body]);
    mutate(['edit', 'schema', target, '--code', 'quote $ Fn (-> Bool) (:features :js-ffi)']);
    const result = spawnSync(calcitBin, [snapshot, '--entry', 'browser', '--init-fn', target, '--check-only'], { cwd: dir, encoding: 'utf8' });
    assert.ifError(result.error);
    assert.equal(result.status, 0, result.stdout + result.stderr);
  } finally { rmSync(dir, { recursive: true, force: true }); }
}

// Positive type contracts for WebGPU texture creation, external image upload, queue fence, and destroy.
{
  const dir = mkdtempSync(join(tmpdir(), 'js-ffi-webgpu-texture-contract-'));
  try {
    const snapshot = join(dir, 'calcit.cirru');
    copyFileSync(new URL('../calcit.cirru', import.meta.url), snapshot);
    copyFileSync(new URL('../deps.cirru', import.meta.url), join(dir, 'deps.cirru'));
    cpSync(fileURLToPath(new URL('../js-ffi-assets', import.meta.url)), join(dir, 'js-ffi-assets'), { recursive: true });
    const target = 'js-ffi.browser-test/webgpu-texture-contract!';
    const mutate = args => execFileSync(calcitBin, [snapshot, ...args], { cwd: dir, stdio: 'pipe' });
    const body = `quote $ defn webgpu-texture-contract! (device)
  fn-type $ Fn webgpu/DeviceHost (-> Number) (:features :js-ffi) (:async)
  let
      desc $ webgpu/TextureDescriptor :width 16 :height 8 :format |rgba8unorm :usage 6 :depth-or-array-layers None :mip-level-count (Some 1) :sample-count None :dimension (Some |2d)
      tex $ webgpu/create-texture device desc
      img $ browser/image-create
      _upload $ webgpu/copy-external-image-to-texture! device img tex 16 8
      _done $ calcit.js/js-await $ webgpu/queue-on-submitted-work-done! device
      total $ + tex.:width tex.:height tex.:depth-or-array-layers tex.:mip-level-count tex.:sample-count tex.:usage
    webgpu/destroy-texture! tex
    , total`;
    mutate(['edit', 'def', target, '--code', body]);
    mutate(['edit', 'schema', target, '--code', 'quote $ Fn webgpu/DeviceHost (-> Number) (:features :js-ffi)']);
    mutate(['edit', 'def', 'js-ffi.browser-test/check-webgpu-texture!', '--code', 'quote $ defn check-webgpu-texture! ()\n  do webgpu-texture-contract! &unit']);
    mutate(['edit', 'schema', 'js-ffi.browser-test/check-webgpu-texture!', '--code', 'quote $ Fn (-> Unit)']);
    const result = spawnSync(calcitBin, [snapshot, '--entry', 'browser', '--init-fn', 'js-ffi.browser-test/check-webgpu-texture!', '--check-only'], { cwd: dir, encoding: 'utf8' });
    assert.ifError(result.error);
    assert.equal(result.status, 0, result.stdout + result.stderr);
  } finally { rmSync(dir, { recursive: true, force: true }); }
}


// Positive and negative type contracts for zero-copy TypedArray/ArrayBuffer/DataView hosts and WebGPU bitflags.
{
  const dir = mkdtempSync(join(tmpdir(), 'js-ffi-typed-arrays-bitflags-contract-'));
  try {
    const snapshot = join(dir, 'calcit.cirru');
    copyFileSync(new URL('../calcit.cirru', import.meta.url), snapshot);
    copyFileSync(new URL('../deps.cirru', import.meta.url), join(dir, 'deps.cirru'));
    cpSync(fileURLToPath(new URL('../js-ffi-assets', import.meta.url)), join(dir, 'js-ffi-assets'), { recursive: true });
    const mutate = args => execFileSync(calcitBin, [snapshot, ...args], { cwd: dir, stdio: 'pipe' });
    mutate(['edit', 'add-import', 'js-ffi.browser-test', '--code', 'quote $ js-ffi.typed-arrays :as typed-arrays']);
    const target = 'js-ffi.browser-test/webgpu-typed-arrays-bitflags-contract!';
    const body = `quote $ defn webgpu-typed-arrays-bitflags-contract! (device)
  fn-type $ Fn webgpu/DeviceHost (-> Number) (:features :js-ffi)
  let
      ab $ typed-arrays/alloc-array-buffer 32
      dv $ typed-arrays/data-view ab 0 32
      _ $ dv .set-float32! 0 1.5 true
      f32 $ typed-arrays/float32-view ab 0 4
      sub $ f32 .subarray 0 2
      u16 $ typed-arrays/alloc-uint16 6
      _ $ typed-arrays/uint16-set-at! u16 0 1
      u32 $ typed-arrays/alloc-uint32 4
      u8 $ typed-arrays/alloc-uint8 8
      i32 $ typed-arrays/alloc-int32 2
      buf-usage $ .or webgpu/buffer-usage-vertex webgpu/buffer-usage-copy-dst
      tex-usage $ .or webgpu/texture-usage-copy-dst webgpu/texture-usage-texture-binding
      stage $ .or webgpu/shader-stage-vertex webgpu/shader-stage-fragment
      buf $ webgpu/create-buffer device (typed-arrays/array-buffer-byte-length ab) (.bits buf-usage)
      desc $ webgpu/TextureDescriptor :width 4 :height 4 :format |rgba8unorm :usage (.bits tex-usage) :depth-or-array-layers None :mip-level-count None :sample-count None :dimension None
      tex $ webgpu/create-texture device desc
    webgpu/destroy-buffer! buf
    webgpu/destroy-texture! tex
    + (dv .get-float32 0 true) (typed-arrays/float32-array-at sub 0) (typed-arrays/uint16-at u16 0) (typed-arrays/uint32-at u32 0) (typed-arrays/uint8-at u8 0) (typed-arrays/int32-at i32 0) (.bits stage)`;
    mutate(['edit', 'def', target, '--code', body]);
    mutate(['edit', 'schema', target, '--code', 'quote $ Fn webgpu/DeviceHost (-> Number) (:features :js-ffi)']);
    mutate(['edit', 'def', 'js-ffi.browser-test/check-webgpu-typed-arrays!', '--code', 'quote $ defn check-webgpu-typed-arrays! ()\n  do webgpu-typed-arrays-bitflags-contract! &unit']);
    mutate(['edit', 'schema', 'js-ffi.browser-test/check-webgpu-typed-arrays!', '--code', 'quote $ Fn (-> Unit)']);
    const ok = spawnSync(calcitBin, [snapshot, '--entry', 'browser', '--init-fn', 'js-ffi.browser-test/check-webgpu-typed-arrays!', '--check-only'], { cwd: dir, encoding: 'utf8' });
    assert.ifError(ok.error);
    assert.equal(ok.status, 0, ok.stdout + ok.stderr);

    // Negative type contract: mixing BufferUsage and TextureUsage in .or must be rejected.
    mutate(['edit', 'def', 'js-ffi.browser-test/bad-bitflag-mix!', '--code', 'quote $ defn bad-bitflag-mix! ()\n  .or webgpu/buffer-usage-vertex webgpu/texture-usage-copy-dst']);
    mutate(['edit', 'schema', 'js-ffi.browser-test/bad-bitflag-mix!', '--code', 'quote $ Fn (-> webgpu/BufferUsage)']);
    const bad = spawnSync(calcitBin, [snapshot, '--entry', 'browser', '--init-fn', 'js-ffi.browser-test/bad-bitflag-mix!', '--check-only'], { cwd: dir, encoding: 'utf8' });
    assert.ifError(bad.error);
    assert.notEqual(bad.status, 0, 'Expected mixing BufferUsage and TextureUsage to fail type checking');
  } finally { rmSync(dir, { recursive: true, force: true }); }
}
