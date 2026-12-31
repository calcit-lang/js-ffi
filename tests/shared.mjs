import * as shared from '../js-out/js-ffi.shared.mjs';
import { promise_string as promiseString } from '../js-out/js-ffi.promise-string-example.mjs';
import { observe_string_$x_ as observeString } from '../js-out/js-ffi.observe-string-example.mjs';
import { query_string as queryString } from '../js-out/js-ffi.query-example.mjs';
const errorMessage = value => value.message;
import { option_$o_none_$q_ as isNone, option_$o_some_$q_ as isSome, option_$o_unwrap as unwrap, nil__GT_option as nilToOption } from '../js-out/calcit.core.mjs';
import {
  snapshot_float32 as snapshotFloat32,
  float32_length as float32Length,
  float32_byte_length as float32ByteLength,
  float32_at as float32At,
  float32_copy_range as float32CopyRange,
  alloc_array_buffer as allocArrayBuffer,
  array_buffer_byte_length as arrayBufferByteLength,
  data_view as dataView,
  alloc_float32 as allocFloat32,
  float32_view as float32View,
  float32_array_at as float32ArrayAt,
  float32_array_set_at_$x_ as float32ArraySetAt,
  float32_array_subarray as float32ArraySubarray,
  alloc_uint8 as allocUint8,
  uint8_view as uint8View,
  uint8_at as uint8At,
  uint8_set_at_$x_ as uint8SetAt,
  uint8_subarray as uint8Subarray,
  alloc_uint16 as allocUint16,
  uint16_view as uint16View,
  uint16_at as uint16At,
  uint16_set_at_$x_ as uint16SetAt,
  uint16_subarray as uint16Subarray,
  alloc_uint32 as allocUint32,
  uint32_view as uint32View,
  uint32_at as uint32At,
  uint32_set_at_$x_ as uint32SetAt,
  uint32_subarray as uint32Subarray,
  alloc_int32 as allocInt32,
  int32_view as int32View,
  int32_at as int32At,
  int32_set_at_$x_ as int32SetAt,
  int32_subarray as int32Subarray,
} from '../js-out/js-ffi.typed-arrays.mjs';

/** Create browser-compatible equality/exception assertions with a running count. */
export function assertions() {
  let count = 0;
  return {
    equal(actual, expected, label = '') {
      count++;
      if (!Object.is(actual, expected)) throw new Error(`${label}: expected ${String(expected)}, got ${String(actual)}`);
    },
    throws(fn, pattern) {
      count++;
      try { fn(); } catch (error) {
        if (pattern.test(String(error))) return;
        throw error;
      }
      throw new Error(`Expected exception matching ${pattern}`);
    },
    get count() { return count; },
  };
}

