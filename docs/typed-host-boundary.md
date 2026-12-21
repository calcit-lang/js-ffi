---
title: "Typed JavaScript host boundary"
summary: "Choose browser, Node, and shared adapters while decoding JavaScript values into typed Calcit data at one explicit boundary"
scope: "module"
kind: "guide"
category: "features"
aliases:
  - "js ffi"
  - "JavaScript interop"
  - "browser host"
  - "Node host"
  - "external object trait"
  - "JS FFI contract violation"
  - "JavaScript 边界"
entry_for:
  - "js-ffi.shared"
  - "js-ffi.browser"
  - "js-ffi.node"
  - "js-ffi.contract"
---

# Typed JavaScript host boundary

`js-ffi` keeps JavaScript capabilities at a narrow, typed boundary. Application updaters, Recollect projections, and Respo render functions should consume Calcit-owned values rather than reading host globals directly.

## Pick one runtime surface

- `js-ffi.shared` provides normalized values and small host contracts available to both JavaScript targets.
- `js-ffi.browser` owns DOM, storage, viewport, browser events, and browser timers.
- `js-ffi.node` owns process, filesystem, environment, and path capabilities.
- `js-ffi.contract` validates opaque host values before an adapter promises a concrete Calcit type.

Do not import browser and Node namespaces into each other. Put cross-runtime data in `shared`, and keep target-specific effects in the corresponding adapter layer.

## Decode before returning typed data

External-object traits describe the smallest stable capability required from a host object. They preserve host identity without making arbitrary JavaScript objects structurally typed. Public adapters should then copy stable data into Struct, Enum, `Option<T>`, `Result<T, E>`, or another concrete Calcit value.

```cirru.no-check
ns app.main $ :require
  js-ffi.contract :as contract
  js-ffi.node :as node

def current-directory $ fn ()
  ; node/cwd validates the opaque process.cwd result before returning String.
  node/cwd
```

Use `contract/expect-string`, `expect-number`, `expect-bool`, `expect-object`, `expect-function`, and `object-field` when adding a new adapter. A failed contract reports `JS FFI contract violation` at the boundary instead of allowing an incorrectly typed value into business code.

`js-ffi.contract` 边界解码器有意保留 4 处运行时类型谓词（`expect-bool` 中的 `bool?`、`expect-number` 中的 `number?`、`expect-string` 中的 `string?` 和 `expect-object` 中的 `type-of`）：前三者依赖带 `:guard` 的基础谓词在不引入 `unsafe-coerce` 的前提下将不透明 JS 值收窄为具体 Calcit 类型，`expect-object` 则通过 `type-of` 排除在 JS 中同样具有 `typeof === "object"` 的 Calcit 自有值；因此默认质量门禁以 `calcit calcit.cirru --check-only` 和 `calcit analyze weak-types --only legacy-migration` 核对这 4 处受审阅的边界守卫，而不对本库强制开启 `--deny-migration-warnings`。

Browser adapters that turn an opaque value into a DOM external trait check its kind first. `browser/host-kind?` reports whether a value has the documented shape of an element, event, keyboard event, mouse event, pointer event, or selectable text control, and `browser/expect-host-kind` raises a contract violation otherwise. `selectable-element-host` requires callable `setSelectionRange` and `select`, plus a string `value`, preserving the text-control boundary while checking the method promised by `DomSelectableHost`. These shallow checks do not prove DOM provenance or future method behavior.

`element-host`, `event-host` and the other `*-host` adapters use it to reject values without the documented host shape at the boundary. Structurally matching JavaScript objects can pass; these checks do not establish DOM identity. `event-target-element` returns none when the event target does not match the documented element shape.

Keep `JsNullish<T>` on external trait members whose JavaScript contract permits
`null` or `undefined`. Normalize it immediately with `js-nullish->option`, or
decode it through an `expect-*` guard when absence is itself a contract error.
Do not translate a host nullish value into Calcit `nil`, and do not let opaque
`JsObject` values flow into application state.

