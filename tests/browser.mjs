import { query_string } from '../js-out/js-ffi.query-example.mjs';
import { listen } from '../js-out/js-ffi.listen-example.mjs';
import * as browser from '../js-out/js-ffi.browser.mjs';
import * as shared from '../js-out/js-ffi.shared.mjs';
import { option_$o_none_$q_ as isNone, option_$o_unwrap as unwrap, result_$o_err_$q_ as isErr, result_$o_ok_$q_ as isOk } from '../js-out/calcit.core.mjs';
import { assertions, testShared } from './shared.mjs';
import { testWebGpu, smokeWebGpu } from './webgpu.mjs';
import { fill_solid_rect_$x_ as fillSolidRect } from '../js-out/js-ffi.canvas-batches.mjs';
import { testWebGpuCapabilities } from './webgpu-capabilities.mjs';
import { testCalcitWebGpuCapabilities } from './webgpu-calcit-capabilities.mjs';
import { probe_device_$x_ as probeCalcitWebGpuDevice } from '../js-out/js-ffi.webgpu-capabilities.mjs';
import { clear_canvas_$x_ as clearCanvas } from '../js-out/js-ffi.canvas-batches.mjs';
import { canvas_card as canvasCard } from '../js-out/js-ffi.canvas-example.mjs';
import { testCanvasPath } from './canvas-path.mjs';
import { testCanvasFilledPath } from './canvas-filled-path.mjs';
import { testCanvasText } from './canvas-text.mjs';
import { testCanvasImage } from './canvas-image.mjs';
import { cast_element_host } from '../js-out/js-ffi.browser-test.mjs';

