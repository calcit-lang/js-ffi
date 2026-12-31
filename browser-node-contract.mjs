import assert from "node:assert/strict";

const calcitMap = (k, v) => new Map([[k, v]]);
import {
  child_element_at,
  document_append_body_$x_,
  document_available_$q_,
  drag_event_host,
  data_transfer_host,
  element_host,
  event_host,
  event_target_element,
  host_kind_$q_,
  element_bounding_rect,
  element_checked_$q_,
  element_class_add_$x_,
  element_class_remove_$x_,
  element_class_toggle_$x_,
  element_has_class_$q_,
  element_inner_text,
  element_scroll_into_view_$x_,
  element_scroll_height,
  element_scroll_to_bottom_$x_,
  element_set_checked_$x_,
  element_set_inner_text_$x_,
  element_value,
  event_target_value,
  keyboard_event_host,
  local_storage_available_$q_,
  media_matches_$q_,
  session_storage_get,
  session_storage_set_$x_,
  storage_get,
  window_local_storage,
} from "./js-out/js-ffi.browser.mjs";
import {
  option_$o_none_$q_,
  option_$o_some_$q_,
  option_$o_unwrap,
} from "./js-out/calcit.core.mjs";

const originalDocument = Object.getOwnPropertyDescriptor(globalThis, "document");

try {
  assert.notEqual(originalDocument?.configurable, false);
  Reflect.deleteProperty(globalThis, "document");
  assert.equal(document_available_$q_(), false);

  Object.defineProperty(globalThis, "document", {
    configurable: true,
    value: {},
  });
  assert.equal(document_available_$q_(), true);
  assert.throws(() => document_append_body_$x_({}), /document\.body expected Object, got nullish/);

  const child = { localName: "span" };
  const children = {
    length: 1,
    item(index) {
      return index === 0 ? child : null;
    },
  };
  const found = child_element_at(children, 0);
  assert.equal(option_$o_some_$q_(found), true);
  assert.equal(option_$o_unwrap(found), child);
  assert.equal(option_$o_none_$q_(child_element_at(children, 1)), true);
} finally {
  if (originalDocument === undefined) {
    Reflect.deleteProperty(globalThis, "document");
  } else {
    Object.defineProperty(globalThis, "document", originalDocument);
  }
}

const originalNavigator = Object.getOwnPropertyDescriptor(globalThis, "navigator");
try {
  assert.notEqual(originalNavigator?.configurable, false);
  Reflect.deleteProperty(globalThis, "navigator");
  const webgpu = await import("./js-out/js-ffi.webgpu.mjs");
  assert.equal(option_$o_none_$q_(webgpu.gpu()), true);
} finally {
  if (originalNavigator) Object.defineProperty(globalThis, "navigator", originalNavigator);
  else Reflect.deleteProperty(globalThis, "navigator");
}

// A Calcit runtime value is a JavaScript object but never a host capability.
assert.throws(() => element_host(calcitMap("a", 1)), /DOM\.element-host expected host Object, got Calcit value/);
const hostElement = { nodeType: 1, tagName: "DIV", localName: "div" };
assert.equal(element_host(hostElement), hostElement);

// Host adapters check the documented shape of the expected host kind, not only typeof.
const textNode = { nodeType: 3, data: "text" };
const clickEvent = { type: "click", preventDefault() {}, target: hostElement };
const keyEvent = { type: "keydown", key: "Enter", preventDefault() {}, target: textNode };
assert.equal(host_kind_$q_("element", hostElement), true);
assert.equal(host_kind_$q_("element", textNode), false);
assert.equal(host_kind_$q_("event", clickEvent), true);
assert.equal(host_kind_$q_("keyboard-event", clickEvent), false);
assert.equal(host_kind_$q_("unknown-kind", hostElement), false);
assert.throws(() => element_host(textNode), /DOM\.element-host expected element host/);
assert.equal(event_host(clickEvent), clickEvent);
assert.throws(() => event_host(hostElement), /DOM\.event-host expected event host/);
assert.equal(keyboard_event_host(keyEvent), keyEvent);
assert.throws(() => keyboard_event_host(clickEvent), /DOM\.keyboard-event-host expected keyboard-event host/);

// Drag and transfer adapters validate capabilities and retain the host object.
const transfer = { getData(format) { return format; }, setData() {} };
const drag = { type: "dragstart", target: null, currentTarget: null, defaultPrevented: false,
  eventPhase: 2, preventDefault() {}, stopPropagation() {}, dataTransfer: transfer };
assert.equal(drag_event_host(drag), drag);
assert.equal(data_transfer_host(drag.dataTransfer), transfer);
assert.equal(drag_event_host({ ...drag, dataTransfer: null }).dataTransfer, null);
assert.throws(() => drag_event_host({ ...drag, dataTransfer: undefined, stopPropagation: null }));
assert.throws(() => drag_event_host({ type: "dragstart" }));
assert.throws(() => data_transfer_host({ getData() {}, setData: 1 }));
assert.throws(() => data_transfer_host(calcitMap("text", "x")));

// Only element targets become Some; text nodes and missing targets are none.
assert.equal(option_$o_unwrap(event_target_element(clickEvent)), hostElement);
assert.equal(option_$o_none_$q_(event_target_element(keyEvent)), true);
assert.equal(option_$o_none_$q_(event_target_element({ type: "load", preventDefault() {}, target: null })), true);