`DomElementHost` 只声明通用元素能力，不混入输入专属的 `value`/`placeholder`。
`JsNullish` 允许成员值为空，不表示该成员可以不存在；不能把普通 div/canvas 当成输入框。
读取值用 `element-value`，专属字段访问使用最小 `DomValueHost`/`DomPlaceholderHost`。
现有 setter 在实际写入位置执行受检转换，保留对象身份和宿主异常；成员存在性检查
不读取 getter，不会为了通过转换给普通元素新增字段。这个修复已随维护分支正式
`0.2.6` 发布，main 的同步仍须按后续正式 tag 安装，不用分支/hash 代替发布配对。

渲染文本 `innerText` 与原始文本 `textContent` 语义不同：`textContent` 属于所有
`DomElementHost`，直接读写原始 DOM 文本节点；`innerText` 仅属于 HTML 渲染元素，
会受 CSS 可见性（如 `display: none`）与换行布局影响。因此 `DomElementHost` 同样
不直接声明 `:inner-text`，而是提供 `element-inner-text` / `element-set-inner-text!`
与最小可写能力 `DomInnerTextHost`：读取时通过 `contract/expect-string` 校验返回值，
写入前先用 `js-cast` 检查 `innerText` 成员存在，在 SVG 等非 HTML 元素上于写入前失败，
不添加伪造属性。

文件输入与二进制 `FormData` 字段同样保持受检边界：`FileHost` 继承 `BlobHost` 并暴露
只读 `:name` 与 `:last-modified`；`FileListHost` 暴露 `:length` 与可空 `.item`。
`element-files` 返回 `Option<FileListHost>`，区分未选文件的文件输入框（`Some` 空列表）
与不具备 `files` 的普通元素（`None`），对非 `FileList` 真值通过 `js-cast` 拒绝。
`file-list-at` 与 `file-list->list` 逐项校验 `FileHost` 与非负整数长度，不对未知宿主
伪造同构列表。`form-data-append-blob!` / `form-data-append-file!` 接受 `Option String`
作为可选文件名：`None` 调用原生二参 `append`（保留 `File.name`），`Some` 调用三参重载，
不破坏既有 `form-data-append!` 的字符串合同。

浏览器事件监听选项通过具名结构体 `EventListenerOptions`（`:capture`、`:once`、`:passive`，
均为 `Option Bool`）与 `add-event-listener-with-options!` / `document-add-event-listener-with-options!` /
`element-add-event-listener-with-options!` 及对应的 `remove-*-with-options!` 暴露。
仅将 `Some` 字段写入传给宿主的 options 对象，保留 `{passive: false}` 等真实输入合同，
同时保持既有无选项监听入口完全兼容。

浏览器字体加载通过 `FontFaceHost`、`FontFaceSetHost`、`FontFaceStatus` 与 `FontFaceDescriptors`
暴露受检边界，不引入排版框架或上层资源调度：
- `font-face-create` 接受家族名 `String`、CSS 源字符串（如 `url(...)` / `local(...)`）与可选
  `Option FontFaceDescriptors`（仅将 `Some` 字段映射为原生 `style`/`weight`/`stretch`/`unicodeRange`/`featureSettings`/`display`），
  构造原生 `FontFace` 并保留原生构造异常；`document-fonts` 经 `js-cast` 返回共享的 `document.fonts`
  实例身份，不复制模块状态。
- `font-face-status` 将 `FontFace.status` 解码为 `FontFaceStatus`（`:unloaded`、`:loading`、`:loaded`、`:error`、`:unknown String`）；
  `FontFaceHost` 与 `FontFaceSetHost` 的字段均保持只读。
- 异步入口 `font-face-load!`、`font-face-set-load!` 与 `font-face-set-ready!` 沿用 `ImageHost.decode` / `image-decode!`
  的 `:async` + `Result<T, JsError>` 合同：成功时保留宿主对象身份并逐项校验返回列表，失败时将拒绝的
  Promise 归一化为 `Result :err JsError`，不吞掉错误也不假装 ready。
- `font-face-set-add!`、`font-face-set-delete!`、`font-face-set-has?` 与 `font-face-set-check?`（支持可选样例文本 `Option String`）
  直接转发原生 `FontFaceSet` 语义：首次删除已加入的 `FontFace` 返回 `true`，重复删除返回 `false`，已加载的实例可再次 `add!` 复用。
