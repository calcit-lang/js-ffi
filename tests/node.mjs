import { test } from 'node:test';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { createServer } from 'node:http';
import { syncBuiltinESMExports } from 'node:module';
import * as node from '../js-out/js-ffi.node.mjs';
import * as ajax from '../js-out/js-ffi.ajax.mjs';
import { $jsonParseValue as jsonParse, $jsonStringify as jsonStringify } from '../js-out/$runtime.mjs';
import { path_label as pathLabel } from '../js-out/js-ffi.node-test.mjs';
import * as shared from '../js-out/js-ffi.shared.mjs';
import { result_$o_err_$q_ as isErr, result_$o_ok_$q_ as isOk, option_$o_unwrap as unwrap, option_$o_none_$q_ as isNone, option_$o_some_$q_ as isSome, nil__GT_option as nilToOption } from '../js-out/calcit.core.mjs';
import { assertions, testShared } from './shared.mjs';
import { testWebGpuCapabilities } from './webgpu-capabilities.mjs';

const structField = (value, name) => value[name];

test('shared Web API adapters on Node', async () => {
  const a = assertions();
  await testShared(a);
  console.log(`Shared: ${a.count} assertions`);
});

test('WebGPU capability and ownership states on Node', async () => {
  const a = assertions();
  await testWebGpuCapabilities(a);
  console.log(`WebGPU capability: ${a.count} assertions`);
});