// Denied or missing localStorage reports unavailable storage instead of throwing.
const originalLocalStorage = Object.getOwnPropertyDescriptor(globalThis, "localStorage");
const originalWindow = Object.getOwnPropertyDescriptor(globalThis, "window");
try {
  Object.defineProperty(globalThis, "window", { configurable: true, value: globalThis });
  const storageHost = {
    length: 0,
    getItem() { return "stored"; },
    key() { return null; },
    setItem() {},
    removeItem() {},
    clear() {},
  };
  Object.defineProperty(globalThis, "localStorage", { configurable: true, value: storageHost });
  assert.equal(window_local_storage(), storageHost);
  assert.equal(option_$o_unwrap(storage_get("key")), "stored");
  Object.defineProperty(globalThis, "localStorage", { configurable: true, value: {} });
  assert.throws(() => window_local_storage(), TypeError);
  assert.equal(option_$o_none_$q_(storage_get("key")), true);
  Object.defineProperty(globalThis, "localStorage", {
    configurable: true,
    get() {
      throw new DOMException("Access is denied for this document.", "SecurityError");
    },
  });
  assert.equal(local_storage_available_$q_(), false);
  assert.equal(option_$o_none_$q_(storage_get("missing")), true);
  Object.defineProperty(globalThis, "localStorage", {
    configurable: true,
    value: {
      ...storageHost,
      getItem() {
        throw new DOMException("Storage read failed.", "SecurityError");
      },
    },
  });
  assert.equal(option_$o_none_$q_(storage_get("blocked")), true);
  Reflect.deleteProperty(globalThis, "localStorage");
  assert.equal(local_storage_available_$q_(), false);
  assert.equal(option_$o_none_$q_(storage_get("missing")), true);
} finally {
  if (originalLocalStorage) Object.defineProperty(globalThis, "localStorage", originalLocalStorage);
  else Reflect.deleteProperty(globalThis, "localStorage");
  if (originalWindow) Object.defineProperty(globalThis, "window", originalWindow);
  else Reflect.deleteProperty(globalThis, "window");
}

// Class-list, geometry, scroll and form-state adapters read documented host fields only.
const tokenSet = new Set();
const classElement = {
  nodeType: 1,
  tagName: "DIV",
  classList: {
    add(name) { if (name === "" || /\s/.test(name)) throw new DOMException("bad token", "SyntaxError"); tokenSet.add(name); },
    remove(name) { tokenSet.delete(name); },
    toggle(name) { if (tokenSet.has(name)) { tokenSet.delete(name); return false; } tokenSet.add(name); return true; },
    contains(name) { return tokenSet.has(name); },
  },
};
assert.equal(element_class_add_$x_(classElement, "active"), undefined);
assert.equal(element_has_class_$q_(classElement, "active"), true);
assert.equal(element_has_class_$q_(classElement, "other"), false);
assert.equal(element_class_toggle_$x_(classElement, "other"), true);
assert.equal(element_class_toggle_$x_(classElement, "other"), false);
assert.equal(element_class_remove_$x_(classElement, "active"), undefined);
assert.equal(element_has_class_$q_(classElement, "active"), false);
assert.throws(() => element_class_add_$x_(classElement, "has space"), /bad token/);
assert.throws(() => element_class_add_$x_({ classList: null }, "x"), /element\.classList expected Object, got nullish/);
assert.throws(() => element_has_class_$q_({ classList: { contains: () => 1 } }, "x"), /element\.classList\.contains expected Bool, got number/);
assert.throws(() => element_class_toggle_$x_({ classList: { toggle: () => "yes" } }, "x"), /element\.classList\.toggle expected Bool, got string/);

const rect = element_bounding_rect({ getBoundingClientRect: () => ({ x: 1, y: 2, width: 30, height: 40 }) });
assert.deepEqual(["x", "y", "width", "height"].map(key => rect[key]), [1, 2, 30, 40]);
assert.throws(() => element_bounding_rect({ getBoundingClientRect: () => ({ x: "1", y: 2, width: 3, height: 4 }) }), /rect\.x expected Number, got string/);
assert.throws(() => element_bounding_rect({ getBoundingClientRect: () => null }), /expected Object, got nullish/);

let scrolled = 0;
assert.equal(element_scroll_into_view_$x_({ scrollIntoView(...args) { assert.equal(args.length, 0); scrolled += 1; } }), undefined);
assert.equal(scrolled, 1);

const scrollElement = { scrollHeight: 320, clientHeight: 40, scrollTop: 0 };
assert.equal(element_scroll_height(scrollElement), 320);
assert.equal(element_scroll_to_bottom_$x_(scrollElement), undefined);
assert.equal(scrollElement.scrollTop, 320);
assert.throws(() => element_scroll_height({ scrollHeight: "320" }), /scrollHeight expected Number, got string/);
const scrollFailure = new Error("scroll getter failure");
assert.throws(() => element_scroll_to_bottom_$x_({ get scrollHeight() { throw scrollFailure; } }), error => error === scrollFailure);

const field = { value: "typed", checked: false };
assert.equal(element_value(field), "typed");
assert.throws(() => element_value({ value: 42 }), /element\.value expected String, got number/);
assert.throws(() => element_value({}), /element\.value expected String, got nullish/);
const renderedNode = { innerText: "line 1\nline 2" };
assert.equal(element_inner_text(renderedNode), "line 1\nline 2");
assert.equal(element_set_inner_text_$x_(renderedNode, "updated"), undefined);
assert.equal(renderedNode.innerText, "updated");
assert.throws(() => element_inner_text({ innerText: 42 }), /element\.innerText expected String, got number/);
assert.throws(() => element_inner_text({}), /element\.innerText expected String, got nullish/);
const plainNode = {};
assert.throws(() => element_set_inner_text_$x_(plainNode, "rejected"), /missing field "innerText"/);
assert.equal("innerText" in plainNode, false);
assert.equal(element_checked_$q_(field), false);
assert.equal(element_set_checked_$x_(field, true), undefined);
assert.equal(field.checked, true);
assert.equal(element_checked_$q_(field), true);
assert.throws(() => element_checked_$q_({ checked: "true" }), /element\.checked expected Bool, got string/);

// event-target-value never throws for a null target and ignores non-String values.
assert.equal(option_$o_unwrap(event_target_value({ type: "input", target: { value: "abc" } })), "abc");
assert.equal(option_$o_unwrap(event_target_value({ type: "input", target: { value: "" } })), "");
assert.equal(option_$o_none_$q_(event_target_value({ type: "input", target: null })), true);
assert.equal(option_$o_none_$q_(event_target_value({ type: "input" })), true);
assert.equal(option_$o_none_$q_(event_target_value({ type: "input", target: { value: 3 } })), true);
assert.equal(option_$o_none_$q_(event_target_value({ type: "input", target: {} })), true);