- 在 `node` 目标下引用这些 `:target :browser` 入口会被静态拒绝（`E_TARGET_MISMATCH`）；若在无 `document` / `FontFace`
  的宿主环境直接执行，会立即抛出原生 `TypeError` 或边界契约错误，不提供伪造的成功回退。

WebGPU texture 生命周期通过 `js-ffi.webgpu` 的 `TextureHost`、`TextureDescriptor` 与队列适配暴露，
不引入上层 Scene、资源版本或缓存语义：
- `TextureHost` 以只读字段暴露 `width`/`height`/`depth-or-array-layers`/`mip-level-count`/`sample-count`/`dimension`/`format`/`usage`
  与 `.destroy` 方法，并在返回前经 `js-cast` 与边界解码器校验；`DeviceHost` 同步暴露 `:queue` 与 `.create-texture`。
- `create-texture` 接受 `DeviceHost` 与 `TextureDescriptor`，先在 Calcit 侧校验正安全整数尺寸、非空 `format`、
  合法 `GPUTextureUsage` 位掩码及可选 `depth-or-array-layers`/`mip-level-count`/`sample-count`/`dimension`（缺省
  `depth-or-array-layers` 传 `1`，其余 `None` 不写入宿主对象），再交由原生 `device.createTexture` 与 WebGPU error scope 校验。
- `copy-external-image-to-texture!` 校验正安全整数拷贝宽高与 `device.queue`，通过
  `device.queue.copyExternalImageToTexture({source: image}, {texture}, {width, height, depthOrArrayLayers: 1})`
  将 `browser/ImageHost` 上传到 `TextureHost`，原生上传异常与 WebGPU validation error 保持原样报告。
- `destroy-texture!` 直接调用 `texture.destroy()`，保留 WebGPU 幂等销毁语义；`queue-on-submitted-work-done!`
  作为 `:async` 入口等待 `device.queue.onSubmittedWorkDone()` 并将同步异常或 Promise rejection 归一化为
  `Result<Unit, JsError>`，供调用方实现 fence-safe 释放。

`shared/url-parse` 接受 `String` 与可选 `Option String` 基址（利用 Calcit 尾部 `Option`
省略语法可直接单参调用 `(shared/url-parse |https://example.com)`）：当基址省略或为 `None`
时直接调用原生一参 `new URL(input)`（保留 `http:example.com` → `http://example.com/` 等
原生单参语义，拒绝相对路径输入）；传入 `Some base` 时调用原生二参 `new URL(input, base)`
并保留原生 `TypeError`。既有二参 `shared/url-create`（`Fn String String (-> UrlHost)`）
完全保留兼容，无需通过空字符串或伪基址绕过单参语义，也不引入 `unsafe-coerce`。

Node `Buffer` 在 JS 运行时属于 `Uint8Array` / Calcit `Buffer` 数据值而非外部宿主对象，
因此 `js-cast` 会明确拒绝 `Buffer`（这不是编译器缺陷）。在 `js-ffi.node` 中：
- 接收外部 Node API（如 WebSocket 消息事件）传入的已有 `Buffer` 时，使用 `node/node-buffer?`
  判断并通过 `node/buffer-host` 经 `Buffer.isBuffer` 受检适配为 `BufferHost`；纯
  `Uint8Array`、普通对象、原始值与 `null`/`undefined` 会在边界直接报
  `JS FFI contract violation`。
- 按编码构造或解码完整 `Buffer` 时，使用封闭枚举 `node/BufferEncoding`（`:utf8`、`:base64`、
  `:base64url`、`:hex`、`:latin1`、`:ascii`、`:utf16le`）配合 `node/buffer-from-encoding`
  与 `node/buffer->string-with-encoding`（既有 `node/buffer-from-string` 与 `node/buffer->string`
  保持 UTF-8 兼容并复用 `buffer-host` 边界），完整保留原生 `Buffer.from` 与
  `Buffer.prototype.toString` 语义（包括保留 UTF-8 BOM 及非法字节替换为 `U+FFFD`，
  不用 `TextDecoder` 静默替换）。
- 一次性 `Buffer.toString` 与增量流解码语义不同：不要对未设置编码的二进制 Node `Readable`
  流逐 chunk 调用 `buffer->string`（跨 chunk 的多字节 UTF-8 字符会被截断为替换字符）；
  对于文本流，应先调用 `setEncoding("utf8")` 再监听 `data`（如 `request-body-text` 与
  `response-body-text` 的做法）。

