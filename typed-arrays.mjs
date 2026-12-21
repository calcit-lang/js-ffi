// Cross-runtime host boundary. The caller only receives an opaque token;
// every exported typed array is a fresh copy, never the retained snapshot.
const float32Snapshots = new WeakMap();

function requireSnapshot(snapshot) {
  const values = snapshot !== null && typeof snapshot === 'object' && float32Snapshots.get(snapshot);
  if (values === undefined) throw new TypeError('Float32 snapshot required');
  return values;
}

function requireIndex(value, limit, label) {
  if (!Number.isSafeInteger(value) || value < 0 || value > limit) {
    throw new RangeError(`${label} must be a safe integer within 0..${limit}`);
  }
}

function requireLength(value, label) {
  if (!Number.isSafeInteger(value) || value < 0) {
    throw new RangeError(`${label} must be a nonnegative safe integer`);
  }
}

function requireArrayBuffer(buffer) {
  if (!(buffer instanceof ArrayBuffer)) {
    throw new TypeError('ArrayBuffer required');
  }
  return buffer;
}

function requireTypedArray(source, Ctor, name) {
  if (!(source instanceof Ctor)) {
    throw new TypeError(`${name} required`);
  }
  if (typeof SharedArrayBuffer !== 'undefined' && source.buffer instanceof SharedArrayBuffer) {
    throw new TypeError(`SharedArrayBuffer-backed ${name} is not supported`);
  }
  return source;
}

function requireSubarrayRange(length, start, end, name) {
  requireIndex(start, length, `${name} start`);
  requireIndex(end, length, `${name} end`);
  if (start > end) {
    throw new RangeError(`${name} start (${start}) must not exceed end (${end})`);
  }
}

function requireViewRange(buffer, byteOffset, length, bytesPerElement, name) {
  requireArrayBuffer(buffer);
  requireLength(byteOffset, `${name} byteOffset`);
  requireLength(length, `${name} length`);
  if (byteOffset % bytesPerElement !== 0) {
    throw new RangeError(`${name} byteOffset (${byteOffset}) must be aligned to ${bytesPerElement} bytes`);
  }
  const byteLength = length * bytesPerElement;
  if (!Number.isSafeInteger(byteLength) || byteOffset + byteLength > buffer.byteLength) {
    throw new RangeError(`${name} view (${byteOffset} + ${byteLength}) exceeds ArrayBuffer byteLength (${buffer.byteLength})`);
  }
}

function requireIntRange(value, min, max, label) {
  if (!Number.isSafeInteger(value) || value < min || value > max) {
    throw new RangeError(`${label} must be an integer within ${min}..${max}`);
  }
}

/** Allocate a zero-initialized same-realm ArrayBuffer. */
export function allocArrayBuffer(byteLength) {
  requireLength(byteLength, 'ArrayBuffer byteLength');
  return new ArrayBuffer(byteLength);
}

/** Read byteLength of a validated same-realm ArrayBuffer. */
export function arrayBufferByteLength(buffer) {
  return requireArrayBuffer(buffer).byteLength;
}

/** Create a zero-copy DataView over a validated byte range of an ArrayBuffer. */
export function createDataView(buffer, byteOffset, byteLength) {
  requireArrayBuffer(buffer);
  requireLength(byteOffset, 'DataView byteOffset');
  requireLength(byteLength, 'DataView byteLength');
  if (byteOffset + byteLength > buffer.byteLength) {
    throw new RangeError(`DataView range (${byteOffset} + ${byteLength}) exceeds ArrayBuffer byteLength (${buffer.byteLength})`);
  }
  return new DataView(buffer, byteOffset, byteLength);
}

/** Allocate a zero-initialized same-realm Float32Array. */
export function allocFloat32(length) {
  requireLength(length, 'Float32Array length');
  return new Float32Array(length);
}

/** Create a zero-copy Float32Array view over an ArrayBuffer. */
export function float32View(buffer, byteOffset, length) {
  requireViewRange(buffer, byteOffset, length, 4, 'Float32Array');
  return new Float32Array(buffer, byteOffset, length);
}