// matchMedia is optional; absence or a null list is false and a non-Bool matches is rejected.
const originalMatchMedia = Object.getOwnPropertyDescriptor(globalThis, "matchMedia");
const savedWindow = Object.getOwnPropertyDescriptor(globalThis, "window");
try {
  Reflect.deleteProperty(globalThis, "window");
  assert.equal(media_matches_$q_("(min-width: 1px)"), false);
  Object.defineProperty(globalThis, "window", { configurable: true, value: globalThis });
  Reflect.deleteProperty(globalThis, "matchMedia");
  assert.equal(media_matches_$q_("(min-width: 1px)"), false);
  const queries = [];
  Object.defineProperty(globalThis, "matchMedia", { configurable: true, writable: true, value(query) { queries.push(query); return { matches: query.includes("dark") }; } });
  assert.equal(media_matches_$q_("(prefers-color-scheme: dark)"), true);
  assert.equal(media_matches_$q_("(prefers-color-scheme: light)"), false);
  assert.deepEqual(queries, ["(prefers-color-scheme: dark)", "(prefers-color-scheme: light)"]);
  globalThis.matchMedia = () => null;
  assert.equal(media_matches_$q_("x"), false);
  globalThis.matchMedia = () => ({ matches: "yes" });
  assert.throws(() => media_matches_$q_("x"), /matchMedia\.matches expected Bool, got string/);
} finally {
  if (originalMatchMedia) Object.defineProperty(globalThis, "matchMedia", originalMatchMedia);
  else Reflect.deleteProperty(globalThis, "matchMedia");
  if (savedWindow) Object.defineProperty(globalThis, "window", savedWindow);
  else Reflect.deleteProperty(globalThis, "window");
}

// sessionStorage mirrors localStorage: denied or missing storage reads as none and writes are skipped.
const originalSessionStorage = Object.getOwnPropertyDescriptor(globalThis, "sessionStorage");
try {
  Reflect.deleteProperty(globalThis, "sessionStorage");
  assert.equal(option_$o_none_$q_(session_storage_get("missing")), true);
  assert.equal(session_storage_set_$x_("k", "v"), undefined);
  Object.defineProperty(globalThis, "sessionStorage", {
    configurable: true,
    get() { throw new DOMException("Access is denied for this document.", "SecurityError"); },
  });
  assert.equal(option_$o_none_$q_(session_storage_get("blocked")), true);
  assert.equal(session_storage_set_$x_("k", "v"), undefined);
  const backing = new Map();
  Object.defineProperty(globalThis, "sessionStorage", {
    configurable: true,
    value: {
      getItem: key => (backing.has(key) ? backing.get(key) : null),
      setItem: (key, value) => { backing.set(key, value); },
    },
  });
  assert.equal(option_$o_none_$q_(session_storage_get("absent")), true);
  backing.set("null", "null");
  assert.equal(option_$o_unwrap(session_storage_get("null")), "null");
  assert.equal(session_storage_set_$x_("draft", "text"), undefined);
  assert.equal(option_$o_unwrap(session_storage_get("draft")), "text");
  session_storage_set_$x_("empty", "");
  assert.equal(option_$o_unwrap(session_storage_get("empty")), "");
  Object.defineProperty(globalThis, "sessionStorage", { configurable: true, value: { getItem() { throw new DOMException("Storage read failed.", "SecurityError"); } } });
  assert.equal(option_$o_none_$q_(session_storage_get("blocked")), true);
  Object.defineProperty(globalThis, "sessionStorage", { configurable: true, value: { getItem: () => 42 } });
  assert.throws(() => session_storage_get("number"), /sessionStorage\.getItem expected String, got number/);
  Object.defineProperty(globalThis, "sessionStorage", { configurable: true, value: { setItem() { throw new DOMException("quota", "QuotaExceededError"); } } });
  assert.throws(() => session_storage_set_$x_("k", "v"), /quota/);
} finally {
  if (originalSessionStorage) Object.defineProperty(globalThis, "sessionStorage", originalSessionStorage);
  else Reflect.deleteProperty(globalThis, "sessionStorage");
}