Any function containing a host operation or `unsafe-coerce` must declare
`:features $ #{} :js-ffi`. The quality baseline records every reviewed
assertion per definition, while runtime contract tests cover both accepted and
rejected host shapes.

## Realtime application placement

Browser event listeners, timers, storage, and network callbacks are asynchronous inputs. Decode them into typed operations or messages, dispatch them through the application's bounded event path, and let the serial updater own state transitions. Keep listener identity so teardown can remove the exact callback that was registered.

On the Node side, treat process and filesystem access as system capabilities. Convert failures and nullable results before they cross into persistent state or protocol messages. JavaScript callbacks are not durable state and must not bypass revision, acknowledgement, or resynchronization rules.

Even small built-in objects should expose a named capability when a literal
member is used. For example, `ProcessArgvHost` declares only an opaque/nullish
`:length`; `node/argv-count` coerces `process.argv` to that trait inside its
adapter, reads the declared member, and validates it with `contract/expect-number`.

## Validation layers

### 指针输入与元素捕获候选（#149；未发布）

`browser/PointerInputEventHost`继承`EventHost`，暴露只读pointer-id/client-x/client-y/button/buttons/primary?/pointer-type；旧`PointerEventHost`的layer坐标入口保留，避免强迫旧手势调用者接受新字段。`pointer-input-event-host`通过受检`js-cast`检查成员形状，不复制事件、不读取字段getter，也不对字段值域或方法结果作深层解码。

`PointerCaptureElementHost`只要求原生setPointerCapture/releasePointerCapture/hasPointerCapture/getBoundingClientRect，不混入表单或focus能力。对应三个capture适配直接转发，不加幂等、路由、退出或所有权策略；active pointer、断开元素与错误ID的行为遵从浏览器。`element-bounding-client-rect`返回受检的只读`DOMRectHost`视图（left/top/width/height），单位CSS px，不缓存、不乘DPR、不做逆矩阵。

独立Calcit例程`examples/pointer-capture.cirru`演示显式申请捕获与读取client/bounds；测试JS只驱动真实Chromium输入。原browser runner验证实际按下、移到元素外仍投递、抬起释放、一次lostpointercapture，以及捕获时移除元素后的原生释放/重复release；synthetic PointerEvent与Node替身不冒充active pointer。原公共类型门禁拒绝错误surface、错误ID类型、缺参与DOMRect字段写入。原生NotFoundError及宿主异常保留；受检转换不代表native/WASM支持。未合并/发布的候选不能让Quamolit提前更新tag，发布后再替换本地trait，Scene/命中/捕获所有权仍归Quamolit。

### URLSearchParams 的受检转换

`shared/search-params-create` 构造原生 URLSearchParams 后，通过 `js-cast` 与现有 `UrlSearchParamsHost` 声明检查 `size` 字段是否存在、映射后的 `get/has/set/delete/forEach/toString` 是否可调用。成功返回同一宿主对象，字段检查不读取 getter，也不调用方法来探测能力。普通 Calcit 模块继续通过 `:require` 调用现有入口及方法，不增加 JS 包或新的转换 API。

原生构造器仍负责 URLSearchParams 的具体值语义，抛出的异常原样传播；`search-params-get` 继续把 nullish 结果归一化为 Option。受检转换会提早拒绝不完整的构造结果，但不验证任意替代构造器的字段值、方法签名或返回值。方法 getter 失败时，错误保留原始 cause。声明的 `:js-ffi` 边界没有变成 native/WASM 的执行支持。

用 `calcit test js-ffi.shared/search-params-create --require-match` 验证附带的类型/方法合同；用 `yarn test:node` 与 `yarn test:browser` 执行真实宿主和已有 query-string recipe，核对冻结对象身份、this、单次构造、非法成员和错误。附带测试检查函数合同，不执行 native 中不可用的 JavaScript 构造器；实际执行证据由 Node/Chromium 提供。

Static schemas prove the Calcit-facing API. Node and browser smoke tests prove that real host objects still satisfy the declared contracts. Run both: a concrete return schema cannot by itself prove the runtime shape of a JavaScript global.