/** Verify compiled shared adapters against native Web APIs in either runtime. */
export async function testShared(a) {
  testCheckedSearchParams(a);
  testTypedRegExp(a);
  // Real host properties must be read once while every error-name branch is preserved.
  for (const [name, expected] of [
    ['TypeError', 'type-error'], ['RangeError', 'range-error'],
    ['NotAllowedError', 'permission'], ['SecurityError', 'permission'],
    ['QuotaExceededError', 'quota'], ['NetworkError', 'network'],
    ['AbortError', 'abort'], ['CustomError', 'unknown'], ['', 'unknown'],
  ]) {
    let nameReads = 0;
    let messageReads = 0;
    const normalized = shared.normalize_error({
      get name() { nameReads++; return name; },
      get message() { messageReads++; return 'original message'; },
    });
    const field = key => normalized[key];
    a.equal(nameReads, 1);
    a.equal(messageReads, 1);
    a.equal(field('name'), name);
    a.equal(field('message'), 'original message');
    a.equal(field('kind').tag, expected);
    if (expected === 'unknown') a.equal(field('kind').fields[0], name);
  }
  const source = new Float32Array([1.25, -2.5, 3]);
  const snapshot = snapshotFloat32(source);
  source[0] = 99;
  a.equal(Object.isFrozen(snapshot), true);
  a.equal(float32Length(snapshot), 3);
  a.equal(float32ByteLength(snapshot), 12);
  a.equal(float32At(snapshot, 0), 1.25);
  a.equal(float32At(snapshot, 1), -2.5);
  const copied = float32CopyRange(snapshot, 1, 2);
  a.equal(copied instanceof Float32Array, true);
  a.equal(copied[0], -2.5);
  copied[0] = 99;
  a.equal(float32At(snapshot, 1), -2.5);
  a.equal(float32CopyRange(snapshot, 3, 0).length, 0);
  a.throws(() => snapshotFloat32([1, 2]), /Float32Array source required/);
  a.throws(() => snapshotFloat32(new Float32Array([Number.NaN])), /non-finite/);
  a.throws(() => snapshotFloat32(new Float32Array([Number.POSITIVE_INFINITY])), /non-finite/);
  a.throws(() => float32Length({}), /snapshot required/);
  a.throws(() => float32At(snapshot, 3), /safe integer/);
  a.throws(() => float32At(snapshot, 0.5), /safe integer/);
  a.throws(() => float32CopyRange(snapshot, 2, 2), /safe integer/);
  if (typeof SharedArrayBuffer !== 'undefined') {
    a.throws(() => snapshotFloat32(new Float32Array(new SharedArrayBuffer(4))), /not a stable snapshot/);
  }
  // Zero-copy ArrayBuffer, DataView, and TypedArray host handles
  const buf = allocArrayBuffer(16);
  a.equal(buf instanceof ArrayBuffer, true);
  a.equal(arrayBufferByteLength(buf), 16);
  a.throws(() => allocArrayBuffer(-1), /nonnegative safe integer/);
  a.throws(() => allocArrayBuffer(1.5), /nonnegative safe integer/);
  a.throws(() => arrayBufferByteLength({}), /ArrayBuffer required/);

  const dv = dataView(buf, 0, 16);
  a.equal(dv instanceof DataView, true);
  dv.setFloat32(0, 3.5, true);
  dv.setUint32(4, 0x01020304, true);
  dv.setInt32(8, -42, true);
  dv.setUint16(12, 65000, true);
  dv.setUint8(14, 200);
  a.equal(dv.getFloat32(0, true), 3.5);
  a.equal(dv.getUint32(4, true), 0x01020304);
  a.equal(dv.getInt32(8, true), -42);
  a.equal(dv.getUint16(12, true), 65000);
  a.equal(dv.getUint8(14), 200);
  a.throws(() => dataView(buf, 12, 8), /exceeds ArrayBuffer/);
  a.throws(() => dataView({}, 0, 4), /ArrayBuffer required/);

  // Zero-copy shared backing buffer across views
  const f32v = float32View(buf, 0, 4);
  a.equal(float32ArrayAt(f32v, 0), 3.5);
  float32ArraySetAt(f32v, 0, -1.25);
  a.equal(dv.getFloat32(0, true), -1.25);
  const f32sub = float32ArraySubarray(f32v, 0, 2);
  a.equal(f32sub.buffer, buf);
  a.equal(float32ArrayAt(f32sub, 0), -1.25);
  a.throws(() => float32View(buf, 2, 1), /aligned to 4 bytes/);
  a.throws(() => float32ArraySetAt(f32v, 0, Number.NaN), /finite/);
  a.throws(() => float32ArrayAt(f32v, 4), /safe integer/);
  a.throws(() => float32ArraySubarray(f32v, 3, 2), /must not exceed/);

  const f32alloc = allocFloat32(3);
  a.equal(f32alloc.length, 3);
  a.equal(f32alloc.byteLength, 12);
  float32ArraySetAt(f32alloc, 2, 7.5);
  a.equal(float32ArrayAt(f32alloc, 2), 7.5);

  const u8 = allocUint8(4);
  uint8SetAt(u8, 1, 255);
  a.equal(uint8At(u8, 1), 255);
  const u8sub = uint8Subarray(u8, 1, 3);
  a.equal(uint8At(u8sub, 0), 255);
  a.equal(u8sub.buffer, u8.buffer);
  const u8v = uint8View(buf, 4, 4);
  a.equal(uint8At(u8v, 0), 0x04);
  a.equal(uint8At(u8v, 3), 0x01);
  a.throws(() => uint8SetAt(u8, 0, 256), /0\.\.255/);
  a.throws(() => uint8SetAt(u8, 0, -1), /0\.\.255/);

  const u16 = allocUint16(3);
  uint16SetAt(u16, 0, 65535);
  a.equal(uint16At(u16, 0), 65535);
  const u16sub = uint16Subarray(u16, 0, 2);
  a.equal(uint16At(u16sub, 0), 65535);
  const u16v = uint16View(buf, 12, 2);
  a.equal(uint16At(u16v, 0), 65000);
  a.throws(() => uint16View(buf, 1, 1), /aligned to 2 bytes/);
  a.throws(() => uint16SetAt(u16, 0, 65536), /0\.\.65535/);

  const u32 = allocUint32(2);
  uint32SetAt(u32, 1, 4294967295);
  a.equal(uint32At(u32, 1), 4294967295);
  const u32sub = uint32Subarray(u32, 1, 2);
  a.equal(uint32At(u32sub, 0), 4294967295);
  const u32v = uint32View(buf, 4, 1);
  a.equal(uint32At(u32v, 0), 0x01020304);
  a.throws(() => uint32SetAt(u32, 0, -1), /0\.\.4294967295/);

  const i32 = allocInt32(2);
  int32SetAt(i32, 0, -2147483648);
  int32SetAt(i32, 1, 2147483647);
  a.equal(int32At(i32, 0), -2147483648);
  a.equal(int32At(i32, 1), 2147483647);
  const i32sub = int32Subarray(i32, 0, 1);
  a.equal(int32At(i32sub, 0), -2147483648);
  const i32v = int32View(buf, 8, 1);
  a.equal(int32At(i32v, 0), -42);
  a.throws(() => int32SetAt(i32, 0, 2147483648), /-2147483648\.\.2147483647/);
  const url = shared.url_create('../路径?q=a%20b#part', 'https://example.com/base/index');
  a.equal(url.href, 'https://example.com/%E8%B7%AF%E5%BE%84?q=a%20b#part');
  a.throws(() => shared.url_create('/', 'invalid base'), /TypeError/);
  // Optional-base url-parse preserves native 1-arg new URL(input) semantics without fake bases.
  const noneBase = nilToOption(null);
  const singleUrl = shared.url_parse('https://news.ycombinator.com/item?id=42#top', noneBase);
  a.equal(singleUrl.host, 'news.ycombinator.com');
  a.equal(singleUrl.href, 'https://news.ycombinator.com/item?id=42#top');
  const singleSnap = shared.url_snapshot(singleUrl);
  a.equal(singleSnap.host, 'news.ycombinator.com');
  a.equal(singleSnap.pathname, '/item');
  const schemelessSlash = shared.url_parse('http:example.com', noneBase);
  a.equal(schemelessSlash.href, 'http://example.com/');
  a.equal(schemelessSlash.host, 'example.com');
  // Contrast with explicit 2-arg call using the same string as base.
  const twoArgSameBase = shared.url_parse('http:example.com', nilToOption('http:example.com'));
  a.equal(twoArgSameBase.href, 'http://example.com/example.com');
  const twoArgRelative = shared.url_parse('../路径?q=a%20b#part', nilToOption('https://example.com/base/index'));
  a.equal(twoArgRelative.href, 'https://example.com/%E8%B7%AF%E5%BE%84?q=a%20b#part');
  a.throws(() => shared.url_parse('/relative-only', noneBase), /TypeError/);
  a.throws(() => shared.url_parse('https://example.com', nilToOption('')), /TypeError/);
  a.throws(() => shared.url_parse('/', nilToOption('invalid base')), /TypeError/);
  const params = shared.search_params_create('?a=1&a=2&empty=');
  a.equal(shared.search_params_size(params), 3);
  a.equal(unwrap(shared.search_params_get(params, 'a')), '1');
  a.equal(unwrap(shared.search_params_get(params, 'empty')), '');
  a.equal(isNone(shared.search_params_get(params, 'missing')), true);
  a.equal(shared.search_params_has_$q_(params, 'a'), true);
  a.equal(shared.search_params_set_$x_(params, 'a', '中文 +&'), undefined);
  a.equal(shared.search_params_size(params), 2);
  a.equal(unwrap(shared.search_params_get(params, 'a')), '中文 +&');
  a.equal(shared.search_params_string(params), 'a=%E4%B8%AD%E6%96%87+%2B%26&empty=');
  a.equal(shared.search_params_delete_$x_(params, 'a'), undefined);
  a.equal(shared.search_params_has_$q_(params, 'a'), false);
  const headers = shared.headers_create();
  a.equal(isNone(shared.headers_get(headers, 'missing')), true);
  a.equal(shared.headers_set_$x_(headers, 'X-Test', ' one '), undefined);
  a.equal(shared.headers_append_$x_(headers, 'x-test', 'two'), undefined);
  a.equal(unwrap(shared.headers_get(headers, 'X-TEST')), 'one, two');
  a.equal(shared.headers_has_$q_(headers, 'x-test'), true);
  a.equal(shared.headers_delete_$x_(headers, 'X-Test'), undefined);
  a.equal(shared.headers_has_$q_(headers, 'x-test'), false);
  a.throws(() => shared.headers_set_$x_(headers, 'bad header', 'x'), /TypeError/);
  const controller = shared.abort_controller_create();
  const signal = shared.abort_signal(controller);
  a.equal(signal, controller.signal);
  a.equal(shared.aborted_$q_(signal), false);
  a.equal(shared.abort_$x_(controller), undefined);
  a.equal(shared.aborted_$q_(signal), true);
  a.equal(shared.abort_$x_(controller), undefined);
  const input = '中文 /?=+&';
  const encoded = shared.encode_uri_component(input);
  a.equal(encoded, '%E4%B8%AD%E6%96%87%20%2F%3F%3D%2B%26');
  a.equal(shared.decode_uri_component(encoded), input);
  a.throws(() => shared.decode_uri_component('%E0%A4'), /URIError/);
  const safeOk = shared.decode_uri_component_safe(encoded);
  a.equal(safeOk.tag, 'ok');
  a.equal(safeOk.fields[0], input);
  const safeErr = shared.decode_uri_component_safe('%E0%A4%A');
  a.equal(safeErr.tag, 'err');
  a.equal(typeof safeErr.fields[0] === 'string' && safeErr.fields[0].length > 0, true);
  const before = Date.now();
  const now = shared.now_ms();
  a.equal(now >= before && now <= Date.now(), true);
  const epoch = shared.date_from_ms(0);
  a.equal(epoch.getTime(), 0);
  a.equal(shared.date_local_string(epoch), new Date(0).toLocaleString());
  a.throws(() => shared.date_from_ms(Number.NaN), /finite in-range timestamp/);
  a.throws(() => shared.date_from_ms(Number.POSITIVE_INFINITY), /finite in-range timestamp/);
  a.throws(() => shared.date_from_ms(8_640_000_000_000_001), /finite in-range timestamp/);
  a.equal(shared.performance_now() >= 0, true);
  let flushed = false;
  a.equal(shared.queue_microtask_$x_(() => { flushed = true; }), undefined);
  a.equal(flushed, false);
  await Promise.resolve();
  a.equal(flushed, true);

  const fulfilled = await new Promise((resolve, reject) => {
    a.equal(shared.promise_observe_$x_('ready', resolve, reject), undefined);
  });
  a.equal(fulfilled, 'ready');
  const rejected = await new Promise((resolve, reject) => {
    shared.promise_observe_$x_(Promise.reject('failed'), reject, resolve);
  });
  a.equal(rejected, 'failed');
  const callbackError = await new Promise((resolve, reject) => {
    shared.promise_observe_$x_('ready', () => { throw new Error('callback failed'); }, resolve);
  });
  a.equal(callbackError.message, 'callback failed');

  // promise-settled!: two-argument .then(ready!, failed!) does NOT route ready! synchronous throws into failed!
  {
    let settledVal = null;
    let failedCalledOnSuccess = false;
    shared.promise_settled_$x_(
      Promise.resolve('settled-ok'),
      val => { settledVal = val; },
      () => { failedCalledOnSuccess = true; },
    );
    await Promise.resolve();
    await Promise.resolve();
    a.equal(settledVal, 'settled-ok');
    a.equal(failedCalledOnSuccess, false);

    let rejectedReason = null;
    let readyCalledOnReject = false;
    shared.promise_settled_$x_(
      Promise.reject(new Error('network-down')),
      () => { readyCalledOnReject = true; },
      err => { rejectedReason = err?.message; },
    );
    await Promise.resolve();
    await Promise.resolve();
    a.equal(readyCalledOnReject, false);
    a.equal(rejectedReason, 'network-down');

    // Crucial distinction from promise-observe!: two-arg .then(ready!, failed!) must NOT attach .catch(failed!)
    // and must NOT route synchronous exceptions thrown inside ready! into failed!.
    let failedCalledOnReadyThrow = false;
    let readyRan = false;
    let thenArity = 0;
    let catchCalls = 0;
    let downstreamError = null;
    const origResolve = Promise.resolve;
    Promise.resolve = function (v) {
      const inner = origResolve.call(Promise, v);
      return {
        then(onFulfilled, onRejected) {
          thenArity = arguments.length;
          inner.then(onFulfilled, onRejected).catch(err => { downstreamError = err; });
          return this;
        },
        catch() {
          catchCalls++;
          return this;
        },
      };
    };
    try {
      shared.promise_settled_$x_(
        'immediate-value',
        () => {
          readyRan = true;
          throw new Error('render-crash-inside-ready');
        },
        () => { failedCalledOnReadyThrow = true; },
      );
    } finally {
      Promise.resolve = origResolve;
    }
    await Promise.resolve();
    await Promise.resolve();
    await Promise.resolve();
    a.equal(thenArity, 2);
    a.equal(catchCalls, 0);
    a.equal(readyRan, true);
    a.equal(failedCalledOnReadyThrow, false);
    a.equal(downstreamError?.message, 'render-crash-inside-ready');
  }

  // Both recipes are compiled Calcit consumers, not handwritten JS substitutes.
  const typed = await new Promise((resolve, reject) => {
    a.equal(observeString(promiseString('typed 中文'), resolve, reject), undefined);
  });
  a.equal(typed, 'typed 中文');
  let accepted = false;
  const decodeError = await new Promise((resolve) => {
    observeString(Promise.resolve(42), () => { accepted = true; }, resolve);
  });
  a.equal(accepted, false);
  a.equal(errorMessage(decodeError).includes('Promise.payload expected String'), true);
  const normalized = await new Promise((resolve) => {
    observeString(Promise.reject(new TypeError('rejected payload')), () => {}, resolve);
  });
  a.equal(errorMessage(normalized), 'rejected payload');
  const thrown = await new Promise((resolve) => {
    observeString(promiseString('ready'), () => { throw new Error('typed callback failed'); }, resolve);
  });
  a.equal(errorMessage(thrown), 'typed callback failed');
  for (const value of [null, undefined]) {
    const nullish = await new Promise((resolve) => {
      observeString(Promise.resolve(value), () => { accepted = true; }, resolve);
    });
    a.equal(errorMessage(nullish).includes('expected String, got nullish'), true);
    a.equal(accepted, false);
  }

  let settled = false;
  const queued = new Promise((resolve, reject) => {
    shared.promise_observe_$x_('queued', value => { settled = true; resolve(value); }, reject);
  });
  a.equal(settled, false);
  a.equal(await queued, 'queued');
  const assimilated = await new Promise((resolve, reject) => {
    shared.promise_observe_$x_({ then(fulfill) { fulfill('thenable'); } }, resolve, reject);
  });
  a.equal(assimilated, 'thenable');
  const thenableError = new Error('then getter failed');
  const rejectedThenable = await new Promise((resolve, reject) => {
    shared.promise_observe_$x_({ get then() { throw thenableError; } }, reject, resolve);
  });
  a.equal(rejectedThenable, thenableError);
  const executorError = new Error('executor failed');
  const thrownExecutor = await new Promise((resolve, reject) => {
    shared.promise_observe_$x_(shared.promise_create(() => { throw executorError; }), reject, resolve);
  });
  a.equal(thrownExecutor, executorError);
}