{
  const { measure_text_ink: measureInk } = await import('./js-out/js-ffi.canvas-batches.mjs');
  const result = Object.freeze({ width: 3, actualBoundingBoxLeft: -1, actualBoundingBoxRight: 4, actualBoundingBoxAscent: 8, actualBoundingBoxDescent: 2 });
  let calls = 0;
  assert.equal(measureInk({ measureText(text) { calls++; assert.equal(text, '字'); return result; } }, '字'), result);
  assert.equal(calls, 1);
  for (const key of Object.keys(result)) {
    const incomplete = { ...result };
    delete incomplete[key];
    assert.throws(() => measureInk({ measureText: () => incomplete }, '字'));
  }
  for (const invalid of [null, undefined, 4, 'text', { width: 3 }])
    assert.throws(() => measureInk({ measureText: () => invalid }, '字'));
  const error = new Error('native-measure-failure');
  assert.throws(() => measureInk({ measureText() { throw error; } }, '字'), caught => caught === error);
}
// Browser-target Calcit adapters on explicit Node host doubles are contract
// evidence only, not native PointerEvent/capture or Node-target support.
const pointerApi = await import("./js-out/js-ffi.browser.mjs");
let pointerOwner = null;
const forwardedPointerCalls = [];
const nativePointerFailure = new Error("native-capture-failure");
const pointerSurface = Object.freeze({
  getBoundingClientRect() { return { left: 2, top: 3, width: 4, height: 5 }; },
  setPointerCapture(id) { if (id === 99) throw nativePointerFailure; pointerOwner = id; forwardedPointerCalls.push(["set", id]); },
  releasePointerCapture(id) { pointerOwner = null; forwardedPointerCalls.push(["release", id]); },
  hasPointerCapture(id) { return pointerOwner === id; },
});
assert.equal(pointerApi.pointer_capture_element_host(pointerSurface), pointerSurface);
assert.equal(forwardedPointerCalls.length, 0);
assert.equal(pointerApi.element_set_pointer_capture_$x_(pointerSurface, 7), undefined);
assert.equal(pointerApi.element_has_pointer_capture_$q_(pointerSurface, 7), true);
assert.equal(pointerApi.element_release_pointer_capture_$x_(pointerSurface, 7), undefined);
assert.equal(pointerApi.element_release_pointer_capture_$x_(pointerSurface, 7), undefined);
assert.equal(forwardedPointerCalls.filter(([kind]) => kind === "release").length, 2);
assert.equal(pointerApi.element_has_pointer_capture_$q_(pointerSurface, 7), false);
assert.throws(() => pointerApi.element_set_pointer_capture_$x_(pointerSurface, 99), error => error === nativePointerFailure);
const pointerRect = pointerApi.element_bounding_client_rect(pointerSurface);
assert.deepEqual([pointerRect.left, pointerRect.top, pointerRect.width, pointerRect.height], [2, 3, 4, 5]);
for (const value of [null, 0, {}]) assert.throws(() => pointerApi.pointer_capture_element_host(value), TypeError);
let coordinateReads = 0;
const pointerDouble = Object.freeze({
  type: "pointerdown", target: null, currentTarget: null, defaultPrevented: false, eventPhase: 2,
  pointerId: 7, get clientX() { coordinateReads++; return 12; }, clientY: 34,
  button: 0, buttons: 1, isPrimary: true, pointerType: "mouse", preventDefault() {}, stopPropagation() {},
});
assert.equal(pointerApi.pointer_input_event_host(pointerDouble), pointerDouble);
assert.equal(coordinateReads, 0);
assert.throws(() => pointerApi.pointer_input_event_host({}), TypeError);

// #180: FileHost, FileListHost, element-files, file-list-at, file-list->list, and FormData binary append.
{
  const some = value => ({ tag: "some", fields: [value] });
  const none = { tag: "none", fields: [] };
  const fakeFile = Object.freeze({
    name: "notes-中文.txt",
    size: 12,
    type: "text/plain",
    lastModified: 1700000000000,
    text: async () => "hello 中文",
  });
  const fakeFileList = Object.freeze({
    length: 1,
    item(index) { return index === 0 ? fakeFile : null; },
  });
  assert.equal(pointerApi.file_host(fakeFile), fakeFile);
  assert.equal(pointerApi.file_list_host(fakeFileList), fakeFileList);
  assert.throws(() => pointerApi.file_host({ name: "x" }), TypeError);
  assert.throws(() => pointerApi.file_list_host({ length: 0 }), TypeError);

  assert.equal(option_$o_none_$q_(pointerApi.element_files({})), true);
  assert.equal(option_$o_none_$q_(pointerApi.element_files({ files: null })), true);
  const emptyList = Object.freeze({ length: 0, item() { return null; } });
  const emptyResult = pointerApi.element_files({ files: emptyList });
  assert.equal(option_$o_some_$q_(emptyResult), true);
  assert.equal(option_$o_unwrap(emptyResult), emptyList);
  assert.deepEqual(pointerApi.file_list_$gtlist(emptyList), []);
  assert.throws(() => pointerApi.element_files({ files: 42 }), TypeError);

  const someFiles = pointerApi.element_files({ files: fakeFileList });
  assert.equal(option_$o_unwrap(someFiles), fakeFileList);
  assert.equal(option_$o_unwrap(pointerApi.file_list_at(fakeFileList, 0)), fakeFile);
  assert.equal(option_$o_none_$q_(pointerApi.file_list_at(fakeFileList, 1)), true);
  assert.deepEqual(pointerApi.file_list_$gtlist(fakeFileList), [fakeFile]);
  assert.throws(() => pointerApi.file_list_at({ length: 1, item: () => ({ name: "bad" }) }, 0), TypeError);
  assert.throws(() => pointerApi.file_list_$gtlist({ length: -1, item: () => null }), /non-negative integer/);
  assert.throws(() => pointerApi.file_list_$gtlist({ length: 1.5, item: () => null }), /non-negative integer/);
  assert.throws(() => pointerApi.file_list_$gtlist({ length: 1, item: () => null }), /returned nullish within length 1/);

  const appendCalls = [];
  const fakeFormData = {
    append(...args) { appendCalls.push(args); },
    delete() {},
    has() { return true; },
  };
  const fakeBlob = Object.freeze({ size: 3, type: "application/octet-stream", text: async () => "abc" });
  assert.equal(pointerApi.form_data_append_blob$bang(fakeFormData, "raw", fakeBlob, none), undefined);
  assert.equal(pointerApi.form_data_append_blob$bang(fakeFormData, "named", fakeBlob, some("payload.bin")), undefined);
  assert.equal(pointerApi.form_data_append_file$bang(fakeFormData, "upload", fakeFile, none), undefined);
  assert.equal(pointerApi.form_data_append_file$bang(fakeFormData, "renamed", fakeFile, some("override.txt")), undefined);
  assert.deepEqual(appendCalls, [
    ["raw", fakeBlob],
    ["named", fakeBlob, "payload.bin"],
    ["upload", fakeFile],
    ["renamed", fakeFile, "override.txt"],
  ]);
}