/** Bounds-checked read from a mutable Float32Array. */
export function float32ArrayAt(source, index) {
  const arr = requireTypedArray(source, Float32Array, 'Float32Array');
  requireIndex(index, arr.length - 1, 'Float32Array index');
  return arr[index];
}

/** Bounds-checked finite write to a mutable Float32Array. */
export function float32ArraySetAt(source, index, value) {
  const arr = requireTypedArray(source, Float32Array, 'Float32Array');
  requireIndex(index, arr.length - 1, 'Float32Array index');
  if (typeof value !== 'number' || !Number.isFinite(value)) {
    throw new RangeError('Float32Array value must be a finite number');
  }
  arr[index] = value;
}

/** Bounds-checked zero-copy subarray of a Float32Array. */
export function float32ArraySubarray(source, start, end) {
  const arr = requireTypedArray(source, Float32Array, 'Float32Array');
  requireSubarrayRange(arr.length, start, end, 'Float32Array');
  return arr.subarray(start, end);
}

/** Allocate a zero-initialized same-realm Uint8Array. */
export function allocUint8(length) {
  requireLength(length, 'Uint8Array length');
  return new Uint8Array(length);
}

/** Create a zero-copy Uint8Array view over an ArrayBuffer. */
export function uint8View(buffer, byteOffset, length) {
  requireViewRange(buffer, byteOffset, length, 1, 'Uint8Array');
  return new Uint8Array(buffer, byteOffset, length);
}

/** Bounds-checked read from a Uint8Array. */
export function uint8At(source, index) {
  const arr = requireTypedArray(source, Uint8Array, 'Uint8Array');
  requireIndex(index, arr.length - 1, 'Uint8Array index');
  return arr[index];
}

/** Bounds-checked write to a Uint8Array. */
export function uint8SetAt(source, index, value) {
  const arr = requireTypedArray(source, Uint8Array, 'Uint8Array');
  requireIndex(index, arr.length - 1, 'Uint8Array index');
  requireIntRange(value, 0, 255, 'Uint8Array value');
  arr[index] = value;
}

/** Bounds-checked zero-copy subarray of a Uint8Array. */
export function uint8Subarray(source, start, end) {
  const arr = requireTypedArray(source, Uint8Array, 'Uint8Array');
  requireSubarrayRange(arr.length, start, end, 'Uint8Array');
  return arr.subarray(start, end);
}

/** Allocate a zero-initialized same-realm Uint16Array. */
export function allocUint16(length) {
  requireLength(length, 'Uint16Array length');
  return new Uint16Array(length);
}

/** Create a zero-copy Uint16Array view over an ArrayBuffer. */
export function uint16View(buffer, byteOffset, length) {
  requireViewRange(buffer, byteOffset, length, 2, 'Uint16Array');
  return new Uint16Array(buffer, byteOffset, length);
}

/** Bounds-checked read from a Uint16Array. */
export function uint16At(source, index) {
  const arr = requireTypedArray(source, Uint16Array, 'Uint16Array');
  requireIndex(index, arr.length - 1, 'Uint16Array index');
  return arr[index];
}

/** Bounds-checked write to a Uint16Array. */
export function uint16SetAt(source, index, value) {
  const arr = requireTypedArray(source, Uint16Array, 'Uint16Array');
  requireIndex(index, arr.length - 1, 'Uint16Array index');
  requireIntRange(value, 0, 65535, 'Uint16Array value');
  arr[index] = value;
}

/** Bounds-checked zero-copy subarray of a Uint16Array. */
export function uint16Subarray(source, start, end) {
  const arr = requireTypedArray(source, Uint16Array, 'Uint16Array');
  requireSubarrayRange(arr.length, start, end, 'Uint16Array');
  return arr.subarray(start, end);
}

/** Allocate a zero-initialized same-realm Uint32Array. */
export function allocUint32(length) {
  requireLength(length, 'Uint32Array length');
  return new Uint32Array(length);
}