test('Node paths, process, UTF-8 files and error boundaries', () => {
  const a = assertions();
  const generated = fs.readFileSync(new URL('../js-out/js-ffi.node.mjs', import.meta.url), 'utf8');
  a.equal(/JS FFI: js-ffi\.node\/path-basename \(calcit:\/\/js-ffi@[^\n]+\/js-ffi\.node\/path-basename\/inline\?hash=/.test(generated), true);
  a.equal(/\(value\) => path\.basename\(value\)/.test(generated), true);
  a.equal(/JS FFI: js-ffi\.node\/path-join/.test(generated), true);
  a.equal(/JS FFI module: calcit:\/\/js-ffi@[^\n]+ alias path\nimport \* as [^\n]+ from "node:path"/.test(generated), true);
  a.equal(node.path_basename('/work/file.txt'), 'file.txt');
  a.equal(node.path_basename('/work/你好.txt'), '你好.txt');
  a.throws(() => node.path_basename(42), /The "path" argument must be of type string/);
  a.equal(pathLabel('/work', '你好.txt'), '你好.txt');
  a.equal(node.path_dirname('/work/file.txt'), '/work');
  a.equal(node.path_extname('archive.tar.gz'), '.gz');
  a.equal(node.path_extname('.env'), '');
  a.equal(node.path_normalize('/work/../data/./x'), path.normalize('/work/../data/./x'));
  a.equal(node.path_resolve('/work', '../data'), path.resolve('/work', '../data'));
  a.equal(node.path_relative('/work', '/work/data/file'), path.relative('/work', '/work/data/file'));
  a.equal(node.path_join('src', 'index.js'), path.join('src', 'index.js'));
  a.equal(node.path_join('/work/../data', '你好.txt'), path.join('/work/../data', '你好.txt'));
  a.throws(() => node.path_join('src', 42), /The "path" argument must be of type string/);
  a.equal(node.path_absolute_$q_('/work'), true);
  a.equal(node.path_absolute_$q_('work'), false);
  a.equal(node.pid(), process.pid);
  a.equal(node.platform(), process.platform);
  a.equal(node.node_version(), process.version);
  a.equal(node.uptime() >= 0, true);
  const root = node.make_temp_dir_$x_(path.join(os.tmpdir(), 'js-ffi-test-'));
  try {
    const dir = path.join(root, 'nested');
    a.equal(node.mkdir_$x_(dir), undefined);
    const file = path.join(dir, 'text.txt');
    a.equal(node.write_text_$x_(file, '你好\n'), undefined);
    a.equal(node.append_text_$x_(file, '🌍\n'), undefined);
    a.equal(node.read_text_$x_(file), '你好\n🌍\n');
    a.equal(node.real_path_$x_(file), fs.realpathSync(file));
    const copy = path.join(dir, 'copy');
    const renamed = path.join(dir, 'renamed');
    a.equal(node.copy_file_$x_(file, copy), undefined);
    a.equal(node.rename_$x_(copy, renamed), undefined);
    a.equal(node.file_exists_$q_(copy), false);
    a.equal(node.read_text_$x_(renamed), '你好\n🌍\n');
    a.throws(() => node.rmdir_$x_(dir), /ENOTEMPTY|EEXIST/);
    a.equal(node.unlink_$x_(file), undefined);
    a.equal(node.unlink_$x_(renamed), undefined);
    a.equal(node.rmdir_$x_(dir), undefined);
    a.throws(() => node.read_text_$x_(file), /ENOENT/);
    a.throws(() => node.unlink_$x_(file), /ENOENT/);
  } finally {
    fs.rmSync(root, { recursive: true, force: true });
  }
  // Verify a wrong host result cannot escape with a concrete String schema.
  const read = fs.readFileSync;
  try {
    fs.readFileSync = () => 42;
    syncBuiltinESMExports();
    a.throws(() => node.read_text_$x_('fixture'), /JS FFI contract violation: fs.readFileSync expected String, got number/);
  } finally {
    fs.readFileSync = read;
    syncBuiltinESMExports();
  }
  console.log(`Node: ${a.count} assertions`);
});

test('node-version reports the actual host member on invalid data', () => {
  const a = assertions();
  const descriptor = Object.getOwnPropertyDescriptor(process, 'version');
  try {
    Object.defineProperty(process, 'version', { ...descriptor, value: 42 });
    a.throws(() => node.node_version(), /JS FFI contract violation: process\.version expected String, got number/);
  } finally {
    Object.defineProperty(process, 'version', descriptor);
  }
});

test('argv-at normalizes missing arguments and rejects invalid host values', () => {
  const a = assertions();
  const original = process.argv;
  try {
    process.argv = ['node', 'app.mjs', 'config.cirru'];
    a.equal(isSome(node.argv_at(2)), true);
    a.equal(unwrap(node.argv_at(2)), 'config.cirru');
    a.equal(isNone(node.argv_at(3)), true);
    a.equal(isNone(node.argv_at(-1)), true);
    process.argv[1.5] = 'not-an-argument';
    a.equal(isNone(node.argv_at(1.5)), true);
    process.argv = ['node', 'app.mjs', 42];
    a.throws(() => node.argv_at(2), /JS FFI contract violation: process\.argv\[index\] expected String, got number/);
  } finally {
    process.argv = original;
  }
});

test('Node timers return opaque handles and can be cancelled', async () => {
  const a = assertions();
  let callbacks = 0;
  const fired = new Promise(resolve => {
    const handle = node.set_timeout_$x_(() => {
      callbacks += 1;
      resolve();
    }, 1);
    a.equal(typeof handle, 'object');
    a.equal(handle.constructor.name, 'Timeout');
  });
  await fired;
  a.equal(callbacks, 1);

  const cancelled = node.set_timeout_$x_(() => { callbacks += 1; }, 20);
  a.equal(node.clear_timeout_$x_(cancelled), undefined);
  await new Promise(resolve => setTimeout(resolve, 40));
  a.equal(callbacks, 1);
});

test('Node intervals return opaque handles and stop after cancellation', async () => {
  const a = assertions();
  let callbacks = 0;
  let handle;
  await new Promise((resolve, reject) => {
    const guard = setTimeout(() => {
      node.clear_interval_$x_(handle);
      reject(new Error('Node interval did not fire twice'));
    }, 1000);
    handle = node.set_interval_$x_(() => {
      callbacks += 1;
      if (callbacks === 2) {
        node.clear_interval_$x_(handle);
        clearTimeout(guard);
        resolve();
      }
    }, 5);
    a.equal(typeof handle, 'object');
    a.equal(handle.constructor.name, 'Timeout');
  });
  await new Promise(resolve => setTimeout(resolve, 30));
  a.equal(callbacks, 2);
  a.equal(node.clear_interval_$x_(handle), undefined);
});

test('checked async fetch, Response body and filesystem adapters', async () => {
  const a = assertions();
  const unhandled = [];
  const onUnhandled = reason => unhandled.push(reason);
  process.on('unhandledRejection', onUnhandled);
  const server = createServer((_request, response) => {
    response.writeHead(200, { 'content-type': 'text/plain; charset=utf-8' });
    response.end('本地响应\n');
  });
  try {
    await new Promise(resolve => server.listen(0, '127.0.0.1', resolve));
    const address = server.address();
    const url = `http://127.0.0.1:${address.port}/body`;
    try {
      const fetched = await shared.fetch_response(url);
      a.equal(isOk(fetched), true);
      const response = fetched.fields[0];
      const body = await shared.response_text(response);
      a.equal(isOk(body), true);
      a.equal(body.fields[0], '本地响应\n');
      const consumed = await shared.response_text(response);
      a.equal(isErr(consumed), true);

      const syncThrow = await shared.response_text({ text() { throw new Error('sync body failure'); } });
      a.equal(isErr(syncThrow), true);
      const rejected = await shared.response_text({ text() { return Promise.reject(new Error('async body failure')); } });
      a.equal(isErr(rejected), true);

      a.throws(() => shared.response_host({ text() {} }), /Response\.headers expected Object, got nullish/);
      a.throws(() => shared.response_host({
        status: 200,
        statusText: 'OK',
        ok: true,
        url,
        redirected: false,
        bodyUsed: false,
        text() {},
        headers: {},
      }), /Response\.headers\.get expected Function, got nullish/);

      const fallback = shared.normalize_error({});
      a.equal(structField(fallback, 'name'), 'Error');
      a.equal(structField(fallback, 'message'), '[object Object]');
      const partial = shared.normalize_error({ name: 'CustomError', message: null });
      a.equal(structField(partial, 'name'), 'CustomError');
      a.equal(structField(partial, 'message'), '[object Object]');

      const root = node.make_temp_dir_$x_(path.join(os.tmpdir(), 'js-ffi-async-'));
      try {
        const file = path.join(root, 'text.txt');
        a.equal(isOk(await node.write_text_async_$x_(file, '异步文件\n')), true);
        const read = await node.read_text_async_$x_(file);
        a.equal(isOk(read), true);
        a.equal(read.fields[0], '异步文件\n');
        a.equal(isErr(await node.read_text_async_$x_(path.join(root, 'missing.txt'))), true);
      } finally {
        fs.rmSync(root, { recursive: true, force: true });
      }
    } finally {
      await new Promise((resolve, reject) => server.close(error => error ? reject(error) : resolve()));
    }
    a.equal(isErr(await shared.fetch_response(url)), true);
    await new Promise(resolve => setImmediate(resolve));
    a.equal(unhandled.length, 0);
    console.log(`Async Node: ${a.count} assertions`);
  } finally {
    process.off('unhandledRejection', onUnhandled);
  }
});

test('shared fetch-request sends method, headers and optional body', async () => {
  const a = assertions();
  const postMethod = Object.freeze({ __enum: 'js-ffi.shared/HttpMethod', tag: 'post', fields: [] });
  const server = createServer((request, response) => {
    let body = '';
    request.on('data', chunk => { body += chunk; });
    request.on('end', () => {
      response.writeHead(200, { 'content-type': 'text/plain; charset=utf-8' });
      response.end(`${request.method}:${request.headers['x-test'] || ''}:${body}`);
    });
  });
  try {
    await new Promise(resolve => server.listen(0, '127.0.0.1', resolve));
    const url = `http://127.0.0.1:${server.address().port}/echo`;
    const headers = shared.headers_create();
    a.equal(shared.headers_set_$x_(headers, 'X-Test', 'yes'), undefined);
    const withBody = await shared.fetch_request(url, postMethod, headers, nilToOption('payload'));
    a.equal(isOk(withBody), true);
    const body = await shared.response_text(withBody.fields[0]);
    a.equal(isOk(body), true);
    a.equal(body.fields[0], 'POST:yes:payload');
    const withoutBody = await shared.fetch_request(url, postMethod, headers, nilToOption(null));
    a.equal(isOk(withoutBody), true);
    const empty = await shared.response_text(withoutBody.fields[0]);
    a.equal(empty.fields[0], 'POST:yes:');
    console.log(`Fetch request: ${a.count} assertions`);
  } finally {
    await new Promise(resolve => server.close(resolve));
  }
});

test('Node HTTP client helpers', async () => {
  const a = assertions();
  const server = node.http_create_server((request, response) => {
    response.setHeader('X-Test', 'ok');
    response.end('client-body');
  });
  await new Promise((resolve) => node.server_listen_$x_(server, 0, '127.0.0.1', () => resolve()));
  try {
    const port = server.address().port;
    const result = await new Promise((resolve) => {
      node.http_get_$x_(`http://127.0.0.1:${port}/`, (response) => {
        const header = node.response_header(response, 'x-test');
        node.response_body_text(response, (text) => resolve({ text, header }));
      });
    });
    a.equal(result.text, 'client-body');
    a.equal(isSome(result.header), true);
    a.equal(unwrap(result.header), 'ok');
  } finally {
    node.server_close_$x_(server);
  }
  a.equal(isNone(node.response_header({ headers: {} }, 'missing')), true);
  console.log(`Node http client: ${a.count} assertions`);
});

test('Node HTTP server, request header and timers', async () => {
  const a = assertions();
  const server = node.http_create_server((request, response) => {
    response.setHeader('X-Test', 'yes');
    response.end('hello-http');
  });
  await new Promise((resolve, reject) => {
    try {
      node.server_listen_$x_(server, 0, '127.0.0.1', () => resolve());
    } catch (error) { reject(error); }
  });
  try {
    const port = server.address().port;
    const response = await fetch(`http://127.0.0.1:${port}/`);
    a.equal(await response.text(), 'hello-http');
    a.equal(response.headers.get('x-test'), 'yes');
  } finally {
    node.server_close_$x_(server);
  }
  const echoServer = node.http_create_server((request, response) => {
    node.request_body_text(request, nilToOption((text) => response.end(`echo:${text}`)));
  });
  await new Promise((resolve) => node.server_listen_$x_(echoServer, 0, '127.0.0.1', () => resolve()));
  const echoPort = echoServer.address().port;
  const posted = await fetch(`http://127.0.0.1:${echoPort}/`, { method: 'POST', body: 'payload' });
  a.equal(await posted.text(), 'echo:payload');
  node.server_close_$x_(echoServer);
  const headerValue = node.request_header({ headers: { 'content-type': 'text/plain' } }, 'content-type');
  a.equal(isSome(headerValue), true);
  a.equal(unwrap(headerValue), 'text/plain');
  a.equal(isNone(node.request_header({ headers: {} }, 'missing')), true);
  await new Promise(resolve => node.set_timeout_$x_(() => resolve(), 5));
  a.equal(shared.console_clear_$x_(), undefined);
  console.log(`Node http: ${a.count} assertions`);
});

test('shared search-params->map and promise-create', async () => {
  const a = assertions();
  const params = shared.search_params_create('a=1&b=2&a=3');
  const mapped = shared.search_params__GT_map(params);
  a.equal(mapped.get('a'), '3');
  a.equal(mapped.get('b'), '2');
  const pairs = shared.search_params__GT_pairs(params);
  a.equal(JSON.stringify(pairs), JSON.stringify([['a', '1'], ['b', '2'], ['a', '3']]));
  const created = await new Promise((resolve) => {
    shared.promise_observe_$x_(shared.promise_create((res) => res('created-value')), (value) => resolve(value), () => resolve('rejected'));
  });
  a.equal(created, 'created-value');
  const rejected = await new Promise((resolve) => {
    shared.promise_observe_$x_(shared.promise_create((_res, rej) => rej('boom')), () => resolve('resolved'), (error) => resolve(`rejected:${error}`));
  });
  a.equal(rejected, 'rejected:boom');
  console.log(`Shared query/promise: ${a.count} assertions`);
});

test('shared promise? detects real promises and rejects plain values', () => {
  const a = assertions();
  a.equal(shared.promise_$q_(Promise.resolve(1)), true);
  a.equal(shared.promise_$q_(new Promise(() => {})), true);
  a.equal(shared.promise_$q_(42), false);
  a.equal(shared.promise_$q_('text'), false);
  a.equal(shared.promise_$q_(null), false);
  a.equal(shared.promise_$q_({}), false);
  a.equal(shared.promise_$q_({ then: () => {} }), false);
  console.log(`Promise predicate: ${a.count} assertions`);
});

test('shared response-json parses object bodies', async () => {
  const a = assertions();
  const server = createServer((_request, response) => {
    response.writeHead(200, { 'content-type': 'application/json' });
    response.end('{"ok":true,"n":1}');
  });
  try {
    await new Promise(resolve => server.listen(0, '127.0.0.1', resolve));
    const url = `http://127.0.0.1:${server.address().port}/json`;
    const fetched = await shared.fetch_response(url);
    a.equal(isOk(fetched), true);
    const parsed = await shared.response_json(fetched.fields[0]);
    a.equal(isOk(parsed), true);
    a.equal(parsed.fields[0].ok, true);
    a.equal(parsed.fields[0].n, 1);
    console.log(`Response json: ${a.count} assertions`);
  } finally {
    await new Promise(resolve => server.close(resolve));
  }
});

test('shared console-host exposes the host console for method calls', () => {
  const a = assertions();
  a.equal(shared.console_host(), console);
  console.log(`Console host: ${a.count} assertions`);
});

test('shared console-info forwards one typed String and returns Unit', () => {
  const a = assertions();
  const originalInfo = console.info;
  const calls = [];
  console.info = (...args) => calls.push(args);
  try {
    a.equal(shared.console_info_$x_('ready'), undefined);
    a.equal(calls.length, 1);
    a.equal(calls[0].length, 1);
    a.equal(calls[0][0], 'ready');
  } finally {
    console.info = originalInfo;
  }
  console.log(`Console info: ${a.count} assertions`);
});

test('shared console adapters reuse the typed ConsoleHost boundary', () => {
  const a = assertions();
  const methods = ['clear', 'error', 'log', 'warn'];
  const originals = Object.fromEntries(methods.map((method) => [method, console[method]]));
  const calls = [];
  for (const method of methods) console[method] = (...args) => calls.push([method, args]);
  try {
    a.equal(shared.console_clear_$x_(), undefined);
    a.equal(shared.console_error_$x_('failed'), undefined);
    a.equal(shared.console_log_$x_('ready'), undefined);
    a.equal(shared.console_warn_$x_('deprecated'), undefined);
    a.equal(JSON.stringify(calls), JSON.stringify([
      ['clear', []],
      ['error', ['failed']],
      ['log', ['ready']],
      ['warn', ['deprecated']],
    ]));
  } finally {
    for (const method of methods) console[method] = originals[method];
  }
  console.log(`Console adapters: ${a.count} assertions`);
});

test('Node env-get and env-or share the typed process.env boundary', () => {
  const a = assertions();
  a.equal(isNone(node.env_get('JS_FFI_MISSING_KEY')), true);
  a.equal(node.env_or('JS_FFI_MISSING_KEY', 'fallback'), 'fallback');
  process.env.JS_FFI_TEST_KEY = '值';
  try {
    a.equal(unwrap(node.env_get('JS_FFI_TEST_KEY')), '值');
    a.equal(node.env_or('JS_FFI_TEST_KEY', 'fallback'), '值');
  } finally {
    delete process.env.JS_FFI_TEST_KEY;
  }
  console.log(`Node env: ${a.count} assertions`);
});

test('Node import.meta and Buffer adapters', () => {
  const a = assertions();
  a.equal(node.import_meta_url().includes('js-ffi.node.mjs'), true);
  const buffer = node.buffer_from_string('你好');
  a.equal(node.buffer__GT_string(buffer), '你好');

  // Checked predicate and external Node Buffer adaptation without js-cast.
  const external = Buffer.from('hello 🌍', 'utf8');
  const empty = Buffer.alloc(0);
  a.equal(node.node_buffer_$q_(external), true);
  a.equal(node.node_buffer_$q_(empty), true);
  a.equal(node.node_buffer_$q_(new Uint8Array([1, 2, 3])), false);
  a.equal(node.node_buffer_$q_({ toString() { return 'fake'; }, length: 4 }), false);
  a.equal(node.node_buffer_$q_('hello'), false);
  a.equal(node.node_buffer_$q_(42), false);
  a.equal(node.node_buffer_$q_(null), false);
  a.equal(node.node_buffer_$q_(undefined), false);

  const hosted = node.buffer_host(external);
  a.equal(hosted, external, 'buffer-host preserves Buffer identity');
  a.equal(node.buffer__GT_string(hosted), 'hello 🌍');
  a.equal(node.buffer__GT_string(node.buffer_host(empty)), '');

  // Preserve native Buffer.toString('utf8') semantics for BOM and malformed bytes (not TextDecoder).
  const withBom = Buffer.from([0xef, 0xbb, 0xbf, 0x61]);
  a.equal(node.buffer__GT_string(node.buffer_host(withBom)), withBom.toString('utf8'));
  a.equal(node.buffer__GT_string(node.buffer_host(withBom)), '\ufeffa');
  const malformed = Buffer.from([0xff, 0xfe]);
  a.equal(node.buffer__GT_string(node.buffer_host(malformed)), malformed.toString('utf8'));
  a.equal(node.buffer__GT_string(node.buffer_host(malformed)), '\ufffd\ufffd');

  // Reject non-Buffer inputs cleanly at the boundary.
  a.throws(() => node.buffer_host(new Uint8Array([1, 2, 3])), /JS FFI contract violation: Node\.Buffer expected Buffer, got object/);
  a.throws(() => node.buffer_host({ toString() { return 'fake'; }, length: 4 }), /JS FFI contract violation: Node\.Buffer expected Buffer, got object/);
  a.throws(() => node.buffer_host('hello'), /JS FFI contract violation: Node\.Buffer expected Buffer, got string/);
  a.throws(() => node.buffer_host(42), /JS FFI contract violation: Node\.Buffer expected Buffer, got number/);
  a.throws(() => node.buffer_host(null), /JS FFI contract violation: Node\.Buffer expected Buffer, got nullish/);
  a.throws(() => node.buffer_host(undefined), /JS FFI contract violation: Node\.Buffer expected Buffer, got nullish/);

  // Typed BufferEncoding helpers preserve native Buffer.from / Buffer.toString semantics.
  const enc = tag => Object.freeze({ __enum: 'js-ffi.node/BufferEncoding', tag, fields: [] });
  const sampleText = '你好 🌍\nline2';
  const base64Payload = Buffer.from(sampleText, 'utf8').toString('base64');
  const fromBase64 = node.buffer_from_encoding(base64Payload, enc('base64'));
  a.equal(node.node_buffer_$q_(fromBase64), true);
  a.equal(node.buffer__GT_string(fromBase64), sampleText);
  a.equal(node.buffer__GT_string_with_encoding(fromBase64, enc('base64')), base64Payload);
  a.equal(node.buffer__GT_string_with_encoding(fromBase64, enc('hex')), Buffer.from(sampleText, 'utf8').toString('hex'));
  a.equal(node.buffer__GT_string(node.buffer_from_encoding(Buffer.from(sampleText, 'utf8').toString('hex'), enc('hex'))), sampleText);
  a.equal(node.buffer__GT_string(node.buffer_from_encoding(Buffer.from(sampleText, 'utf8').toString('base64url'), enc('base64url'))), sampleText);
  a.equal(node.buffer__GT_string_with_encoding(node.buffer_from_encoding('abc', enc('ascii')), enc('ascii')), 'abc');
  a.equal(node.buffer__GT_string_with_encoding(node.buffer_from_encoding('é', enc('latin1')), enc('latin1')), 'é');
  a.equal(node.buffer__GT_string_with_encoding(node.buffer_from_encoding('你好', enc('utf16le')), enc('utf16le')), '你好');
  console.log(`Node FFI basics: ${a.count} assertions`);
});

test('js-ffi.ajax JSON requests, error envelopes, invalid JSON, and network errors', async () => {
  const a = assertions();
  const server = createServer((req, res) => {
    const chunks = [];
    req.on('data', chunk => chunks.push(chunk));
    req.on('end', () => {
      const body = Buffer.concat(chunks).toString('utf8');
      if (req.url === '/ok') {
        res.writeHead(200, { 'content-type': 'application/json' });
        res.end(JSON.stringify({ method: req.method, accept: req.headers.accept ?? '', contentType: req.headers['content-type'] ?? '', body }));
      } else if (req.url === '/err') {
        res.writeHead(401, { 'content-type': 'application/json' });
        res.end(JSON.stringify({ ok: false, error: { code: 'unauthorized', message: 'Login required' } }));
      } else if (req.url === '/bad-json') {
        res.writeHead(200, { 'content-type': 'application/json' });
        res.end('{broken');
      } else {
        res.writeHead(404, { 'content-type': 'text/plain' });
        res.end('Not found');
      }
    });
  });
  await new Promise(resolve => server.listen(0, '127.0.0.1', resolve));
  const { port } = server.address();
  const base = `http://127.0.0.1:${port}`;
  const unwrapOk = result => {
    a.equal(isOk(result), true);
    return result.fields[0];
  };
  const unwrapErr = result => {
    a.equal(isErr(result), true);
    return result.fields[0];
  };
  const toJson = value => unwrapOk(jsonParse(JSON.stringify(value)));
  try {
    const getRes = await new Promise(resolve => ajax.get_json_$x_(`${base}/ok`, resolve));
    const getObj = JSON.parse(jsonStringify(unwrapOk(getRes)));
    a.equal(getObj.method, 'GET');
    a.equal(getObj.accept, 'application/json');

    const postRes = await new Promise(resolve => ajax.post_json_$x_(`${base}/ok`, toJson({ title: 'Pumila' }), resolve));
    const postObj = JSON.parse(jsonStringify(unwrapOk(postRes)));
    a.equal(postObj.method, 'POST');
    a.equal(postObj.contentType, 'application/json');
    a.equal(JSON.parse(postObj.body).title, 'Pumila');

    const putRes = await new Promise(resolve => ajax.put_json_$x_(`${base}/ok`, toJson({ id: 1 }), resolve));
    a.equal(JSON.parse(jsonStringify(unwrapOk(putRes))).method, 'PUT');

    const patchRes = await new Promise(resolve => ajax.patch_json_$x_(`${base}/ok`, toJson({ done: true }), resolve));
    a.equal(JSON.parse(jsonStringify(unwrapOk(patchRes))).method, 'PATCH');

    const delRes = await new Promise(resolve => ajax.delete_json_$x_(`${base}/ok`, resolve));
    a.equal(JSON.parse(jsonStringify(unwrapOk(delRes))).method, 'DELETE');

    const errRes = await new Promise(resolve => ajax.get_json_$x_(`${base}/err`, resolve));
    const apiErr = unwrapErr(errRes);
    a.equal(structField(apiErr, 'status'), 401);
    a.equal(structField(apiErr, 'code'), 'unauthorized');
    a.equal(structField(apiErr, 'message'), 'Login required');

    const badRes = await new Promise(resolve => ajax.get_json_$x_(`${base}/bad-json`, resolve));
    const badErr = unwrapErr(badRes);
    a.equal(structField(badErr, 'status'), 0);
    a.equal(structField(badErr, 'code'), 'invalid_json');
    a.equal(structField(badErr, 'raw-body'), '{broken');

    const netRes = await new Promise(resolve => ajax.get_json_$x_('http://127.0.0.1:1/unreachable', resolve));
    const netErr = unwrapErr(netRes);
    a.equal(structField(netErr, 'status'), 0);
    a.equal(structField(netErr, 'code'), 'network_error');
  } finally {
    await new Promise(resolve => server.close(resolve));
  }
  console.log(`Ajax: ${a.count} assertions`);
});