/** Exercise the compiled adapter and an ordinary Calcit module consumer. */
function testCheckedSearchParams(a) {
  const Original = globalThis.URLSearchParams;
  let constructions = 0;
  let sizeReads = 0;
  let mutations = 0;
  let serializations = 0;
  let host;
  class Params extends Original {
    get size() { sizeReads++; return super.size; }
    set(key, value) { a.equal(this, host); mutations++; return super.set(key, value); }
    toString() { a.equal(this, host); serializations++; return super.toString(); }
  }
  host = Object.freeze(new Params('page=1'));
  const construct = value => {
    globalThis.URLSearchParams = function (query) {
      constructions++;
      a.equal(query, 'page=1');
      return value;
    };
  };
  try {
    construct(host);
    a.equal(shared.search_params_create('page=1'), host);
    a.equal(constructions, 1);
    a.equal(sizeReads, 0, 'shape checks must not invoke field getters');
    a.equal(Object.isFrozen(host), true);
    a.equal(shared.search_params_size(host), 1);
    a.equal(sizeReads, 1);
    a.equal(mutations, 0, 'shape checks must not call methods');
    a.equal(serializations, 0);
    a.equal(queryString('中文 +&'), 'page=1&q=%E4%B8%AD%E6%96%87+%2B%26');
    a.equal(constructions, 2, 'consumer construction is evaluated once');
    a.equal(mutations, 1);
    a.equal(serializations, 1);
    a.equal(unwrap(shared.search_params_get(host, 'q')), '中文 +&');
    a.equal(isNone(shared.search_params_get(host, 'missing')), true);

    // Each declared host name is checked; this is not value/signature decoding.
    for (const name of ['get', 'has', 'set', 'delete', 'forEach', 'toString']) {
      const malformed = new Original('page=1');
      Object.defineProperty(malformed, name, { value: 42 });
      construct(malformed);
      a.throws(() => shared.search_params_create('page=1'), new RegExp(`js-cast .*${name}`));
    }
    construct({ get() {}, has() {}, set() {}, delete() {}, forEach() {}, toString() {} });
    a.throws(() => shared.search_params_create('page=1'), /js-cast .*size/);

    const getterFailure = new Error('method getter failed');
    const malformed = new Original('page=1');
    Object.defineProperty(malformed, 'get', { get() { throw getterFailure; } });
    construct(malformed);
    let captured;
    try { shared.search_params_create('page=1'); } catch (error) { captured = error; }
    a.equal(captured instanceof TypeError, true);
    a.equal(captured.cause, getterFailure);

    const constructorFailure = new Error('constructor failed');
    globalThis.URLSearchParams = function () { throw constructorFailure; };
    captured = undefined;
    try { shared.search_params_create('page=1'); } catch (error) { captured = error; }
    a.equal(captured, constructorFailure, 'constructor exceptions retain identity');
  } finally {
    globalThis.URLSearchParams = Original;
  }
  a.throws(() => shared.search_params_create(Symbol('invalid input')), /TypeError/);
}