/** Create a zero-copy Uint32Array view over an ArrayBuffer. */
export function uint32View(buffer, byteOffset, length) {
  requireViewRange(buffer, byteOffset, length, 4, 'Uint32Array');
  return new Uint32Array(buffer, byteOffset, length);
}

/** Bounds-checked read from a Uint32Array. */
export function uint32At(source, index) {
  const arr = requireTypedArray(source, Uint32Array, 'Uint32Array');
  requireIndex(index, arr.length - 1, 'Uint32Array index');
  return arr[index];
}

/** Bounds-checked write to a Uint32Array. */
export function uint32SetAt(source, index, value) {
  const arr = requireTypedArray(source, Uint32Array, 'Uint32Array');
  requireIndex(index, arr.length - 1, 'Uint32Array index');
  requireIntRange(value, 0, 4294967295, 'Uint32Array value');
  arr[index] = value;
}

/** Bounds-checked zero-copy subarray of a Uint32Array. */
export function uint32Subarray(source, start, end) {
  const arr = requireTypedArray(source, Uint32Array, 'Uint32Array');
  requireSubarrayRange(arr.length, start, end, 'Uint32Array');
  return arr.subarray(start, end);
}

/** Allocate a zero-initialized same-realm Int32Array. */
export function allocInt32(length) {
  requireLength(length, 'Int32Array length');
  return new Int32Array(length);
}

/** Create a zero-copy Int32Array view over an ArrayBuffer. */
export function int32View(buffer, byteOffset, length) {
  requireViewRange(buffer, byteOffset, length, 4, 'Int32Array');
  return new Int32Array(buffer, byteOffset, length);
}

/** Bounds-checked read from an Int32Array. */
export function int32At(source, index) {
  const arr = requireTypedArray(source, Int32Array, 'Int32Array');
  requireIndex(index, arr.length - 1, 'Int32Array index');
  return arr[index];
}

/** Bounds-checked write to an Int32Array. */
export function int32SetAt(source, index, value) {
  const arr = requireTypedArray(source, Int32Array, 'Int32Array');
  requireIndex(index, arr.length - 1, 'Int32Array index');
  requireIntRange(value, -2147483648, 2147483647, 'Int32Array value');
  arr[index] = value;
}

/** Bounds-checked zero-copy subarray of an Int32Array. */
export function int32Subarray(source, start, end) {
  const arr = requireTypedArray(source, Int32Array, 'Int32Array');
  requireSubarrayRange(arr.length, start, end, 'Int32Array');
  return arr.subarray(start, end);
}

/** Copy a same-realm Float32Array into an immutable, opaque host snapshot. */
export function snapshotFloat32(source) {
  if (!(source instanceof Float32Array)) throw new TypeError('Float32Array source required');
  if (typeof SharedArrayBuffer !== 'undefined' && source.buffer instanceof SharedArrayBuffer) {
    throw new TypeError('SharedArrayBuffer source is not a stable snapshot');
  }
  const copy = new Float32Array(source);
  for (let index = 0; index < copy.length; index++) {
    if (!Number.isFinite(copy[index])) throw new RangeError(`Float32 source has non-finite value at ${index}`);
  }
  const snapshot = Object.freeze({});
  float32Snapshots.set(snapshot, copy);
  return snapshot;
}

export function float32Length(snapshot) {
  return requireSnapshot(snapshot).length;
}

export function float32ByteLength(snapshot) {
  return requireSnapshot(snapshot).byteLength;
}

export function float32At(snapshot, index) {
  const values = requireSnapshot(snapshot);
  requireIndex(index, values.length - 1, 'Float32 index');
  return values[index];
}

/** Return a mutable copy of a bounded range, suitable for upload or testing. */
export function float32CopyRange(snapshot, start, count) {
  const values = requireSnapshot(snapshot);
  requireIndex(start, values.length, 'Float32 range start');
  requireIndex(count, values.length - start, 'Float32 range count');
  return new Float32Array(values.subarray(start, start + count));
}