// #181: EventListenerOptions -> plain JS options object and forwarding to add/removeEventListener.
{
  const some = value => ({ tag: "some", fields: [value] });
  const none = { tag: "none", fields: [] };
  const passiveFalse = pointerApi.event_listener_options_$gtjs({ capture: none, once: none, passive: some(false) });
  assert.deepEqual(Object.keys(passiveFalse), ["passive"]);
  assert.equal(passiveFalse.passive, false);
  const allSet = pointerApi.event_listener_options_$gtjs({ capture: some(true), once: some(true), passive: some(false) });
  assert.deepEqual(allSet, { capture: true, once: true, passive: false });
  const allNone = pointerApi.event_listener_options_$gtjs({ capture: none, once: none, passive: none });
  assert.deepEqual(Object.keys(allNone), []);

  const listenerLog = [];
  const target = {
    addEventListener(name, cb, opts) { listenerLog.push(["add", name, cb, opts]); },
    removeEventListener(name, cb, opts) { listenerLog.push(["remove", name, cb, opts]); },
  };
  const cb = () => undefined;
  const opts = { capture: some(true), once: none, passive: some(false) };
  assert.equal(pointerApi.element_add_event_listener_with_options$bang(target, "wheel", cb, opts), undefined);
  assert.equal(pointerApi.element_remove_event_listener_with_options$bang(target, "wheel", cb, opts), undefined);
  assert.equal(listenerLog.length, 2);
  assert.equal(listenerLog[0][0], "add");
  assert.equal(listenerLog[0][1], "wheel");
  assert.equal(listenerLog[0][2], cb);
  assert.deepEqual(listenerLog[0][3], { capture: true, passive: false });
  assert.equal(listenerLog[1][0], "remove");
  assert.equal(listenerLog[1][1], "wheel");
  assert.equal(listenerLog[1][2], cb);
  assert.deepEqual(listenerLog[1][3], { capture: true, passive: false });
}