/** Exercise typed RegExp construction, testing, and capture-group callback replacement. */
function testTypedRegExp(a) {
  const matchField = (value, name) => value[name];
  const none = nilToOption(null);
  const some = value => nilToOption(value);

  // 0 capture groups + host properties
  const re0 = shared.regex_create('bar', none);
  a.equal(re0.source, 'bar');
  a.equal(re0.flags, '');
  a.equal(re0.global, false);
  a.equal(re0.toString(), '/bar/');
  a.equal(shared.regex_test_$q_(re0, 'foobar'), true);
  a.equal(shared.regex_test_$q_(re0, 'baz'), false);
  a.equal(unwrap(shared.regex_match_first('foo https://例子.test/a\nhttps://b.test', shared.regex_create('https?://\\S+', none))), 'https://例子.test/a');
  a.equal(isNone(shared.regex_match_first('no link', shared.regex_create('https?://\\S+', none))), true);
  a.equal(unwrap(shared.regex_match_first('abc', shared.regex_create('^', none))), '');
  for (const flags of ['g', 'y', 'gy']) {
    const actual = shared.regex_create('a', some(flags));
    const expected = new RegExp('a', flags);
    actual.lastIndex = expected.lastIndex = 1;
    const result = shared.regex_match_first('baab', actual);
    const nativeResult = 'baab'.match(expected);
    a.equal(isNone(result), nativeResult === null);
    if (nativeResult !== null) a.equal(unwrap(result), nativeResult[0]);
    a.equal(actual.lastIndex, expected.lastIndex);
  }
  a.equal(shared.regex_replace_with('foobarbaz', re0, match => {
    a.equal(matchField(match, 'text'), 'bar');
    a.equal(matchField(match, 'groups').length, 0);
    a.equal(matchField(match, 'offset'), 3);
    a.equal(matchField(match, 'input'), 'foobarbaz');
    return 'BAR';
  }), 'fooBARbaz');

  // 1 capture group
  const re1 = shared.regex_create('([0-9]+)', none);
  a.equal(shared.regex_replace_with('id=42', re1, match => {
    const groups = matchField(match, 'groups');
    a.equal(groups.length, 1);
    a.equal(isSome(groups[0]), true);
    a.equal(unwrap(groups[0]), '42');
    return `#${unwrap(groups[0])}`;
  }), 'id=#42');

  // 2 capture groups with optional unmatched group
  const re2 = shared.regex_create('([a-z]+)(-[0-9]+)?', none);
  a.equal(shared.regex_replace_with('item', re2, match => {
    const groups = matchField(match, 'groups');
    a.equal(groups.length, 2);
    a.equal(unwrap(groups[0]), 'item');
    a.equal(isNone(groups[1]), true);
    return `${unwrap(groups[0])}:none`;
  }), 'item:none');

  // 3 capture groups with middle optional group unmatched
  const re3 = shared.regex_create('([a-z]+)(?:-([0-9]+))?:([a-z]+)', none);
  a.equal(shared.regex_replace_with('x:y', re3, match => {
    const groups = matchField(match, 'groups');
    a.equal(groups.length, 3);
    a.equal(unwrap(groups[0]), 'x');
    a.equal(isNone(groups[1]), true);
    a.equal(unwrap(groups[2]), 'y');
    return `${unwrap(groups[0])}/${unwrap(groups[2])}`;
  }), 'x/y');

  // Global /g replacement and Unicode tone characters
  const reGlobal = shared.regex_create('([aoeiuü])(ng?)([→↗↺↘])', some('g'));
  a.equal(reGlobal.global, true);
  a.equal(reGlobal.flags, 'g');
  a.equal(shared.regex_replace_with('shang→ bang↘', reGlobal, match => {
    const groups = matchField(match, 'groups');
    a.equal(groups.length, 3);
    return `${unwrap(groups[0])}[${unwrap(groups[1])}:${unwrap(groups[2])}]`;
  }), 'sha[ng:→] ba[ng:↘]');

  // Named capture groups (both matched and unmatched)
  const reNamed = shared.regex_create('(?<word>[a-z]+)(?<num>[0-9]+)?', some('g'));
  a.equal(shared.regex_replace_with('a1 b', reNamed, match => {
    const groups = matchField(match, 'groups');
    a.equal(groups.length, 2);
    return `${unwrap(groups[0])}:${isSome(groups[1]) ? unwrap(groups[1]) : '_'}`;
  }), 'a:1 b:_');

  // Invalid regex patterns/flags and error propagation from callbacks
  a.throws(() => shared.regex_create('[unclosed', none), /SyntaxError/);
  a.throws(() => shared.regex_create('a', some('z')), /SyntaxError/);
  const boom = new RangeError('callback boom');
  let caught;
  try {
    shared.regex_replace_with('abc', shared.regex_create('b', none), () => { throw boom; });
  } catch (error) {
    caught = error;
  }
  a.equal(caught, boom, 'callback exceptions propagate unchanged');
  a.throws(
    () => shared.regex_replace_with('abc', shared.regex_create('b', none), () => 42),
    /JS FFI contract violation: RegExp\.replacer expected String, got number/,
  );
}