/** Exercise shared and browser adapters in a real page and return the test summary. */
export async function run() {
  const a = assertions();
  // Exercise the actual Calcit js-cast lowering, not only unsafe host helpers.
  for (const tag of ['canvas', 'div', 'input', 'textarea']) {
    const element = document.createElement(tag);
    a.equal(cast_element_host(element), element);
    if (tag === 'input' || tag === 'textarea') {
      a.equal(browser.element_set_value_$x_(element, 'typed value'), undefined);
      a.equal(element.value, 'typed value');
      a.equal(browser.element_set_placeholder_$x_(element, 'typed hint'), undefined);
      a.equal(element.placeholder, 'typed hint');
    } else {
      a.throws(() => browser.element_set_value_$x_(element, 'rejected'), /missing field "value"/);
      a.throws(() => browser.element_set_placeholder_$x_(element, 'rejected'), /missing field "placeholder"/);
      a.equal('placeholder' in element, false);
      a.equal('value' in element, false);
    }
  }
  // Real HTML innerText reflects CSS visibility and line breaks; non-HTML SVG elements stay rejected.
  const innerTextHost = document.createElement('div');
  const visibleSpan = document.createElement('span');
  visibleSpan.textContent = 'visible';
  const hiddenSpan = document.createElement('span');
  hiddenSpan.style.display = 'none';
  hiddenSpan.textContent = 'hidden';
  innerTextHost.append(visibleSpan, hiddenSpan);
  document.body.appendChild(innerTextHost);
  try {
    a.equal(innerTextHost.textContent, 'visiblehidden');
    a.equal(browser.element_inner_text(innerTextHost), 'visible');
    a.equal(browser.element_set_inner_text_$x_(innerTextHost, 'first\nsecond'), undefined);
    a.equal(innerTextHost.querySelectorAll('br').length, 1);
    a.equal(browser.element_inner_text(innerTextHost), 'first\nsecond');
    a.equal(browser.element_set_inner_text_$x_(innerTextHost, ''), undefined);
    a.equal(browser.element_inner_text(innerTextHost), '');
  } finally {
    innerTextHost.remove();
  }
  const svgElement = document.createElementNS('http://www.w3.org/2000/svg', 'svg');
  a.throws(() => browser.element_inner_text(svgElement), /element\.innerText expected String/);
  a.throws(() => browser.element_set_inner_text_$x_(svgElement, 'rejected'), /missing field "innerText"/);
  a.equal('innerText' in svgElement, false);
  a.throws(() => browser.element_inner_text({ innerText: 42 }), /element\.innerText expected String/);
  const scrollElement = document.createElement('div');
  scrollElement.style.cssText = 'height:40px;overflow:auto;';
  const scrollContent = document.createElement('div');
  scrollContent.style.height = '320px';
  scrollElement.appendChild(scrollContent);
  document.body.appendChild(scrollElement);
  try {
    a.equal(browser.element_scroll_height(scrollElement), scrollElement.scrollHeight);
    a.equal(scrollElement.scrollHeight > scrollElement.clientHeight, true);
    a.equal(browser.element_scroll_to_bottom_$x_(scrollElement), undefined);
    // scrollTop can retain subpixels while the height getters round to integers.
    a.equal(Math.abs(scrollElement.scrollTop - (scrollElement.scrollHeight - scrollElement.clientHeight)) <= 1, true);
  } finally {
    scrollElement.remove();
  }
  testCanvasPath(a);
  testCanvasFilledPath(a);
  testCanvasText(a);
  await testCanvasImage(a);
  await testWebGpu(a);
  await testWebGpuCapabilities(a);
  await testCalcitWebGpuCapabilities(a);
  const webgpu = await smokeWebGpu(a);
  const capability = await probeCalcitWebGpuDevice(navigator);
  if (capability.tag === 'ready') {
    a.equal(['rgba8unorm', 'bgra8unorm'].includes(capability.fields[0].format), true);
    a.equal(capability.fields[0].release(), true);
  } else {
    a.equal(['unavailable', 'failed'].includes(capability.tag), true);
  }
  await testShared(a);
  const primitiveCanvas = document.createElement('canvas');
  primitiveCanvas.width = 40;
  primitiveCanvas.height = 30;
  const primitiveContext = primitiveCanvas.getContext('2d', { willReadFrequently: true });
  primitiveContext.fillStyle = '#ffffff';
  primitiveContext.fillRect(0, 0, 40, 30);
  a.equal(fillSolidRect(primitiveContext, 6, 7, 12, 9, '#ea580c'), undefined);
  a.equal(Array.from(primitiveContext.getImageData(10, 10, 1, 1).data).join(','), '234,88,12,255');
  a.equal(Array.from(primitiveContext.getImageData(20, 10, 1, 1).data).join(','), '255,255,255,255');
  a.equal(primitiveContext.fillStyle, '#ffffff');
  const scopedCanvas = document.createElement('canvas');
  scopedCanvas.width = 40;
  scopedCanvas.height = 30;
  const scopedContext = scopedCanvas.getContext('2d', { willReadFrequently: true });
  scopedContext.fillStyle = '#ffffff';
  scopedContext.fillRect(0, 0, 40, 30);
  a.equal(canvasCard(scopedContext), undefined);
  const scopedPixel = (x, y) => Array.from(scopedContext.getImageData(x, y, 1, 1).data).join(',');
  a.equal(scopedPixel(10, 5), '234,88,12,255');
  a.equal(scopedPixel(6, 5), '255,255,255,255');
  a.equal(scopedPixel(18, 5), '255,255,255,255');
  a.equal(scopedPixel(10, 14), '255,255,255,255');
  a.equal(scopedContext.fillStyle, '#ffffff');
  a.equal(scopedContext.getTransform().e, 0);
  fillSolidRect(scopedContext, 25, 5, 3, 3, '#ea580c');
  a.equal(scopedPixel(26, 6), '234,88,12,255');
  a.equal(clearCanvas(scopedContext, 40, 30), undefined);
  a.equal(scopedPixel(10, 5), '0,0,0,0');
  a.equal(scopedPixel(26, 6), '0,0,0,0');
  a.equal(scopedContext.fillStyle, '#ffffff');
  const fetched = await shared.fetch_response(new URL('/tests/fixtures/async-body.txt', location.href).href);
  a.equal(isOk(fetched), true);
  const body = await shared.response_text(fetched.fields[0]);
  a.equal(isOk(body), true);
  a.equal(body.fields[0], 'browser async body\n');
  a.equal(isErr(await shared.response_text(fetched.fields[0])), true);
  a.equal(isErr(await shared.response_text({ text() { throw new Error('sync body failure'); } })), true);
  a.equal(isErr(await shared.response_text({ text() { return Promise.reject(new Error('async body failure')); } })), true);
  a.equal(query_string('中文 +&'), 'page=1&q=%E4%B8%AD%E6%96%87+%2B%26');
  let recipeEvents = 0;
  const cleanup = listen('js-ffi-recipe', () => { recipeEvents++; });
  try { window.dispatchEvent(new Event('js-ffi-recipe')); }
  finally { a.equal(cleanup(), undefined); }
  window.dispatchEvent(new Event('js-ffi-recipe'));
  a.equal(recipeEvents, 1);
  a.equal(cleanup(), undefined);
  a.equal(browser.document_available_$q_(), true);
  const parent = browser.create_element('section');
  const input = browser.create_element('input');
  a.equal(browser.element_host(parent), parent);
  a.throws(() => browser.element_host(null), /DOM\.element-host expected Object, got nullish/);
  a.equal(browser.document_append_body_$x_(parent), undefined);
  try {
    a.equal(browser.append_child_$x_(parent, input), input);
    a.equal(unwrap(browser.element_first_child(parent)), input);
    a.equal(isNone(browser.element_first_child(input)), true);
    a.equal(browser.element_set_attribute_$x_(input, 'data-test', '你好'), undefined);
    a.equal(unwrap(browser.element_get_attribute(input, 'data-test')), '你好');
    a.equal(isNone(browser.element_get_attribute(input, 'missing')), true);
    a.equal(browser.element_matches_$q_(input, 'input[data-test]'), true);
    a.equal(unwrap(browser.element_query_selector(parent, 'input')), input);
    a.equal(isNone(browser.element_query_selector(parent, '.missing')), true);
    a.throws(() => browser.element_query_selector(parent, '['), /SyntaxError/);
    a.equal(browser.element_remove_attribute_$x_(input, 'data-test'), undefined);
    a.equal(isNone(browser.element_get_attribute(input, 'data-test')), true);
    a.equal(browser.element_focus_$x_(input), undefined);
    a.equal(document.activeElement, input);
    input.value = 'select me';
    a.equal(browser.selectable_element_host(input), input);
    for (const select of [undefined, 42]) {
      a.throws(() => browser.selectable_element_host({ value: 'synthetic', setSelectionRange() {}, select }), /expected selectable host/);
    }
    const textarea = browser.create_element('textarea');
    textarea.value = '中文 🐈';
    a.equal(browser.selectable_element_host(textarea), textarea);
    a.equal(browser.element_select_$x_(browser.selectable_element_host(textarea)), undefined);
    a.equal(textarea.selectionStart, 0);
    a.equal(textarea.selectionEnd, textarea.value.length);
    const selectionFields = snapshot => snapshot;
    textarea.value = '中🐈文';
    textarea.setSelectionRange(1, 3);
    a.equal(browser.text_selection_host(textarea), textarea);
    const textareaSelection = selectionFields(browser.text_selection(browser.text_selection_host(textarea)));
    a.equal(unwrap(textareaSelection.start), 1);
    a.equal(unwrap(textareaSelection.end), 3);
    a.equal(textareaSelection['text-length'], 4);
    input.value = '🐈x';
    input.setSelectionRange(2, 2);
    const inputSelection = selectionFields(browser.text_selection(browser.text_selection_host(input)));
    a.equal(unwrap(inputSelection.start), 2);
    a.equal(inputSelection['text-length'], 3);
    const numberInput = document.createElement('input');
    numberInput.type = 'number';
    const unavailable = selectionFields(browser.text_selection(browser.text_selection_host(numberInput)));
    a.equal(isNone(unavailable.start), true);
    a.equal(isNone(unavailable.end), true);
    a.equal(unavailable['text-length'], 0);
    a.throws(() => browser.text_selection_host({ value: 'x' }), /missing field/);
    a.throws(() => browser.text_selection(browser.text_selection_host({value: 'x', selectionStart: 'bad', selectionEnd: 0})), /expected Number/);
    const selectionFrame = document.createElement('iframe');
    document.body.append(selectionFrame);
    try {
      const foreign = selectionFrame.contentDocument.createElement('textarea');
      foreign.value = '🐈';
      foreign.setSelectionRange(0, 2);
      a.equal(browser.text_selection_host(foreign), foreign);
      a.equal(selectionFields(browser.text_selection(browser.text_selection_host(foreign)))['text-length'], 2);
    } finally { selectionFrame.remove(); }
    a.throws(() => browser.selectable_element_host(null), /DOM\.selectable-element-host expected Object, got nullish/);
    a.equal(browser.element_select_$x_(browser.selectable_element_host(input)), undefined);
    a.equal(input.selectionStart, 0);
    a.equal(input.selectionEnd, input.value.length);
    a.equal(browser.element_blur_$x_(input), undefined);
    a.equal(document.activeElement === input, false);
    a.equal(unwrap(browser.child_element_at(parent.children, 0)), input);
    a.equal(isNone(browser.child_element_at(parent.children, 1)), true);
    a.equal(browser.element_dataset(input), input.dataset);
    a.equal(browser.element_style(input), input.style);
    a.equal(browser.element_set_style_$x_(input, 'opacity', '0.5'), undefined);
    a.equal(input.style.opacity, '0.5');
    a.equal(unwrap(browser.element_style_get(input, 'opacity')), '0.5');
    a.equal(isNone(browser.element_style_get(input, 'missingStyleProperty')), true);
    a.throws(() => browser.element_style_get({ style: null }, 'opacity'), /element\.style expected Object, got nullish/);
    a.throws(() => browser.element_style_get({ style: 42 }, 'opacity'), /element\.style expected Object, got number/);
    a.throws(() => browser.element_style_get({ style: { opacity: 42 } }, 'opacity'), /element\.style expected String, got number/);

    let parentEvents = 0;
    let inputEvents = 0;
    parent.addEventListener('js-ffi-dom', () => { parentEvents++; });
    input.addEventListener('js-ffi-dom', event => {
      inputEvents++;
      a.equal(browser.event_host(event), event);
      a.equal(browser.event_stop_propagation_$x_(event), undefined);
    });
    a.equal(browser.element_dispatch_event_$x_(input, new Event('js-ffi-dom', { bubbles: true })), true);
    a.equal(inputEvents, 1);
    a.equal(parentEvents, 0);

    const keyboardEvent = new KeyboardEvent('keydown', { key: 'Escape' });
    a.equal(browser.keyboard_event_host(keyboardEvent), keyboardEvent);
    a.equal(browser.keyboard_event_key(keyboardEvent), 'Escape');
    const mouseEvent = browser.mouse_event_from_event(browser.event_host(keyboardEvent));
    a.equal(mouseEvent instanceof MouseEvent, true);
    a.equal(mouseEvent.type, 'keydown');

    const cloned = browser.element_clone(parent, true);
    a.equal(cloned.children.length, 1);
    a.equal(browser.document_append_body_$x_(cloned), undefined);
    a.equal(browser.element_remove_$x_(cloned), undefined);
    a.equal(cloned.isConnected, false);
  } finally {
    browser.element_remove_$x_(parent);
  }
  const key = `js-ffi-test-${crypto.randomUUID()}`;
  try {
    a.equal(isNone(browser.storage_get(key)), true);
    a.equal(browser.storage_set_$x_(key, '中文'), undefined);
    a.equal(unwrap(browser.storage_get(key)), '中文');
    a.equal(browser.storage_remove_$x_(key), undefined);
    a.equal(browser.storage_get_or(key, 'fallback'), 'fallback');
  } finally { localStorage.removeItem(key); }

  let events = 0;
  const listener = () => { events++; };
  browser.add_event_listener_$x_('js-ffi-test', listener);
  try { window.dispatchEvent(new Event('js-ffi-test')); }
  finally { browser.remove_event_listener_$x_('js-ffi-test', listener); }
  window.dispatchEvent(new Event('js-ffi-test'));
  a.equal(events, 1);

  let fired = 0;
  const timeout = browser.set_timeout_$x_(() => { fired++; }, 0);
  const interval = browser.set_interval_$x_(() => { fired++; }, 1);
  const frame = browser.request_animation_frame_$x_(() => { fired++; });
  a.equal(typeof timeout, 'number');
  a.equal(typeof interval, 'number');
  a.equal(typeof frame, 'number');
  a.equal(browser.clear_timeout_$x_(timeout), undefined);
  a.equal(browser.clear_interval_$x_(interval), undefined);
  a.equal(browser.cancel_animation_frame_$x_(frame), undefined);
  await new Promise(resolve => setTimeout(resolve, 50));
  a.equal(fired, 0);
  await new Promise(resolve => browser.set_timeout_$x_(() => { resolve(); }, 0));
  await new Promise(resolve => browser.request_animation_frame_$x_(timestamp => {
    a.equal(typeof timestamp, 'number');
    resolve();
  }));

  a.equal(browser.document_host(), document);
  let documentEvents = 0;
  const onDocumentEvent = event => {
    a.equal(event.type, 'js-ffi-document-event');
    documentEvents++;
  };
  a.equal(browser.document_add_event_listener_$x_('js-ffi-document-event', onDocumentEvent), undefined);
  document.dispatchEvent(new Event('js-ffi-document-event'));
  a.equal(documentEvents, 1);
  a.equal(browser.document_remove_event_listener_$x_('js-ffi-document-event', onDocumentEvent), undefined);
  document.dispatchEvent(new Event('js-ffi-document-event'));
  a.equal(documentEvents, 1);
  a.equal(unwrap(browser.query_selector('body')), document.body);
  a.equal(isNone(browser.query_selector('#js-ffi-missing-element')), true);
  a.equal(browser.document_ready_state().tag, browser.decode_document_ready_state(document.readyState).tag);
  a.equal(browser.visibility_state().tag, browser.decode_visibility_state(document.visibilityState).tag);
  for (const [decode, states] of [
    [browser.decode_document_ready_state, ['loading', 'interactive', 'complete']],
    [browser.decode_visibility_state, ['visible', 'hidden', 'prerender']],
  ]) {
    for (const state of states) a.equal(decode(state).tag, state);
    for (const state of ['future-state', '']) {
      const decoded = decode(state);
      a.equal(decoded.tag, 'unknown');
      a.equal(decoded.fields[0], state);
    }
  }
  a.equal(unwrap(browser.document_element()), document.documentElement);
  a.equal(unwrap(browser.document_body()), document.body);
  a.equal(browser.location_host(), location);
  const locationField = (snapshot, name) => snapshot[name];
  const locationSnapshot = browser.location_snapshot();
  a.equal(locationField(locationSnapshot, 'href'), location.href);
  a.equal(locationField(locationSnapshot, 'origin'), location.origin);
  a.equal(locationField(locationSnapshot, 'hostname'), location.hostname);
  a.equal(locationField(locationSnapshot, 'pathname'), location.pathname);
  a.equal(locationField(locationSnapshot, 'protocol'), location.protocol);
  a.equal(locationField(locationSnapshot, 'port'), location.port);
  a.equal(locationField(locationSnapshot, 'search'), location.search);
  a.equal(locationField(locationSnapshot, 'hash'), location.hash);
  a.equal(browser.window_host(), window);
  a.equal(browser.viewport_width(), window.innerWidth);
  a.equal(browser.viewport_height(), window.innerHeight);
  const priorBeforeUnload = window.onbeforeunload;
  let unloadCalls = 0;
  const beforeUnload = () => { unloadCalls++; };
  try {
    a.equal(browser.set_before_unload_$x_(beforeUnload), undefined);
    a.equal(window.onbeforeunload, beforeUnload);
    window.dispatchEvent(new Event("beforeunload"));
    a.equal(unloadCalls, 1);
  } finally {
    window.onbeforeunload = priorBeforeUnload;
  }
  a.equal(browser.user_agent(), navigator.userAgent);
  a.equal(browser.screen_width(), window.screen.width);
  a.equal(browser.screen_height(), window.screen.height);
  a.equal(shared.console_info_$x_('js-ffi browser smoke'), undefined);

  const svg = browser.create_element_ns('http://www.w3.org/2000/svg', 'svg');
  a.equal(svg.namespaceURI, 'http://www.w3.org/2000/svg');
  a.equal(svg.localName, 'svg');
  const form = browser.form_data_create();
  a.equal(browser.form_data_append_$x_(form, 'field', '值'), undefined);
  a.equal(form.has('field'), true);
  a.equal(form.get('field'), '值');
  form.delete('field');
  a.equal(form.has('field'), false);
  const opened = browser.window_open('about:blank');
  a.equal(opened !== undefined, true);
  if (!isNone(opened)) unwrap(opened).close();

  const focusTarget = browser.create_element('input');
  browser.document_append_body_$x_(focusTarget);
  try {
    focusTarget.focus();
    a.equal(unwrap(browser.document_active_element()), focusTarget);
  } finally {
    browser.element_remove_$x_(focusTarget);
  }
  a.equal(browser.window_local_storage(), localStorage);
  a.equal(browser.history_push_state_$x_(location.href), undefined);
  a.equal(browser.history_replace_state_$x_(location.href), undefined);

  const blob = browser.blob_create('你好');
  a.equal(blob.size, 6);
  const blobText = await browser.blob_text(blob);
  a.equal(isOk(blobText), true);
  a.equal(blobText.fields[0], '你好');
  const objectUrl = browser.object_url_create(blob);
  a.equal(typeof objectUrl, 'string');
  a.equal(browser.object_url_revoke_$x_(objectUrl), undefined);

  const image = browser.image_create();
  a.equal(browser.image_src_$x_(image, 'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII='), undefined);
  const decoded = await browser.image_decode_$x_(image);
  a.equal(isOk(decoded), true);
  a.equal(browser.image_natural_width(image), 1);
  a.equal(browser.image_natural_height(image), 1);

  // Real DragEvent/DataTransfer retain identity, including across realms.
  const transfer = new DataTransfer();
  const drag = new DragEvent('dragstart', { dataTransfer: transfer });
  a.equal(browser.drag_event_host(drag), drag);
  a.equal(browser.data_transfer_host(drag.dataTransfer), transfer);
  transfer.setData('text/plain', 'drag 🐈');
  a.equal(browser.data_transfer_host(transfer).getData('text/plain'), 'drag 🐈');
  a.equal(browser.drag_event_host(new DragEvent('dragstart')).dataTransfer, null);
  a.throws(() => browser.drag_event_host(new Event('dragstart')), /TypeError/);
  a.throws(() => browser.data_transfer_host({ getData() {} }), /TypeError/);
  const dragFrame = document.createElement('iframe');
  document.body.append(dragFrame);
  try {
    const foreignTransfer = new dragFrame.contentWindow.DataTransfer();
    const foreignEvent = new dragFrame.contentWindow.DragEvent('dragstart', { dataTransfer: foreignTransfer });
    a.equal(browser.drag_event_host(foreignEvent), foreignEvent);
    a.equal(browser.data_transfer_host(foreignEvent.dataTransfer), foreignTransfer);
  } finally {
    dragFrame.remove();
  }

  const pointerEvent = new PointerEvent('pointerdown', { clientX: 12, clientY: 34 });
  const pointerHost = browser.pointer_event_host(pointerEvent);
  a.equal(typeof pointerHost.layerX, 'number');
  a.equal(typeof pointerHost.layerY, 'number');
  const inputEvent = new PointerEvent('pointerdown', { pointerId: 7, clientX: 12, clientY: 34, button: 1, buttons: 3, isPrimary: true, pointerType: 'pen' });
  a.equal(browser.pointer_input_event_host(inputEvent), inputEvent);
  a.equal(browser.pointer_input_event_host(inputEvent).pointerId, 7);
  a.equal(browser.pointer_input_event_host(inputEvent).pointerType, 'pen');
  a.equal(browser.pointer_input_event_host(inputEvent).button, 1);
  a.equal(browser.pointer_input_event_host(inputEvent).buttons, 3);
  a.equal(browser.pointer_input_event_host(inputEvent).isPrimary, true);
  for (const invalid of [null, undefined, 0, {}, new Event('pointerdown')]) a.throws(() => browser.pointer_input_event_host(invalid), /TypeError/);
  const captureElement = document.createElement('div');
  captureElement.style.cssText = 'position:fixed;left:12px;top:34px;width:56px;height:78px;';
  document.body.append(captureElement);
  try {
    const captureHost = browser.pointer_capture_element_host(captureElement);
    a.equal(captureHost, captureElement);
    const bounds = browser.element_bounding_client_rect(captureHost), native = captureElement.getBoundingClientRect();
    for (const key of ['left', 'top', 'width', 'height']) a.equal(bounds[key], native[key]);
    a.equal(browser.element_has_pointer_capture_$q_(captureHost, 99999), false);
    a.throws(() => browser.element_set_pointer_capture_$x_(captureHost, 99999), /NotFoundError/);
    a.throws(() => browser.pointer_capture_element_host({}), /TypeError/);
    a.throws(() => browser.element_bounding_client_rect({ getBoundingClientRect() { return {}; } }), /TypeError/);
  } finally { captureElement.remove(); }
  const socket = browser.web_socket_create('ws://127.0.0.1:1/');
  a.equal(browser.web_socket_ready_state(socket), 0);
  browser.web_socket_on_open_$x_(socket, () => {});
  browser.web_socket_on_close_$x_(socket, () => {});
  browser.web_socket_on_error_$x_(socket, () => {});
  let socketMessage = null;
  browser.web_socket_on_message_$x_(socket, text => { socketMessage = text; });
  socket.onmessage({ data: 'hello' });
  a.equal(socketMessage, 'hello');
  a.equal(browser.web_socket_close_$x_(socket), undefined);
  a.equal(browser.web_socket_ready_state(socket) >= 2, true);
  if (typeof speechSynthesis !== 'undefined') {
    a.equal(browser.speech_synthesis_cancel_$x_(), undefined);
    a.equal(browser.speech_synthesis_speak_$x_('js-ffi smoke'), undefined);
    a.equal(browser.speech_synthesis_cancel_$x_(), undefined);
  }

  const boundaryElement = browser.create_element('div');
  a.equal(browser.element_data_set_$x_(boundaryElement, 'key', '值'), undefined);
  a.equal(unwrap(browser.element_data_get(boundaryElement, 'key')), '值');
  a.equal(browser.element_data_remove_$x_(boundaryElement, 'key'), undefined);
  a.equal(isNone(browser.element_data_get(boundaryElement, 'key')), true);
  a.equal(browser.element_set_style_$x_(boundaryElement, 'color', 'red'), undefined);
  a.equal(unwrap(browser.element_style_get(boundaryElement, 'color')), 'red');
  a.equal(isNone(browser.element_style_get(boundaryElement, 'unknown-prop')), true);
  a.throws(() => browser.element_style_get({ style: null }, 'color'), /JS FFI contract violation: element\.style expected Object, got nullish/);
  const previousTitle = document.title;
  a.equal(browser.document_title_$x_('js-ffi title'), undefined);
  a.equal(browser.document_title(), 'js-ffi title');
  a.equal(browser.document_title_$x_(previousTitle), undefined);

  const mutable = browser.create_element('div');
  a.equal(browser.element_set_class_name_$x_(mutable, 'snippet'), undefined);
  a.equal(mutable.className, 'snippet');
  a.equal(browser.element_set_text_content_$x_(mutable, '值'), undefined);
  a.equal(mutable.textContent, '值');
  a.equal(browser.element_set_inner_html_$x_(mutable, '<b>hi</b>'), undefined);
  a.equal(mutable.innerHTML, '<b>hi</b>');
  a.equal(browser.element_set_hidden_$x_(mutable, true), undefined);
  a.equal(mutable.hidden, true);
  const inputLike = browser.create_element('input');
  a.equal(browser.element_set_value_$x_(inputLike, 'hello'), undefined);
  a.equal(inputLike.value, 'hello');
  a.equal(browser.element_set_placeholder_$x_(inputLike, 'hint'), undefined);
  a.equal(inputLike.placeholder, 'hint');
  a.equal(browser.element_set_css_text_$x_(inputLike, 'color: red;'), undefined);
  a.equal(inputLike.style.cssText.includes('color'), true);
  let mutableClicks = 0;
  const onMutableClick = () => { mutableClicks++; };
  a.equal(browser.element_add_event_listener_$x_(mutable, 'click', onMutableClick), undefined);
  mutable.click();
  a.equal(mutableClicks, 1);
  a.equal(browser.element_remove_event_listener_$x_(mutable, 'click', onMutableClick), undefined);
  mutable.click();
  a.equal(mutableClicks, 1);

  // #180: Real browser File / FileList / element-files and FormData binary multipart roundtrip.
  {
    const some = value => ({ tag: 'some', fields: [value] });
    const none = { tag: 'none', fields: [] };
    const textInput = document.createElement('input');
    textInput.type = 'text';
    a.equal(isNone(browser.element_files(textInput)), true);
    a.equal(isNone(browser.element_files(mutable)), true);

    const fileInput = document.createElement('input');
    fileInput.type = 'file';
    fileInput.multiple = true;
    const emptyFilesOpt = browser.element_files(fileInput);
    a.equal(isNone(emptyFilesOpt), false);
    const emptyFiles = unwrap(emptyFilesOpt);
    a.equal(emptyFiles.length, 0);
    a.equal(isNone(browser.file_list_at(emptyFiles, 0)), true);
    a.equal(browser.file_list_$gtlist(emptyFiles).length, 0);

    const unicodeText = '你好世界 🚀\nline 2';
    const textFile = new File([unicodeText], '笔记-🚀.txt', { type: 'text/plain;charset=utf-8', lastModified: 1700000001234 });
    const rawBytes = new Uint8Array([0, 1, 127, 128, 254, 255]);
    const binFile = new File([rawBytes], 'chunk.bin', { type: 'application/octet-stream', lastModified: 1700000005678 });
    const dt = new DataTransfer();
    dt.items.add(textFile);
    dt.items.add(binFile);
    fileInput.files = dt.files;

    const filesList = unwrap(browser.element_files(fileInput));
    a.equal(filesList.length, 2);
    const firstFile = unwrap(browser.file_list_at(filesList, 0));
    a.equal(firstFile.name, '笔记-🚀.txt');
    a.equal(firstFile.lastModified, 1700000001234);
    a.equal(firstFile.size, new TextEncoder().encode(unicodeText).byteLength);
    const firstTextResult = await browser.blob_text(firstFile);
    a.equal(isOk(firstTextResult), true);
    a.equal(firstTextResult.fields[0], unicodeText);
    a.equal(isNone(browser.file_list_at(filesList, 2)), true);

    const copiedFiles = browser.file_list_$gtlist(filesList);
    a.equal(copiedFiles.length, 2);
    a.equal(copiedFiles[0].name, '笔记-🚀.txt');
    a.equal(copiedFiles[1].name, 'chunk.bin');

    const formData = browser.form_data_create();
    const extraBlob = browser.blob_create('blob-body');
    a.equal(browser.form_data_append$bang(formData, 'label', 'upload-1'), undefined);
    a.equal(browser.form_data_append_file$bang(formData, 'textFile', copiedFiles[0], none), undefined);
    a.equal(browser.form_data_append_file$bang(formData, 'binFile', copiedFiles[1], some('renamed.bin')), undefined);
    a.equal(browser.form_data_append_blob$bang(formData, 'rawBlob', extraBlob, some('note.txt')), undefined);

    const parsedForm = await new Response(formData).formData();
    a.equal(parsedForm.get('label'), 'upload-1');
    const rtText = parsedForm.get('textFile');
    a.equal(rtText instanceof File, true);
    a.equal(rtText.name, '笔记-🚀.txt');
    a.equal(await rtText.text(), unicodeText);
    const rtBin = parsedForm.get('binFile');
    a.equal(rtBin instanceof File, true);
    a.equal(rtBin.name, 'renamed.bin');
    a.equal(Array.from(new Uint8Array(await rtBin.arrayBuffer())).join(','), '0,1,127,128,254,255');
    const rtBlob = parsedForm.get('rawBlob');
    a.equal(rtBlob instanceof File, true);
    a.equal(rtBlob.name, 'note.txt');
    a.equal(await rtBlob.text(), 'blob-body');
  }

  // #181: Real browser EventListenerOptions (passive:false vs passive:true, once:true, capture:true + removal).
  {
    const some = value => ({ tag: 'some', fields: [value] });
    const none = { tag: 'none', fields: [] };
    const wheelTarget = document.createElement('div');
    document.body.appendChild(wheelTarget);
    try {
      const nonPassiveHandler = ev => { ev.preventDefault(); };
      const nonPassiveOpts = { capture: none, once: none, passive: some(false) };
      a.equal(browser.element_add_event_listener_with_options$bang(wheelTarget, 'wheel', nonPassiveHandler, nonPassiveOpts), undefined);
      const cancelableWheel = new WheelEvent('wheel', { cancelable: true, deltaY: 10 });
      wheelTarget.dispatchEvent(cancelableWheel);
      a.equal(cancelableWheel.defaultPrevented, true);
      a.equal(browser.element_remove_event_listener_with_options$bang(wheelTarget, 'wheel', nonPassiveHandler, nonPassiveOpts), undefined);

      // Window wheel listeners default to passive:true in Chromium; explicit passive:false restores preventDefault().
      const windowWheelOpts = { capture: none, once: none, passive: some(false) };
      a.equal(browser.add_event_listener_with_options$bang('wheel', nonPassiveHandler, windowWheelOpts), undefined);
      const windowWheel = new WheelEvent('wheel', { cancelable: true, deltaY: 12 });
      window.dispatchEvent(windowWheel);
      a.equal(windowWheel.defaultPrevented, true);
      a.equal(browser.remove_event_listener_with_options$bang('wheel', nonPassiveHandler, windowWheelOpts), undefined);
      const afterRemoveWheel = new WheelEvent('wheel', { cancelable: true, deltaY: 12 });
      window.dispatchEvent(afterRemoveWheel);
      a.equal(afterRemoveWheel.defaultPrevented, false);

      let passiveCalls = 0;
      const passiveHandler = () => { passiveCalls++; };
      const passiveOpts = { capture: none, once: none, passive: some(true) };
      a.equal(browser.document_add_event_listener_with_options$bang('wheel', passiveHandler, passiveOpts), undefined);
      const docWheel = new WheelEvent('wheel', { cancelable: true, deltaY: 8 });
      document.dispatchEvent(docWheel);
      a.equal(passiveCalls, 1);
      a.equal(docWheel.defaultPrevented, false);
      a.equal(browser.document_remove_event_listener_with_options$bang('wheel', passiveHandler, passiveOpts), undefined);

      let onceCount = 0;
      const onceHandler = () => { onceCount++; };
      a.equal(browser.element_add_event_listener_with_options$bang(wheelTarget, 'click', onceHandler, { capture: none, once: some(true), passive: none }), undefined);
      wheelTarget.click();
      wheelTarget.click();
      a.equal(onceCount, 1);

      const phases = [];
      const child = document.createElement('span');
      wheelTarget.appendChild(child);
      const captureHandler = () => { phases.push('capture'); };
      const bubbleHandler = () => { phases.push('bubble'); };
      const captureOpts = { capture: some(true), once: none, passive: none };
      a.equal(browser.element_add_event_listener_with_options$bang(wheelTarget, 'click', captureHandler, captureOpts), undefined);
      a.equal(browser.element_add_event_listener_$x_(child, 'click', bubbleHandler), undefined);
      child.click();
      a.equal(phases.join(','), 'capture,bubble');
      a.equal(browser.element_remove_event_listener_with_options$bang(wheelTarget, 'click', captureHandler, captureOpts), undefined);
      phases.length = 0;
      child.click();
      a.equal(phases.join(','), 'bubble');
    } finally {
      wheelTarget.remove();
    }
  }

  // #158: Real Chromium FontFace / FontFaceSet lifecycle, CJK glyph measurement & rendering (distinct from fallback/tofu), deterministic failure, and delete/re-add semantics.
  {
    const some = value => ({ tag: 'some', fields: [value] });
    const none = { tag: 'none', fields: [] };
    const buildWideCjkTtfDataUrl = (familyName, codePoint = 0x4E2D, advanceWidth = 3000) => {
      const u16 = (arr, v) => { arr.push((v >> 8) & 0xff, v & 0xff); };
      const i16 = (arr, v) => u16(arr, v < 0 ? 0x10000 + v : v);
      const u32 = (arr, v) => { arr.push((v >>> 24) & 0xff, (v >>> 16) & 0xff, (v >>> 8) & 0xff, v & 0xff); };
      const pad4 = bytes => { while (bytes.length % 4) bytes.push(0); return Uint8Array.from(bytes); };
      const checksum = u8 => {
        let sum = 0;
        for (let i = 0; i < u8.length; i += 4) {
          sum = (sum + (((u8[i] << 24) | (u8[i + 1] << 16) | (u8[i + 2] << 8) | u8[i + 3]) >>> 0)) >>> 0;
        }
        return sum;
      };
      // glyf: glyph 0 empty, glyph 1 solid rectangle (100,0)-(2900,800)
      const glyfArr = [];
      i16(glyfArr, 1); i16(glyfArr, 100); i16(glyfArr, 0); i16(glyfArr, 2900); i16(glyfArr, 800);
      u16(glyfArr, 3); u16(glyfArr, 0);
      glyfArr.push(0x01, 0x01, 0x01, 0x01);
      i16(glyfArr, 100); i16(glyfArr, 2800); i16(glyfArr, 0); i16(glyfArr, -2800);
      i16(glyfArr, 0); i16(glyfArr, 0); i16(glyfArr, 800); i16(glyfArr, 0);
      const glyf = pad4(glyfArr);
      const locaArr = [];
      u32(locaArr, 0); u32(locaArr, 0); u32(locaArr, glyf.length);
      const loca = pad4(locaArr);
      // cmap format 4 mapping codePoint -> glyph 1
      const cmapSub = [];
      const delta = (1 - codePoint) & 0xffff;
      u16(cmapSub, 4); u16(cmapSub, 32); u16(cmapSub, 0);
      u16(cmapSub, 4); u16(cmapSub, 4); u16(cmapSub, 1); u16(cmapSub, 0);
      u16(cmapSub, codePoint); u16(cmapSub, 0xffff); u16(cmapSub, 0);
      u16(cmapSub, codePoint); u16(cmapSub, 0xffff);
      u16(cmapSub, delta); u16(cmapSub, 1);
      u16(cmapSub, 0); u16(cmapSub, 0);
      const cmapArr = [];
      u16(cmapArr, 0); u16(cmapArr, 1);
      u16(cmapArr, 3); u16(cmapArr, 1); u32(cmapArr, 12);
      cmapArr.push(...cmapSub);
      const cmap = pad4(cmapArr);
      // head (54 bytes)
      const headArr = new Array(54).fill(0);
      const setU16 = (b, o, v) => { b[o] = (v >> 8) & 0xff; b[o + 1] = v & 0xff; };
      const setI16 = (b, o, v) => setU16(b, o, v < 0 ? 0x10000 + v : v);
      const setU32 = (b, o, v) => { b[o] = (v >>> 24) & 0xff; b[o + 1] = (v >>> 16) & 0xff; b[o + 2] = (v >>> 8) & 0xff; b[o + 3] = v & 0xff; };
      setU32(headArr, 0, 0x00010000); setU32(headArr, 4, 0x00010000);
      setU32(headArr, 12, 0x5f0f3cf5); setU16(headArr, 16, 0x000b); setU16(headArr, 18, 1000);
      setI16(headArr, 36, 100); setI16(headArr, 38, 0); setI16(headArr, 40, 2900); setI16(headArr, 42, 800);
      setU16(headArr, 46, 8); setI16(headArr, 48, 2); setI16(headArr, 50, 1);
      const head = pad4(headArr);
      // hhea (36 bytes)
      const hheaArr = new Array(36).fill(0);
      setU32(hheaArr, 0, 0x00010000); setI16(hheaArr, 4, 800); setI16(hheaArr, 6, -200);
      setU16(hheaArr, 10, advanceWidth); setI16(hheaArr, 16, 2900); setI16(hheaArr, 18, 1); setU16(hheaArr, 34, 2);
      const hhea = pad4(hheaArr);
      // hmtx (8 bytes)
      const hmtxArr = [];
      u16(hmtxArr, 500); i16(hmtxArr, 0); u16(hmtxArr, advanceWidth); i16(hmtxArr, 100);
      const hmtx = pad4(hmtxArr);
      // maxp (32 bytes)
      const maxpArr = new Array(32).fill(0);
      setU32(maxpArr, 0, 0x00010000); setU16(maxpArr, 4, 2); setU16(maxpArr, 6, 4); setU16(maxpArr, 8, 1); setU16(maxpArr, 14, 2);
      const maxp = pad4(maxpArr);
      // OS/2 (96 bytes, version 4)
      const os2Arr = new Array(96).fill(0);
      setU16(os2Arr, 0, 4); setI16(os2Arr, 2, 1000); setU16(os2Arr, 4, 400); setU16(os2Arr, 6, 5);
      setU16(os2Arr, 62, 0x0040); setU16(os2Arr, 64, codePoint); setU16(os2Arr, 66, codePoint);
      setI16(os2Arr, 68, 800); setI16(os2Arr, 70, -200); setU16(os2Arr, 74, 800); setU16(os2Arr, 76, 200);
      setU32(os2Arr, 78, 1); setI16(os2Arr, 86, 500); setI16(os2Arr, 88, 700); setU16(os2Arr, 92, 32);
      const os2 = pad4(os2Arr);
      // name table
      const encodeUtf16Be = s => { const out = []; for (let i = 0; i < s.length; i++) u16(out, s.charCodeAt(i)); return out; };
      const entries = [[1, familyName], [2, 'Regular'], [4, familyName], [6, familyName.replace(/[^A-Za-z0-9]/g, '')]];
      const strBytes = [];
      const nameArr = [];
      u16(nameArr, 0); u16(nameArr, entries.length); u16(nameArr, 6 + entries.length * 12);
      for (const [id, text] of entries) {
        const enc = encodeUtf16Be(text);
        u16(nameArr, 3); u16(nameArr, 1); u16(nameArr, 0x0409); u16(nameArr, id); u16(nameArr, enc.length); u16(nameArr, strBytes.length);
        strBytes.push(...enc);
      }
      nameArr.push(...strBytes);
      const name = pad4(nameArr);
      // post (32 bytes, version 3.0)
      const postArr = new Array(32).fill(0);
      setU32(postArr, 0, 0x00030000);
      const post = pad4(postArr);

      const tables = [
        ['OS/2', os2], ['cmap', cmap], ['glyf', glyf], ['head', head], ['hhea', hhea],
        ['hmtx', hmtx], ['loca', loca], ['maxp', maxp], ['name', name], ['post', post],
      ];
      const numTables = tables.length;
      const header = [];
      u32(header, 0x00010000); u16(header, numTables); u16(header, 128); u16(header, 3); u16(header, numTables * 16 - 128);
      let offset = 12 + numTables * 16;
      let headOffset = 0;
      for (const [tag, data] of tables) {
        for (let i = 0; i < 4; i++) header.push(tag.charCodeAt(i));
        u32(header, checksum(data)); u32(header, offset); u32(header, data.length);
        if (tag === 'head') headOffset = offset;
        offset += data.length;
      }
      const font = new Uint8Array(offset);
      font.set(header, 0);
      let pos = 12 + numTables * 16;
      for (const [, data] of tables) { font.set(data, pos); pos += data.length; }
      const adj = (0xb1b0afba - checksum(font)) >>> 0;
      font[headOffset + 8] = (adj >>> 24) & 0xff;
      font[headOffset + 9] = (adj >>> 16) & 0xff;
      font[headOffset + 10] = (adj >>> 8) & 0xff;
      font[headOffset + 11] = adj & 0xff;
      let binary = '';
      for (const b of font) binary += String.fromCharCode(b);
      return `url(data:font/ttf;base64,${btoa(binary)})`;
    };

    const fonts = browser.document_fonts();
    a.equal(fonts, document.fonts);
    const family = 'JsFfiTestCJK';
    const fontSpec = `32px "${family}"`;
    const fallbackSpec = `32px "${family}", monospace`;
    const canvas = document.createElement('canvas');
    canvas.width = 160;
    canvas.height = 64;
    const ctx = canvas.getContext('2d');
    const measureAndPaint = () => {
      ctx.clearRect(0, 0, canvas.width, canvas.height);
      ctx.fillStyle = '#000000';
      ctx.font = fallbackSpec;
      const width = ctx.measureText('中').width;
      ctx.fillText('中', 4, 48);
      const data = ctx.getImageData(0, 0, canvas.width, canvas.height).data;
      let inkPixels = 0;
      let rightmostInkX = -1;
      for (let y = 0; y < canvas.height; y++) {
        for (let x = 0; x < canvas.width; x++) {
          if (data[(y * canvas.width + x) * 4 + 3] > 0) {
            inkPixels++;
            if (x > rightmostInkX) rightmostInkX = x;
          }
        }
      }
      return { width, inkPixels, rightmostInkX };
    };

    const before = measureAndPaint();
    // Before loading our custom 3000-UPM glyph, fallback/tofu width at 32px is well below 64px.
    a.equal(before.width < 64, true);

    const descriptors = {
      style: some('normal'),
      weight: some('400'),
      stretch: none,
      'unicode-range': some('U+4E2D'),
      'feature-settings': none,
      display: some('block'),
    };
    const face = browser.font_face_create(family, buildWideCjkTtfDataUrl(family), some(descriptors));
    a.equal(face.family, family);
    a.equal(face.weight, '400');
    a.equal(face.display, 'block');
    a.equal(browser.font_face_status(face).tag, 'unloaded');

    try {
      const loadedRes = await browser.font_face_load$bang(face);
      a.equal(isOk(loadedRes), true);
      a.equal(loadedRes.fields[0], face);
      a.equal(browser.font_face_status(face).tag, 'loaded');

      a.equal(browser.font_face_set_add$bang(fonts, face), fonts);
      a.equal(browser.font_face_set_has_$q_(fonts, face), true);
      const readyRes = await browser.font_face_set_ready$bang(fonts);
      a.equal(isOk(readyRes), true);
      a.equal(readyRes.fields[0], fonts);

      a.equal(browser.font_face_set_check_$q_(fonts, fontSpec, some('中')), true);
      const setLoadRes = await browser.font_face_set_load$bang(fonts, fontSpec, some('中'));
      a.equal(isOk(setLoadRes), true);
      a.equal(setLoadRes.fields[0].includes(face), true);

      // Custom loaded font has advanceWidth=3000 at 1000 UPM -> 96px at 32px, with ink extending past x=80.
      // This cleanly distinguishes true font load from both missing-glyph tofu and system fallback.
      const after = measureAndPaint();
      a.equal(after.width > 90 && after.width < 102, true);
      a.equal(after.inkPixels > 200, true);
      a.equal(after.rightmostInkX > 80, true);

      // Delete removes the face (true first time, false second time) and restores fallback metrics.
      a.equal(browser.font_face_set_delete$bang(fonts, face), true);
      a.equal(browser.font_face_set_delete$bang(fonts, face), false);
      a.equal(browser.font_face_set_has_$q_(fonts, face), false);
      const afterDelete = measureAndPaint();
      a.equal(afterDelete.width < 64, true);

      // Re-adding the already-loaded FontFace restores custom rendering without reloading.
      a.equal(browser.font_face_set_add$bang(fonts, face), fonts);
      a.equal(browser.font_face_set_has_$q_(fonts, face), true);
      a.equal(browser.font_face_set_check_$q_(fonts, fontSpec, some('中')), true);
      const afterReAdd = measureAndPaint();
      a.equal(afterReAdd.width > 90 && afterReAdd.width < 102, true);

      // Deterministic failure: corrupt TTF bytes must reject into Result :err JsError and mark status :error.
      const broken = browser.font_face_create('JsFfiBrokenCJK', 'url(data:font/ttf;base64,AAAA)', none);
      const brokenRes = await browser.font_face_load$bang(broken);
      a.equal(isOk(brokenRes), false);
      a.equal(brokenRes.tag, 'err');
      a.equal(brokenRes.fields[0].message.length > 0, true);
      a.equal(browser.font_face_status(broken).tag, 'error');
    } finally {
      browser.font_face_set_delete$bang(fonts, face);
    }
  }

  // 0.2.59 Real Chromium DOM verification:
  // CSSOM custom properties + priority, Constructable CSSStyleSheet + adoptedStyleSheets,
  // <dialog> top-layer API, Popover API, input selection range, IME/composedPath events, and listener opts.
  {
    const styled = browser.create_element('div');
    document.body.appendChild(styled);
    try {
      browser.style_set_property_$x_(styled, '--accent-gap', '14px');
      browser.style_set_property_$x_(styled, 'background-color', 'rgb(12, 34, 56)');
      a.equal(browser.style_get_property(styled, '--accent-gap'), '14px');
      a.equal(browser.style_get_property(styled, 'background-color'), 'rgb(12, 34, 56)');
      browser.style_set_property_priority_$x_(styled, 'color', 'rgb(1, 2, 3)', 'important');
      a.equal(styled.style.getPropertyPriority('color'), 'important');
      a.equal(browser.style_get_property(styled, 'color'), 'rgb(1, 2, 3)');
      browser.style_remove_property_$x_(styled, '--accent-gap');
      a.equal(browser.style_get_property(styled, '--accent-gap'), '');

      // Constructable CSSStyleSheet & document.adoptedStyleSheets
      a.equal(browser.adopted_stylesheets_supported_$q_(), true);
      const sheetOpt = browser.create_css_stylesheet();
      a.equal(isNone(sheetOpt), false);
      const sheet = unwrap(sheetOpt);
      styled.className = 'js-ffi-adopted-probe';
      const replaceOk = browser.stylesheet_replace_sync_$x_(sheet, '.js-ffi-adopted-probe { width: 73px; }');
      a.equal(isOk(replaceOk), true);
      const prevSheets = [...document.adoptedStyleSheets];
      try {
        a.equal(browser.document_adopt_stylesheet_$x_(sheet), true);
        const countAfterFirst = document.adoptedStyleSheets.length;
        a.equal(browser.document_adopt_stylesheet_$x_(sheet), true);
        a.equal(document.adoptedStyleSheets.length, countAfterFirst);
        a.equal(getComputedStyle(styled).width, '73px');
      } finally {
        document.adoptedStyleSheets = prevSheets;
      }
    } finally {
      styled.remove();
    }

    // Native <dialog> API
    const disconnectedDialog = browser.create_element('dialog');
    // Calling showModal() on a disconnected <dialog> throws InvalidStateError -> Result :err
    a.equal(isErr(browser.dialog_show_modal_$x_(disconnectedDialog)), true);
    const dialog = browser.create_element('dialog');
    document.body.appendChild(dialog);
    try {
      a.equal(browser.dialog_open_$q_(dialog), false);
      a.equal(isOk(browser.dialog_show_modal_$x_(dialog)), true);
      a.equal(browser.dialog_open_$q_(dialog), true);
      a.equal(isOk(browser.dialog_close_$x_(dialog, 'confirmed')), true);
      a.equal(browser.dialog_open_$q_(dialog), false);
      a.equal(dialog.returnValue, 'confirmed');
      a.equal(isOk(browser.dialog_show_$x_(dialog)), true);
      a.equal(browser.dialog_open_$q_(dialog), true);
      // Calling showModal() while open as a non-modal dialog throws InvalidStateError -> Result :err
      a.equal(isErr(browser.dialog_show_modal_$x_(dialog)), true);
      a.equal(isOk(browser.dialog_close_$x_(dialog, 'non-modal-done')), true);
      a.equal(browser.dialog_open_$q_(dialog), false);
      const plainDiv = browser.create_element('div');
      a.equal(browser.dialog_open_$q_(plainDiv), false);
      a.equal(isErr(browser.dialog_show_modal_$x_(plainDiv)), true);
    } finally {
      dialog.remove();
    }

    // Native Popover API
    a.equal(browser.popover_supported_$q_(), true);
    const pop = browser.create_element('div');
    browser.element_set_attribute_$x_(pop, 'popover', 'manual');
    document.body.appendChild(pop);
    try {
      a.equal(pop.matches(':popover-open'), false);
      a.equal(isOk(browser.popover_show_$x_(pop)), true);
      a.equal(pop.matches(':popover-open'), true);
      a.equal(isOk(browser.popover_hide_$x_(pop)), true);
      a.equal(pop.matches(':popover-open'), false);
      a.equal(isOk(browser.popover_toggle_$x_(pop)), true);
      a.equal(pop.matches(':popover-open'), true);
      a.equal(isOk(browser.popover_toggle_$x_(pop)), true);
      a.equal(pop.matches(':popover-open'), false);
      // Element without popover attribute rejects showPopover -> Result :err
      const nonPop = browser.create_element('div');
      a.equal(isErr(browser.popover_show_$x_(nonPop)), true);
    } finally {
      pop.remove();
    }

    // Input selection range preservation & safe non-selectable input handling
    const textIn = browser.create_element('input');
    browser.element_set_attribute_$x_(textIn, 'type', 'text');
    browser.element_set_value_$x_(textIn, 'hello world');
    document.body.appendChild(textIn);
    try {
      textIn.focus();
      browser.set_input_selection_range_$x_(textIn, 2, 7);
      const rangeOpt = browser.input_selection_range(textIn);
      a.equal(isNone(rangeOpt), false);
      const tuple = unwrap(rangeOpt);
      a.equal(tuple[0], 2);
      a.equal(tuple[1], 7);

      const numIn = browser.create_element('input');
      browser.element_set_attribute_$x_(numIn, 'type', 'number');
      document.body.appendChild(numIn);
      try {
        // Must not throw InvalidStateError on type="number"
        a.equal(browser.set_input_selection_range_$x_(numIn, 0, 1), undefined);
        a.equal(isNone(browser.input_selection_range(numIn)), true);
      } finally {
        numIn.remove();
      }
    } finally {
      textIn.remove();
    }

    // Shadow DOM + detached-on-click composedPath & once/capture listener opts
    const hostBox = browser.create_element('div');
    const outsideBtn = browser.create_element('button');
    document.body.appendChild(hostBox);
    document.body.appendChild(outsideBtn);
    try {
      const shadow = hostBox.attachShadow({ mode: 'open' });
      const shadowBtn = document.createElement('button');
      shadow.appendChild(shadowBtn);
      let shadowInside = null;
      let outsideContained = null;
      let docOnceCalls = 0;
      browser.document_add_event_listener_opts_$x_(
        'click',
        ev => {
          docOnceCalls++;
          shadowInside = browser.event_composed_contains_$q_(ev, hostBox);
        },
        true,
        true,
        true,
      );
      shadowBtn.click();
      shadowBtn.click();
      a.equal(docOnceCalls, 1);
      a.equal(shadowInside, true);

      browser.window_add_event_listener_opts_$x_(
        'click',
        ev => {
          outsideContained = browser.event_composed_contains_$q_(ev, hostBox);
        },
        false,
        true,
        true,
      );
      outsideBtn.click();
      a.equal(outsideContained, false);

      let elOnceCount = 0;
      browser.element_add_event_listener_opts_$x_(
        outsideBtn,
        'click',
        ev => {
          elOnceCount++;
          a.equal(browser.event_is_composing_$q_(ev), false);
        },
        false,
        true,
        true,
      );
      outsideBtn.click();
      outsideBtn.click();
      a.equal(elOnceCount, 1);
    } finally {
      hostBox.remove();
      outsideBtn.remove();
    }
  }
  return { passed: true, assertions: a.count, runtime: navigator.userAgent, webgpu };
}