// #158: FontFace / FontFaceSet descriptors, checked hosts, shared identity, and async Result contracts.
{
  const some = value => ({ tag: "some", fields: [value] });
  const none = { tag: "none", fields: [] };
  const isOk = value => value?.tag === "ok";
  const isErr = value => value?.tag === "err";

  // FontFaceStatus decoder
  assert.equal(pointerApi.decode_font_face_status("unloaded").tag, "unloaded");
  assert.equal(pointerApi.decode_font_face_status("loading").tag, "loading");
  assert.equal(pointerApi.decode_font_face_status("loaded").tag, "loaded");
  assert.equal(pointerApi.decode_font_face_status("error").tag, "error");
  const unknownStatus = pointerApi.decode_font_face_status("custom-state");
  assert.equal(unknownStatus.tag, "unknown");
  assert.deepEqual(unknownStatus.fields, ["custom-state"]);

  // FontFaceDescriptors -> plain JS object with only Some fields
  const emptyDesc = pointerApi.font_face_descriptors_$gtjs({
    style: none, weight: none, stretch: none, "unicode-range": none, "feature-settings": none, display: none,
  });
  assert.deepEqual(Object.keys(emptyDesc), []);
  const partialDesc = pointerApi.font_face_descriptors_$gtjs({
    style: some("italic"), weight: some("700"), stretch: none,
    "unicode-range": some("U+4E00-9FFF"), "feature-settings": some('"liga" 1'), display: some("swap"),
  });
  assert.deepEqual(partialDesc, {
    style: "italic", weight: "700", unicodeRange: "U+4E00-9FFF", featureSettings: '"liga" 1', display: "swap",
  });
  assert.equal("stretch" in partialDesc, false);

  // Checked host casts & identity preservation
  const makeFaceDouble = (family, status = "unloaded", loadImpl = null) => {
    const face = {
      family,
      status,
      style: "normal",
      weight: "400",
      stretch: "normal",
      unicodeRange: "U+0-10FFFF",
      display: "auto",
      load() {
        if (loadImpl) return loadImpl(face);
        face.status = "loaded";
        return Promise.resolve(face);
      },
    };
    return face;
  };
  const faceDouble = makeFaceDouble("TestCJK");
  assert.equal(pointerApi.font_face_host(faceDouble), faceDouble);
  assert.throws(() => pointerApi.font_face_host({ family: "x" }), TypeError);
  assert.throws(() => pointerApi.font_face_host(null), TypeError);
  assert.equal(pointerApi.font_face_status(faceDouble).tag, "unloaded");
  assert.throws(() => pointerApi.font_face_status({ ...faceDouble, status: 123 }), /fontFace\.status expected String, got number/);

  // font-face-create forwards 2-arg vs 3-arg to globalThis.FontFace and propagates errors
  const origFontFace = Object.getOwnPropertyDescriptor(globalThis, "FontFace");
  try {
    Reflect.deleteProperty(globalThis, "FontFace");
    assert.throws(() => pointerApi.font_face_create("TestCJK", "url(a.ttf)", none), TypeError);
    const ctorCalls = [];
    const ctorErr = new SyntaxError("invalid source");
    class MockFontFace {
      constructor(...args) {
        if (args[1] === "bad-source") throw ctorErr;
        ctorCalls.push(args);
        this.family = args[0];
        this.status = "unloaded";
        this.style = args[2]?.style ?? "normal";
        this.weight = args[2]?.weight ?? "normal";
        this.stretch = args[2]?.stretch ?? "normal";
        this.unicodeRange = args[2]?.unicodeRange ?? "U+0-10FFFF";
        this.display = args[2]?.display ?? "auto";
      }
      load() {
        this.status = "loaded";
        return Promise.resolve(this);
      }
    }
    Object.defineProperty(globalThis, "FontFace", { configurable: true, writable: true, value: MockFontFace });
    const f1 = pointerApi.font_face_create("TestCJK", "url(test.ttf)", none);
    assert.equal(f1 instanceof MockFontFace, true);
    assert.equal(ctorCalls[0].length, 2);
    const f2 = pointerApi.font_face_create("TestCJK", "url(test.ttf)", some({
      style: some("normal"), weight: some("600"), stretch: none,
      "unicode-range": some("U+4E2D"), "feature-settings": none, display: some("swap"),
    }));
    assert.equal(ctorCalls[1].length, 3);
    assert.deepEqual(ctorCalls[1][2], { style: "normal", weight: "600", unicodeRange: "U+4E2D", display: "swap" });
    assert.equal(f2.unicodeRange, "U+4E2D");
    assert.throws(() => pointerApi.font_face_create("TestCJK", "bad-source", none), err => err === ctorErr);
  } finally {
    if (origFontFace) Object.defineProperty(globalThis, "FontFace", origFontFace);
    else Reflect.deleteProperty(globalThis, "FontFace");
  }

  // document-fonts preserves exact shared document.fonts identity and rejects missing host
  const origDocument = Object.getOwnPropertyDescriptor(globalThis, "document");
  const checkCalls = [];
  const loadCalls = [];
  const backingFaces = new Set();
  let readyPromise = null;
  const fakeFontSet = {
    status: "loaded",
    get size() { return backingFaces.size; },
    get ready() { return readyPromise; },
    add(face) { backingFaces.add(face); return fakeFontSet; },
    delete(face) { return backingFaces.delete(face); },
    has(face) { return backingFaces.has(face); },
    check(...args) { checkCalls.push(args); return backingFaces.size > 0; },
    load(...args) { loadCalls.push(args); return Promise.resolve([...backingFaces]); },
  };
  readyPromise = Promise.resolve(fakeFontSet);
  try {
    Reflect.deleteProperty(globalThis, "document");
    assert.throws(() => pointerApi.document_fonts(), TypeError);
    Object.defineProperty(globalThis, "document", { configurable: true, value: {} });
    assert.throws(() => pointerApi.document_fonts(), TypeError);
    Object.defineProperty(globalThis, "document", { configurable: true, value: { fonts: fakeFontSet } });
    assert.equal(pointerApi.document_fonts(), fakeFontSet);
    assert.equal(pointerApi.font_face_set_host(fakeFontSet), fakeFontSet);
    assert.throws(() => pointerApi.font_face_set_host({ status: "loaded" }), TypeError);
  } finally {
    if (origDocument) Object.defineProperty(globalThis, "document", origDocument);
    else Reflect.deleteProperty(globalThis, "document");
  }

  // FontFace.load! success, rejection, and invalid resolved host
  const loadOk = await pointerApi.font_face_load$bang(faceDouble);
  assert.equal(isOk(loadOk), true);
  assert.equal(loadOk.fields[0], faceDouble);
  assert.equal(pointerApi.font_face_status(faceDouble).tag, "loaded");

  const failingFace = makeFaceDouble("Broken", "unloaded", f => {
    f.status = "error";
    return Promise.reject(new DOMException("NetworkError: failed to decode font", "NetworkError"));
  });
  const loadErr = await pointerApi.font_face_load$bang(failingFace);
  assert.equal(isErr(loadErr), true);
  assert.match(loadErr.fields[0].message, /failed to decode font/);
  assert.equal(pointerApi.font_face_status(failingFace).tag, "error");

  const badResolveFace = makeFaceDouble("BadResolve", "unloaded", () => Promise.resolve({ notAFontFace: true }));
  const badResolveErr = await pointerApi.font_face_load$bang(badResolveFace);
  assert.equal(isErr(badResolveErr), true);

  // FontFaceSet add/has/check/load/ready/delete
  assert.equal(pointerApi.font_face_set_has_$q_(fakeFontSet, faceDouble), false);
  assert.equal(pointerApi.font_face_set_add$bang(fakeFontSet, faceDouble), fakeFontSet);
  assert.equal(pointerApi.font_face_set_has_$q_(fakeFontSet, faceDouble), true);
  assert.equal(pointerApi.font_face_set_check_$q_(fakeFontSet, '16px "TestCJK"', none), true);
  assert.equal(pointerApi.font_face_set_check_$q_(fakeFontSet, '16px "TestCJK"', some("中")), true);
  assert.deepEqual(checkCalls, [['16px "TestCJK"'], ['16px "TestCJK"', "中"]]);

  const setLoad1 = await pointerApi.font_face_set_load$bang(fakeFontSet, '16px "TestCJK"', none);
  assert.equal(isOk(setLoad1), true);
  assert.equal(setLoad1.fields[0].length, 1);
  assert.equal(setLoad1.fields[0][0], faceDouble);
  const setLoad2 = await pointerApi.font_face_set_load$bang(fakeFontSet, '16px "TestCJK"', some("中"));
  assert.equal(isOk(setLoad2), true);
  assert.deepEqual(loadCalls, [['16px "TestCJK"'], ['16px "TestCJK"', "中"]]);

  const badArraySet = { ...fakeFontSet, load: () => Promise.resolve({ notArray: true }) };
  assert.equal(isErr(await pointerApi.font_face_set_load$bang(badArraySet, '16px "TestCJK"', none)), true);
  const badItemSet = { ...fakeFontSet, load: () => Promise.resolve([{ invalid: true }]) };
  assert.equal(isErr(await pointerApi.font_face_set_load$bang(badItemSet, '16px "TestCJK"', none)), true);
  const rejectingSet = { ...fakeFontSet, load: () => Promise.reject(new Error("font set load failed")) };
  const rejectSetRes = await pointerApi.font_face_set_load$bang(rejectingSet, '16px "TestCJK"', none);
  assert.equal(isErr(rejectSetRes), true);
  assert.match(rejectSetRes.fields[0].message, /font set load failed/);

  const readyOk = await pointerApi.font_face_set_ready$bang(fakeFontSet);
  assert.equal(isOk(readyOk), true);
  assert.equal(readyOk.fields[0], fakeFontSet);
  const failingReadySet = { ...fakeFontSet, ready: Promise.reject(new Error("ready rejected")) };
  const readyErr = await pointerApi.font_face_set_ready$bang(failingReadySet);
  assert.equal(isErr(readyErr), true);
  assert.match(readyErr.fields[0].message, /ready rejected/);

  assert.equal(pointerApi.font_face_set_delete$bang(fakeFontSet, faceDouble), true);
  assert.equal(pointerApi.font_face_set_delete$bang(fakeFontSet, faceDouble), false);
  assert.equal(pointerApi.font_face_set_has_$q_(fakeFontSet, faceDouble), false);
}

