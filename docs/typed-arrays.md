# TypedArray 零拷贝宿主句柄、BufferSource 与 Float32 快照

公开入口是跨 Node 和浏览器共用的 Calcit 命名空间 `js-ffi.typed-arrays`，供通用宿主绑定、Canvas 与 [`WebGPU-Art/webgpu-ffi.calcit`](https://github.com/WebGPU-Art/webgpu-ffi.calcit) 统一复用二进制缓冲契约；`typed-arrays.mjs` 为同包内部的校验与分配实现。

## 零拷贝缓冲句柄与 `BufferSource`

- 外部对象 trait：`ArrayBufferHost`、`DataViewHost`、`Float32ArrayHost`、`Uint32ArrayHost`、`Uint16ArrayHost`、`Uint8ArrayHost`、`Int32ArrayHost`。
- 外部联合类型：`BufferSource`（`defunion BufferSource ArrayBufferHost Float32ArrayHost Uint8ArrayHost Uint16ArrayHost Uint32ArrayHost Int32ArrayHost DataViewHost`，带 `:external-union` FFI 标记），可直接作为接收原生 `BufferSource` 的宿主参数类型。
- 分配与共享视图：`alloc-array-buffer`、`array-buffer-byte-length`、`data-view`；各 TypedArray 提供 `alloc-*`、`*-view`（在既有 `ArrayBufferHost` 指定字节偏移与元素数量上建立零拷贝视图）、按索引读写（`*-at` / `*-set-at!`，其中 Float32 为 `float32-array-at` / `float32-array-set-at!`）与零拷贝切片（`*-subarray` / `float32-array-subarray`）。

## 不可变 Float32 快照

- `Float32SnapshotHost` 与 `snapshot-float32`、`float32-length`、`float32-byte-length`、`float32-at`、`float32-copy-range` 提供防御性复制快照。
- `snapshot-float32` 校验有限数值并复制底层数据，返回冻结的不透明句柄；后续修改原 `Float32ArrayHost` 不会影响已登记快照，`float32-copy-range` 则按有界范围生成新的可变 `Float32ArrayHost` 副本。

## 限制

- 所有宿主句柄要求同一 realm 的原生 `ArrayBuffer`、TypedArray 或 `DataView`，并拒绝 `SharedArrayBuffer` 背板。
- 索引、字节偏移与长度参数必须为范围内的非负安全整数，视图偏移还须满足对应元素字节对齐。
- 零拷贝句柄直接共享底层 `ArrayBuffer` 内存，需要不可变快照语义的场景应显式调用 `snapshot-float32`。
