# Only the previously reviewed FFI boundary definitions may use unsafe-coerce.
def limits: {
  "js-ffi.browser/document-host": 1,
  "js-ffi.browser/element-host": 1,
  "js-ffi.browser/event-host": 1,
  "js-ffi.browser/event-target-element": 1,
  "js-ffi.browser/keyboard-event-host": 1,
  "js-ffi.browser/mouse-event-host": 1,
  "js-ffi.browser/pointer-event-host": 1,
  "js-ffi.browser/selectable-element-host": 1,
  "js-ffi.contract/expect-function": 1,
  "js-ffi.contract/expect-object": 1,
  "js-ffi.node/buffer-from-string": 1,
  "js-ffi.webgpu-internal/buffer-host": 1
};

length == 1
and (.[0].data.definitions | type == "array")
and (limits as $limits | all(.[0].data.definitions[];
  ($limits[.id] // 0) as $limit
  | (.occurrences | length <= $limit and all(.[]; .kind == "unsafe-coerce" and .intent == "explicit-unsafe"))))