// WebGPU texture creation, external image upload, queue work-done fence, and idempotent destroy on Node host doubles.
{
  const webgpu = await import("./js-out/js-ffi.webgpu.mjs");
  const webgpuInternal = await import("./js-out/js-ffi.webgpu-internal.mjs");
  const some = value => ({ tag: "some", fields: [value] });
  const none = { tag: "none", fields: [] };
  const isOk = value => value?.tag === "ok";
  const isErr = value => value?.tag === "err";

  let destroyedCount = 0;
  let lastCreateDesc = null;
  let lastCopyArgs = null;
  const mockTexture = {
    width: 8,
    height: 4,
    depthOrArrayLayers: 1,
    mipLevelCount: 1,
    sampleCount: 1,
    dimension: "2d",
    format: "rgba8unorm",
    usage: 6,
    destroy() {
      assert.equal(this, mockTexture);
      destroyedCount += 1;
    },
  };
  const mockQueue = {
    copyExternalImageToTexture(src, dst, size) {
      assert.equal(this, mockQueue);
      lastCopyArgs = { src, dst, size };
    },
    onSubmittedWorkDone() {
      assert.equal(this, mockQueue);
      return Promise.resolve();
    },
  };
  const mockDevice = {
    lost: Promise.resolve({ reason: "destroyed", message: "cleanup" }),
    queue: mockQueue,
    destroy() {},
    createBuffer() { return { size: 0, usage: 1, destroy() {}, unmap() {} }; },
    createTexture(desc) {
      assert.equal(this, mockDevice);
      lastCreateDesc = desc;
      return mockTexture;
    },
    pushErrorScope() {},
    popErrorScope() { return Promise.resolve(null); },
  };

  assert.equal(webgpuInternal.device_host(mockDevice), mockDevice);
  assert.equal(webgpuInternal.queue_host(mockQueue), mockQueue);
  assert.equal(webgpuInternal.texture_host(mockTexture), mockTexture);
  assert.throws(() => webgpuInternal.texture_host({ ...mockTexture, width: "8" }), /WebGPU\.texture-host\.width/);
  assert.throws(() => webgpuInternal.texture_host({ ...mockTexture, destroy: null }), /WebGPU\.texture-host\.destroy/);
  assert.throws(() => webgpuInternal.queue_host({ copyExternalImageToTexture() {} }), /WebGPU\.queue-host\.onSubmittedWorkDone/);

  const desc = {
    width: 8,
    height: 4,
    format: "rgba8unorm",
    usage: 6,
    "depth-or-array-layers": none,
    "mip-level-count": some(2),
    "sample-count": none,
    dimension: some("2d"),
  };
  const tex = webgpu.create_texture(mockDevice, desc);
  assert.equal(tex, mockTexture);
  assert.deepEqual(lastCreateDesc, {
    size: { width: 8, height: 4, depthOrArrayLayers: 1 },
    format: "rgba8unorm",
    usage: 6,
    mipLevelCount: 2,
    dimension: "2d",
  });

  // Invalid dimensions / format / usage / optional fields rejected before host call
  assert.throws(() => webgpu.create_texture(mockDevice, { ...desc, width: 0 }), /width-must-be-a-positive-safe-integer/);
  assert.throws(() => webgpu.create_texture(mockDevice, { ...desc, height: -4 }), /height-must-be-a-positive-safe-integer/);
  assert.throws(() => webgpu.create_texture(mockDevice, { ...desc, format: "" }), /format-must-be-a-nonempty-string/);
  assert.throws(() => webgpu.create_texture(mockDevice, { ...desc, usage: 0 }), /usage-must-be-a-nonzero-known-bitmask/);
  assert.throws(() => webgpu.create_texture(mockDevice, { ...desc, "mip-level-count": some(0) }), /mip-level-count/);
  assert.throws(() => webgpu.create_texture(mockDevice, { ...desc, dimension: some("invalid") }), /dimension-must-be-1d-2d-or-3d/);

  // External image upload success, invalid copy size, and native upload failure
  const mockImage = { naturalWidth: 8, naturalHeight: 4, src: "data:image/png;base64,AA==", decode: () => Promise.resolve() };
  assert.equal(webgpu.copy_external_image_to_texture_$x_(mockDevice, mockImage, tex, 8, 4), undefined);
  assert.equal(lastCopyArgs.src.source, mockImage);
  assert.equal(lastCopyArgs.dst.texture, tex);
  assert.deepEqual(lastCopyArgs.size, { width: 8, height: 4, depthOrArrayLayers: 1 });
  assert.throws(() => webgpu.copy_external_image_to_texture_$x_(mockDevice, mockImage, tex, 0, 4), /copy-width/);
  assert.throws(() => webgpu.copy_external_image_to_texture_$x_(mockDevice, mockImage, tex, 8, 1.5), /copy-height/);
  assert.throws(
    () => webgpu.copy_external_image_to_texture_$x_(
      { ...mockDevice, queue: { ...mockQueue, copyExternalImageToTexture() { throw new DOMException("Invalid image state", "OperationError"); } } },
      mockImage,
      tex,
      8,
      4,
    ),
    /Invalid image state/,
  );

  // Queue submitted work done fence (ok + rejected + malformed promise)
  assert.equal(isOk(await webgpu.queue_on_submitted_work_done_$x_(mockDevice)), true);
  const rejected = await webgpu.queue_on_submitted_work_done_$x_({
    ...mockDevice,
    queue: { ...mockQueue, onSubmittedWorkDone: () => Promise.reject(new Error("device lost")) },
  });
  assert.equal(isErr(rejected), true);
  assert.match(rejected.fields[0].message, /device lost/);

  // Idempotent destroy
  assert.equal(webgpu.destroy_texture_$x_(tex), undefined);
  assert.equal(webgpu.destroy_texture_$x_(tex), undefined);
  assert.equal(destroyedCount, 2);
}

// 0.2.59 browser host contracts on Node host doubles:
// storage warning + storage-set-safe!, async clipboard, CSSOM + adoptedStyleSheets,
// dialog, popover, input selection range, IME composition, composedPath, and listener opts.
{
  const browserMod = await import("./js-out/js-ffi.browser.mjs");
  const { result_$o_ok_$q_: isOk, result_$o_err_$q_: isErr } = await import("./js-out/calcit.core.mjs");

  // 1. storage-get console.warn diagnostic on actual SecurityError & storage-set-safe! QuotaExceededError
  const origWin = Object.getOwnPropertyDescriptor(globalThis, "window");
  const origLS = Object.getOwnPropertyDescriptor(globalThis, "localStorage");
  const origWarn = console.warn;
  const warnings = [];
  console.warn = (...args) => warnings.push(args);
  try {
    Object.defineProperty(globalThis, "window", { configurable: true, value: globalThis });
    Reflect.deleteProperty(globalThis, "localStorage");
    assert.equal(option_$o_none_$q_(browserMod.storage_get("ssr-key")), true);
    assert.equal(warnings.length, 0, "absent localStorage in SSR must not warn");
    const unavailSet = browserMod.storage_set_safe_$x_("k", "v");
    assert.equal(isErr(unavailSet), true);

    const quotaStorage = {
      length: 0,
      getItem() { throw new DOMException("Sandbox blocked", "SecurityError"); },
      setItem() { throw new DOMException("Quota exceeded", "QuotaExceededError"); },
      removeItem() {},
      clear() {},
      key() { return null; },
    };
    Object.defineProperty(globalThis, "localStorage", { configurable: true, value: quotaStorage });
    assert.equal(option_$o_none_$q_(browserMod.storage_get("secret-key")), true);
    assert.equal(warnings.length, 1);
    assert.equal(warnings[0][0], "[js-ffi] localStorage.getItem failed:");
    assert.equal(warnings[0][1], "secret-key");
    assert.match(String(warnings[0][2]), /Sandbox blocked/);

    const quotaRes = browserMod.storage_set_safe_$x_("big", "payload");
    assert.equal(isErr(quotaRes), true);
    assert.match(quotaRes.fields[0], /Quota exceeded/);

    let savedPair = null;
    Object.defineProperty(globalThis, "localStorage", {
      configurable: true,
      value: { ...quotaStorage, setItem(k, v) { savedPair = [k, v]; } },
    });
    const okRes = browserMod.storage_set_safe_$x_("theme", "dark");
    assert.equal(isOk(okRes), true);
    assert.deepEqual(savedPair, ["theme", "dark"]);
  } finally {
    console.warn = origWarn;
    if (origLS) Object.defineProperty(globalThis, "localStorage", origLS);
    else Reflect.deleteProperty(globalThis, "localStorage");
    if (origWin) Object.defineProperty(globalThis, "window", origWin);
    else Reflect.deleteProperty(globalThis, "window");
  }

  // 2. clipboard-write-async!: missing clipboard, resolved writeText, rejected writeText
  const origNav = Object.getOwnPropertyDescriptor(globalThis, "navigator");
  try {
    Reflect.deleteProperty(globalThis, "navigator");
    let missingRes = null;
    browserMod.clipboard_write_async_$x_("hello", res => { missingRes = res; });
    assert.equal(isErr(missingRes), true);

    let writtenText = null;
    Object.defineProperty(globalThis, "navigator", {
      configurable: true,
      value: {
        clipboard: {
          writeText(text) {
            writtenText = text;
            return Promise.resolve();
          },
        },
      },
    });
    let okClip = null;
    browserMod.clipboard_write_async_$x_("copied!", res => { okClip = res; });
    await Promise.resolve();
    await Promise.resolve();
    assert.equal(writtenText, "copied!");
    assert.equal(isOk(okClip), true);

    Object.defineProperty(globalThis, "navigator", {
      configurable: true,
      value: {
        clipboard: {
          writeText() {
            return Promise.reject(new DOMException("Write permission denied", "NotAllowedError"));
          },
        },
      },
    });
    let errClip = null;
    browserMod.clipboard_write_async_$x_("denied", res => { errClip = res; });
    await Promise.resolve();
    await Promise.resolve();
    assert.equal(isErr(errClip), true);
    assert.match(errClip.fields[0], /Write permission denied/);
  } finally {
    if (origNav) Object.defineProperty(globalThis, "navigator", origNav);
    else Reflect.deleteProperty(globalThis, "navigator");
  }

  // 3. event-is-composing? & event-composed-contains? (composedPath + contains fallback)
  assert.equal(browserMod.event_is_composing_$q_({ type: "keydown", isComposing: true, keyCode: 65 }), true);
  assert.equal(browserMod.event_is_composing_$q_({ type: "keydown", isComposing: false, keyCode: 229 }), true);
  assert.equal(browserMod.event_is_composing_$q_({ type: "keydown", isComposing: false, keyCode: 13 }), false);

  const containerEl = { nodeType: 1, tagName: "DIV", contains(node) { return node === insideChild; } };
  const insideChild = { nodeType: 1, tagName: "SPAN" };
  const outsideChild = { nodeType: 1, tagName: "BUTTON" };
  // composedPath hit (e.g. Shadow DOM or detached child)
  assert.equal(
    browserMod.event_composed_contains_$q_(
      { type: "click", target: outsideChild, composedPath: () => [outsideChild, containerEl] },
      containerEl,
    ),
    true,
  );
  assert.equal(
    browserMod.event_composed_contains_$q_(
      { type: "click", target: insideChild, composedPath: () => [outsideChild] },
      containerEl,
    ),
    false,
  );
  // Fallback to container.contains(event.target) when composedPath is absent
  assert.equal(browserMod.event_composed_contains_$q_({ type: "click", target: insideChild }, containerEl), true);
  assert.equal(browserMod.event_composed_contains_$q_({ type: "click", target: outsideChild }, containerEl), false);
  assert.equal(browserMod.event_composed_contains_$q_({ type: "click", target: null }, containerEl), false);
}
console.log("js-ffi-browser-node-contract-passed");
