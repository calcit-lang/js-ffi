# js-ffi

<a href="https://repo.calcit-lang.org/calcit-viewer/?repo=calcit-lang/js-ffi" target="_blank" rel="noopener noreferrer">Browse <code>calcit.cirru</code> online in Calcit Viewer</a>

Typed JavaScript FFI definitions for Calcit. This package is independent: it exists to make the boundary between Calcit and host
JavaScript explicit, checkable, and reusable across Calcit projects.

`js-ffi.shared/regex-match-first` returns `Option String` for the first result of native `String.match`. No match returns `None`; an empty match returns `Some |`. RegExp flags and `lastIndex` follow native JavaScript behavior. It is available from Git tag 0.2.32. Use 0.2.33 or newer for matching module provenance metadata.

## 0.2.55：配对 Calcit 0.74.3、零拷贝 TypedArray / BufferSource 与生态边界

`0.2.55` 配对正式 Calcit CLI 与 `@calcit/procs` `0.74.3`（需 `Calcit 0.74.3+`），汇总自 `0.2.54` 以来落地的类型化 JS FFI 能力：

- **零拷贝二进制缓冲与 `BufferSource`（`js-ffi.typed-arrays`）**：在既有不可变快照 `Float32SnapshotHost` 之外，新增同 realm 零拷贝宿主能力 trait `ArrayBufferHost`、TypedArray 宿主 trait（`Float32ArrayHost`、`Uint32ArrayHost`、`Uint16ArrayHost`、`Uint8ArrayHost`、`Int32ArrayHost`）、`DataViewHost`，以及外部联合类型 `BufferSource`（`:ffi {:backend :js, :kind :external-union}` 的 `defunion`），配套提供分配（`alloc-array-buffer`、`alloc-float32`、`alloc-uint32`、`alloc-uint16`、`alloc-uint8`、`alloc-int32`）、共享底层缓冲视图（`float32-view`、`uint32-view`、`uint16-view`、`uint8-view`、`int32-view`、`data-view`）、按索引读写与零拷贝 `subarray` 辅助函数。
- **名义字典序列化与参数化 `JsPromise<T>`**：名义位掩码类型（`BufferUsage`、`TextureUsage`、`ShaderStage`）实现 `BitFlags` 与内置 `JsDictScalar`（投影为 `JsDictScalarValue`）；结构化配置项（`EventListenerOptions`、`FontFaceDescriptors`、内部纹理描述符载荷）直接通过 `to-js-dict` 序列化为宿主普通对象；异步宿主 trait（`BlobHost`、`FontFaceHost`、`FontFaceSetHost`、`ImageHost`、`GpuHost`、`AdapterHost`、`DeviceHost` 等）的方法与属性统一使用参数化 `JsPromise<T>` 声明载荷类型。
- **生态模块职责边界**：`calcit-lang/js-ffi` 负责通用浏览器与 Node 宿主绑定、受检边界契约（`js-ffi.contract`）、Canvas2D 原生绘制与批次（`js-ffi.canvas-batches`）以及跨运行时复用的 `js-ffi.typed-arrays`（含 `BufferSource`）；完整的 WebGPU 管线能力与类型化描述符在 [`WebGPU-Art/webgpu-ffi.calcit`](https://github.com/WebGPU-Art/webgpu-ffi.calcit) 维护，本仓库内的 `js-ffi.webgpu` 与 `js-ffi.webgpu-capabilities` 作为向后兼容基础层保留。

```cirru
let
    buf $ typed-arrays/alloc-array-buffer 16
    f32 $ typed-arrays/float32-view buf 0 4
    view $ typed-arrays/data-view buf 0 16
  typed-arrays/float32-array-set-at! f32 0 1.5
  .set-uint32! view 4 42 true
```

升级时将 `deps.cirru` 的 `:calcit-version` 与 npm `@calcit/procs` 同步至 `0.74.3`，固定 `calcit-lang/js-ffi@0.2.55` 后运行 `caps --strict` 并重新编译生成 JS。

## 0.2.43：Promise 观察回调效果

使用者继续配对 Calcit 和 `@calcit/procs` 0.62.0-alpha.3；调用 `promise-observe!` 或 `PromiseHost` 的观察操作时，调用方须声明 `:io`、`:state` 能力，即使传入的回调是纯函数也一样；纯回调仍可使用。Promise 值和错误处理逻辑不变。待 0.2.43 Git tag 发布后再更新依赖；alpha.4 迁移仍由 [#249](https://github.com/calcit-lang/js-ffi/issues/249) 跟踪。

## 0.2.42：配对 Calcit 0.62.0-alpha.3

使用者需配套 Calcit 0.62.0-alpha.3（Typed Core JS 后端与强制 `CoreLint`），并使用已发布的 `0.2.42` tag 后重新生成 JavaScript（`0.2.42` 替代此前未完整收尾的 `0.2.41` tag）。自 `0.2.40` 起，`append-child!` 改为返回 `DomElementHost`（不再使用泛型 `T`）；在 Typed Core JS 运行时下，`contract/expect-object` 也接受原生 JS 数组（`:list`），其余宿主 API 和 Node、浏览器合同保持不变。已发布的 0.2.40 配对 0.62.0-alpha.2，0.2.39 配对 0.61.0，0.2.38 配对 0.60.1，0.2.37 配对 0.58.2，0.2.36 配对 0.58.1，0.2.35 配对 0.58.0，0.2.34 配对 0.57.0，0.2.33 配对 0.53.0。

## 0.2.30：配对 Calcit 0.52.0

已发布的 `0.2.30` 配对正式 Calcit 和 `@calcit/procs` `0.52.0`，在 `0.2.29` 基础上于 `js-ffi.shared` 新增类型安全的正则宿主封装 `RegExpHost`、`RegexMatch` 及 `regex-create`、`regex-test?`、`regex-replace-with`。下游应统一依赖图、重新安装及生成 JavaScript。

## 0.2.28：配对 Calcit 0.51.0

已发布的 `0.2.28` 配对正式 Calcit 和 `@calcit/procs` `0.51.0`；已发布的 `0.2.27` 配对 `0.49.0`，`0.2.26` tag 保留对 `0.46.0` 的配对。四个接收不透明宿主值的类型校验入口明确声明开放解码，保持原有值检查及 Node/browser 合同；它们会产生 `W_RUNTIME_TYPE_PREDICATE`，启用 `--deny-migration-warnings` 时会阻断。

## 0.2.26：配对 Calcit 0.46.0

已发布 `0.2.26` 配对正式 Calcit 和 `@calcit/procs` 0.46.0；已发布的 0.2.25 配对 Calcit 0.45.1。下游需待正式 tag 发布后更新依赖、重新安装并生成 JS；现有宿主 API 和 Node/browser 合同保持不变。

## 0.2.23：文本控件的选区快照

`text-selection-host` 检查宿主是否有文本值与选区字段，保留原对象身份；`text-selection` 检查字段值并返回 `TextSelection`。起止位置为 `Option Number`，不支持选区的 input 返回 `None`；文本长度及选区位置均使用浏览器的 UTF-16 code unit。错误字段类型会报错，不把空选区默认为 0。支持 input、textarea 和其他 frame 创建的控件；使用 Calcit 0.44.0，在正式 tag 发布后升级依赖并重新生成 JS。

```cirru
let
    host $ browser/text-selection-host raw-input
    selection $ browser/text-selection host
  match (:end selection)
    (:some offset) (println offset $ :text-length selection)
    (:none) (println |selection-unavailable)
```

## 0.2.22：受检浏览器拖拽能力

使用 `drag-event-host` 和 `data-transfer-host` 受检访问原生拖拽事件及读写数据的能力；`dataTransfer` 可能为 null，调用方应先处理缺失再校验传输对象。适配器保留原宿主对象身份，不依赖 `instanceof`，支持其他 frame 创建的事件。使用正式 Calcit 0.44.0，发布正式 tag 后更新依赖并重新生成 JS。

```cirru
let
    drag $ browser/drag-event-host native-event
  match (js-nullish->option (js-get drag :data-transfer))
    (:some transfer)
      let
          checked $ browser/data-transfer-host transfer
        .set-data! checked |text/plain |hello
    (:none) &unit
```

## 0.2.21：卸载和调度回调的效果合同

`set-before-unload!`、浏览器 `set-timeout!`、`request-animation-frame!`、Node `set-timeout!` 和共享 `queue-microtask!` 的回调支持 `:io` 和 `:state` 效果。事件、句柄和取消行为不变；使用正式 Calcit 0.44.0，更新依赖后重新生成 JS。

## 0.2.20：浏览器事件回调的效果合同

Window、Document 和元素的类型化事件注册及移除接口现接受带 `:io` 和 `:state` 的 `EventHost` 回调；纯回调仍可使用。事件传递、回调身份和移除行为不变。使用正式 Calcit 0.44.0，固定正式 tag 后重新安装依赖并生成 JS。

## 0.2.18

请配对使用正式 Calcit CLI 和 `@calcit/procs` 0.43.0，安装依赖后重新生成 Node 和浏览器 JS。
Calcit 0.37.0 的项目继续使用已发布的 Git 标签 0.2.14。

Node 和浏览器入口分别检查各自的宿主 API。DOM 克隆和 dataset 访问复用具名接口，
逐定义 unsafe 预算收紧为 51 处。
`WindowHost.postMessage` 的数据参数继续接受开放载荷，由浏览器的结构化克隆规则校验。

## 0.2.14（Calcit 0.37.0）

使用者注意：CLI、`deps.cirru :calcit-version` 与 `@calcit/procs` 同步正式 **0.37.0**。
Calcit 0.37.0 把旧类型写法（引号复合类型、`& T` 变长参数、字符串 type slot）和未绑定的 type slot
改为载入错误，并且对依赖同样生效，所以下游升级到 0.37 前需要先固定本版本的 Git tag。
本库源码在 0.37.0 下无需改写：`edit format` 无变化，宿主实现、公开 schema、Node/browser 分离、
质量基线与测试保持不变。重新安装精确依赖图并重新生成 JS。

## 历史 0.2.13：配对正式 Calcit 0.35.1

使用者注意：CLI、`deps.cirru :calcit-version` 与 `@calcit/procs` 同步正式 **0.35.1**；
消费者固定已发布 Git tag 后，重新安装精确图、核验工具链并重新生成 JS。
本 patch 对齐工具链，保留宿主实现、公开 schema、Node/browser 分离与原类型和质量门禁。
0.35.1 加强集合字面量实参检查，下游原先未被报告的错误参数需在入口按实际合同修复。
本库不新增宿主 API、强转、测试框架或质量预算。运行与发布结果见 PR，候选不等于已发布。

## 历史 0.2.12：配对正式 Calcit 0.35.0

使用者注意：本候选要求 CLI、`deps.cirru :calcit-version` 和 `@calcit/procs` 同时使用 **0.35.0**。下游应在正式 Git tag 发布后固定 `calcit-lang/js-ffi@0.2.12`，重新安装依赖、运行 `caps verify --toolchain` 并重新生成 JS；旧 0.2.11 tag 保留原工具链合同。

本次通过官方 `edit format` 迁移类型专用位置的复合类型写法，保留宿主实现、公开 API、回调合同、Node/browser 分离及原类型和质量门禁。源码检查和代码生成不能代替运行时验收；正式发布状态以同名 Git tag 为准。

## 0.2.11：受检文本选中宿主与 Calcit 0.34.2

使用者注意：候选 0.2.11 配对正式 CLI / `@calcit/procs` 0.34.2。`selectable-element-host` 现在会在入口拒绝缺失或不可调用 `select` 的对象，避免转换成功后才在 `.select!` 报 TypeError；正常 input/textarea、返回对象身份和选中文字行为保持。仍保留原 `setSelectionRange`/字符串 `value` 要求，不扩大可接受宿主范围。下游固定正式 Git tag 后重新生成 JS，旧 tag 不移动。

本次修复共享 JS asset 的浅检查，与公开 `DomSelectableHost.select` 方法对齐，见 [#201](https://github.com/calcit-lang/js-ffi/issues/201)。不增加编译器规则、unsafe 或质量预算；检查不证明 DOM 来源、getter 或之后的调用不会抛错。原 API 目录、Node/browser 分离、真实浏览器与类型门禁保留；不发布 npm、不部署站点或服务。

本地验收：363 个 API 目录记录、13 个 recipes、Node 145 / browser 299 个公共定义、完整 strict、原质量门禁、5 项附带测试、Node 扩展 21 项、真实 Chromium 2696 个断言及原生指针捕获通过；WebGPU 因无 adapter 跳过，不声称 GPU 运行验收。immutable 安装和浏览器构建通过，Snapshot、公开 schema、工作流与预算文件均未改。

## 0.2.10：配对 Calcit 0.34.0

使用者注意：候选 0.2.10 要求 CLI 与 `@calcit/procs` 同时使用正式 0.34.0；下游固定已发布 Git tag 后重新生成 JS，并运行 `caps verify --toolchain`。本轮对齐工具链与规范类型写法，保留宿主接口、Node/browser 分离和原质量门禁；不发布 npm，不增加运行时信任。发布状态以同名 Git tag 为准。

## 0.2.9：配对 Calcit 0.32.1

使用者注意：0.2.8 已发布并配对 0.32.0，tag 不移动。0.2.9 把 CLI / `@calcit/procs` 升级到 0.32.1，
Snapshot 与公开合同相对 0.2.8 不变。下游固定 0.2.9 后重新生成 JS，并运行
`caps verify --toolchain`。以 PR 精确提交的 CI 结果为准。

以下为先前发布记录。

## 0.31.0 历史版本与工具链

使用者影响：本候选为正式 Calcit CLI / `@calcit/procs` `0.31.0` 准备新的
JS-FFI Git patch `0.2.7`。现有 `0.2.5` / `0.2.6` tag 均属于 0.30.1 维护线，
不覆盖或移动；main 的 0.31 迁移不会自动进入这些旧 tag。下游须等 0.2.7 实际发布后，
协调完整依赖图并重新生成 JS，不能把兼容编译等同于旧 tag 已声明配对新工具链。

本次只修正 deps/package 的发布版本及当前说明，相对当前 main 不改 Snapshot、宿主
实现、公开合同、测试、原质量预算或工作流；原 Node/真实浏览器合同和完整 strict 保留。
仅发布 Git tag，不发布 npm，也没有 Demo 或服务部署。详见 [发布配对记录](https://github.com/calcit-lang/js-ffi/issues/195)。
原 Node 测试的三处已删除 Option 导出改为公开 `nil->option`：固定非空文本和函数仍为 Some，
无请求体的 null 为 None，保留原请求、回调和断言。

当前模块版本与 Calcit CLI 版本以 `deps.cirru` 为准，JS runtime 精确版本在 `package.json` 中声明；CLI 与 `@calcit/procs` 必须配对。下游固定已发布的模块 tag，安装后运行 `caps verify --toolchain`，再运行应用原有的类型检查、Node/浏览器测试和构建。main 上的新迁移不自动进入旧 tag。

### DOM 输入能力与主线修复

维护分支正式 `0.2.6` 已修复 [#187](https://github.com/calcit-lang/js-ffi/issues/187)，
当前 main 已同步该修复，并保留此前的数据定义元类型与旧 API 迁移；本次将这些已合并实现
配对正式 0.31 工具链准备 0.2.7。候选不等于已发布版本，旧 tag 的工具链合同保持。

普通 `div`/`canvas` 没有输入专属的 `value`/`placeholder`，`DomElementHost` 不再承诺这两个字段。
直接访问这两个字段的 Calcit 代码需改用 `element-value` 或最小 `DomValueHost`/
`DomPlaceholderHost`；原 setter 入口保持，先受检转换再写入。合法 `input`/`textarea`
保持值、对象身份和写入异常；普通元素会在写入前拒绝，不增加假 expando 属性。
这只检查所需成员存在及方法可调用，不保证 getter 值、任意 DOM/SVG 或所有浏览器。
现有真实 Chromium 测试覆盖上述四种元素及拒绝路径，质量基线不变。

### 已发布 0.2.5：正式 Calcit 0.30.1 与旧构造写法迁移

消费者需将 Calcit CLI 与 `@calcit/procs` 同时升级到正式 **0.30.1**，并固定发布后的模块 tag；本地候选或 main 不代表已发版。公开宿主 API、输入/输出类型、异步与错误行为不变；不发布 npm 包，也没有 Demo 或服务部署。

将 28 处旧 Enum 构造和 1 处旧 Struct 构造迁移到命名构造器，原宿主实现、备用 Cirru body、断言边界及测试目的不变。完整 strict 纳入原工作流，Node/browser 公共定义仍按目标分别检查，原质量预算不放宽。旧版本对 file-backed `path-join` 未选中 body 的证明诊断见已关闭的 [Calcit #2056](https://github.com/calcit-lang/calcit/issues/2056)；不会通过修改未执行的 body 来制造“证明”。正式配对及运行验收以本次 CI 为准，宿主实现仍需运行时契约测试，不宣称编译器证明了 JavaScript。

以下是历史版本的兼容说明，不是当前工具链安装指令。

### 0.2.4：共享滚动与浏览器宿主能力

新增浏览器接口 `element-scroll-height` 和 `element-scroll-to-bottom!`，供 HN Reader 的展开高度及 Termina 的日志滚动复用；下游固定对应正式 tag，不使用 main/hash 替代发布依赖。前者检查真实 scrollHeight 为 Number，后者立即将它赋给 scrollTop，由 DOM 自行限制范围；不平滑滚动、不改用 clientHeight、不吞掉 getter/setter 错误。既有 API 与 0.29.3 CLI/procs 配对不变，不新增 unsafe 或放宽质量预算。对应 [#179](https://github.com/calcit-lang/js-ffi/issues/179)。

API 目录改从官方 `query schema` 的规范视图生成既有 tagged `schemaData`，不再自行解析整个 Snapshot；保留目录格式及失败退出行为。回归复用现有 Node 宿主合同、浏览器和 API 工具测试，不增加独立验证脚本。

相对正式 0.2.3，本版还包含 main 已合入的原生指针捕获与 DOMRect（#176）、类型化 Canvas surface（#175）及文本墨迹边界（#177）；不是仅发布滚动改动。使用这些新增能力的下游须固定本次正式 tag，并继续运行各自的真实浏览器验收。

### 0.2.3：请求体回调与 Calcit 0.29.3

候选配对正式 Calcit 与 `@calcit/procs` 0.29.3。Node 请求体的 error/end
监听器明确返回 Unit；URLSearchParams 的空 Ref 有实际 Map/List 类型上下文，
保留重复键覆盖和 pairs 顺序。文件存在检查和 fetch 返回值复用已有边界检查。
不新增宿主 API、强转、验证脚本或质量预算；只有正式 tag 发布后，下游才能使用。
完整 `fix --workflow strict` 对 file-backed `path-join` 的备用 Cirru body 仍报告
返回证明缺失，来源问题见 [Calcit #2056](https://github.com/calcit-lang/calcit/issues/2056)；
不通过修改不会执行的备用代码来宣称实际 JS 已受检。

### 0.2.2：随机数边界检查与 Calcit 0.29.1

发布准备：`browser/random` 复用现有 `contract/expect-number` 校验宿主返回值，
替代未经检查的强转；正常数值与随机调用次数不变。CLI 与 `@calcit/procs`
配对到正式 0.29.1。公开 API、Node 和 Chromium 测试保持原有入口，
不增加单独校验脚本。只有正式 tag 发布后，下游才能使用 0.2.2。

### 0.2.1：稳定 Calcit 0.29.0

当前候选将已有 alpha.17 的 API 与宿主实现配对到稳定 Calcit / `@calcit/procs` 0.29.0，不增加宿主接口或扩大类型信任。公开定义门禁使用 `--check-only --ns`，保留 Node/browser 分离、完整覆盖和原有质量预算及宿主测试。只有稳定 release tag 发布后，下游才应使用 `calcit-lang/js-ffi@0.2.1`；本地版本号或编译成功不代表发布完成。

### 0.2.1-alpha.13：匹配 Calcit 0.29.0-alpha.2

历史版本 alpha.13 将 Calcit CLI 与 npm `@calcit/procs` 对齐 **`0.29.0-alpha.2`**，使消费者能使用该版本的类型推导、EDN 边界和继承方法查询修复。模块 API 与宿主实现不变；对应升级顺序见 [alpha.13 说明](docs/releases/0.2.1-alpha.13.md)。alpha.12 对应下面的 alpha.1 工具链。

### 0.2.1-alpha.12：匹配 Calcit 0.29.0-alpha.1

已发布的 [0.2.1-alpha.12](https://github.com/calcit-lang/js-ffi/releases/tag/0.2.1-alpha.12) 要求 Calcit CLI 与 npm `@calcit/procs` **同时使用 `0.29.0-alpha.1`**。`KeyboardEventHost` 与 `MouseEventHost` 通过 `'requires EventHost` 继承事件共享成员，可直接传给要求 `EventHost` 的位置；`normalize-error` 补充 String 校验以满足新的 lowering 证明。同时包含 23 个增量宿主 API 与 Promise 合同收紧：executor 的 resolve/reject 都使用完整 Fn，观察 payload 经过 decoder 后再进入具体类型。验证和升级步骤见 [alpha.12 说明](docs/releases/0.2.1-alpha.12.md)。模块版本与 CLI/runtime 版本不同，升级时一起核对 `deps.cirru`、npm 精确版本和 `caps verify --toolchain`。

### 0.2.1-alpha.11：匹配 Calcit 0.28 工具链

历史版本 [0.2.1-alpha.11](https://github.com/calcit-lang/js-ffi/releases/tag/0.2.1-alpha.11) 要求 Calcit CLI 与 npm `@calcit/procs` **同时使用 `0.28.0-alpha.3`**。它包含 Option 方法迁移及浏览器 trait 类型引用修正，保持原有宿主、错误和异步语义。对应的验证和升级步骤见 [alpha.11 说明](docs/releases/0.2.1-alpha.11.md)；旧 tag 不会随 main 更新，也不包含 alpha.12 的 Promise 合同修正。

### 0.2.1-alpha.10 类型化 Canvas 路径填充

`CanvasContextHost` 增加 `.fill!`、`.arc!` 与 `.bezier-curve-to!`，可在 Calcit 中直接组合原生路径填充和描边，不需要项目内 inline JS 适配。签名、浏览器像素验证和发布边界见 [alpha.10 说明](docs/releases/0.2.1-alpha.10.md)。下游须等 Git tag/prerelease 发布后再升级；Quamolit 的本地适配迁移仍单独验证。

### 0.2.0 模块内 inline 与文件实现

此版本要求 Calcit `0.22.0`。`js-ffi.browser/document-available?` 的实现位于模块根目录的 `js-ffi-assets/document-available.js`，仍带有 `Fn [] -> Bool` schema 与 `:js-ffi` 标记。`js-ffi.node/path-basename` 则使用模块内 inline JS 表达式和显式 `node:path` 注入，保持原有 `Fn(String) -> String` 契约。Calcit 把两种表达式嵌入各自的生成命名空间；下游继续通过普通 Calcit `:require` 调用，不需要单独引用 JS 文件或安装片段专用 npm 包。

文件修改后请显式重新运行 Calcit JS 构建，不把外部文件的 watch 事件视为稳定契约。验证命令为 `yarn test:contract:browser-node`；Respo 的 `yarn test-dom-host` 另行检查从已安装模块跨仓库调用的行为。发布与兼容性以 `deps.cirru` 中的精确版本和 GitHub release tag 为准。

## Promise 的类型边界

从 `0.2.1-alpha.12` 起，`promise-create` 接受完整的 executor 签名：`Fn(Fn(T) → Unit, Fn(E) → Unit) → Unit`。resolve 与 reject 都应声明实际接收的类型，两者可以不同，不把精确 callback 擦成 `DynFn`。旧代码只标注 resolve、把未使用的 reject 标为 `DynFn` 时，也需要为 reject 提供完整 Fn 合同；真正开放的宿主错误可声明为 `Fn(JsNullish<JsObject>) → Unit`，不需要业务强转。

`PromiseHost` 的观察回调允许 `:io` 和 `:state`，调用观察函数的代码也需要声明相应能力。`PromiseHost` 表示宿主能力，不携带 awaited payload 的类型证明；`promise-observe!` 与 `.then!/.catch!` 的 callback 接收 `JsNullish<JsObject>`。使用现有 `js-ffi.contract/expect-string` 等 decoder 校验后再交给业务 callback，失败可经 `normalize-error` 转成 `JsError`。不能把输入 Promise 对象的类型当成它最终产生的值类型。

可执行的 Calcit [创建示例](examples/promise-string.cirru)和[观察示例](examples/observe-string.cirru)在 Node 与浏览器使用同一源码验证。`calcit query schema js-ffi.shared/promise-create`、`calcit query def js-ffi.shared/PromiseHost` 与 `calcit query tests js-ffi.shared/promise-observe!` 可发现完整合同。

观察仍按 `Promise.resolve(value).then(ready).catch(failed)` 执行：保留 thenable assimilation 和微任务顺序，ready 抛错会继续进入 failed。升级旧 alpha.11 消费者时，使用目标模块版本对应的精确工具链组合，并保留应用自身的成功、拒绝和 callback 抛错测试。

## Node 路径适配器

`js-ffi.node/path-join` 保持 `Fn(String, String) -> String` 公共契约，内部改由模块根目录的 `js-ffi-assets/path-join.js` 提供单个函数表达式，并通过 `:modules` 显式注入 Node 内置 `node:path`。使用者仍以普通 Calcit `:require` 调用它；不需要在应用中引用该 JS 文件或另装片段包。`examples/text-file.cirru` 的文件读写示例实际使用这个适配器，`yarn test:node` 检查路径结果、宿主参数异常和完整文件读写。

`js-ffi.node/path-basename` 使用同一个 `node:path` 模块的 inline 表达式，返回值仍由精确 `Fn(String) -> String` 声明约束；`js-ffi.node-test/path-label` 在 Calcit 代码中通过正常引用组合 inline 与 file 两个适配器。查看声明、来源和外部模块时分别运行 `calcit query def js-ffi.node/path-basename` 与 `calcit query context js-ffi.node/path-join --format edn`。这些查询不会执行 JavaScript；运行时参数/异常仍须由 `yarn test:node` 验证。

Calcit [#1372](https://github.com/calcit-lang/calcit/pull/1372) 修复了同一 Snapshot 中 Node/browser entry 的异宿主构建隔离；这组能力最初使用从 crates.io 安装的 Calcit `0.22.0` 与匹配 npm 包验证。当前工具链以 `deps.cirru` 和 `package.json` 为准。修改 JS 文件后显式重新构建；排错时用 `calcit query context js-ffi.node/path-join --format edn` 找到模块版本、来源文件和外部模块，再用 Node source map 定位原始行。

## Design

`0.2.1-alpha.7` 增加 `document-add-event-listener!` 与
`document-remove-event-listener!`：监听文档可见性等事件时不再需要把
`js/document` 转换成 DOM 元素。两个函数使用 `EventHost` 回调，并要求移除时复用同一个回调值。

`0.2.1-alpha.3` 要求 Calcit `0.24.3`，将 `element-style-get` 的正常分支直接保留为
`Option<String>`，并使 `document-append-body!` 通过类型化的 DOM 宿主入口执行；
缺少 `document.body` 时会明确报契约错误。当前是发布准备，只有同名 Git tag 与
prerelease 创建后，下游才应升级。验证范围与行为变化见
[发布说明](docs/releases/0.2.1-alpha.3.md)，本模块仍不发布 npm 包。

`0.2.1-alpha.2` 为 Canvas2D 增加 Calcit 类型化文字绘制、宽度测量及字体/对齐字段；
独立模块消费者示例见 [`examples/canvas-text.cirru`](examples/canvas-text.cirru)。该版本不含
Quamolit Scene 逻辑，也不发布 npm；安装前请以 Git tag 与
[发布说明](docs/releases/0.2.1-alpha.2.md) 核对。

`0.2.1-alpha.2` adds typed Canvas2D text drawing, width measurement, and font/alignment fields.
The independent Calcit consumer is [`examples/canvas-text.cirru`](examples/canvas-text.cirru).
It does not include Quamolit Scene logic or an npm publication; verify the Git tag and
[release notes](docs/releases/0.2.1-alpha.2.md) before installing.

`0.2.1-alpha.1` 增加 Calcit 类型化 Canvas2D 原生路径描边：`moveTo/lineTo/closePath/stroke` 与描边样式、宽度、线帽、连接字段。无需额外 JS wrapper；见 [原生路径契约与检验](docs/canvas-rect-batches.md) 和 `examples/canvas-path.cirru`。下游须等对应 tag 发布后再安装；已发布的 `0.2.0` 不包含这些接口。发布检验见 [alpha 发布说明](docs/releases/0.2.1-alpha.1.md)。

`0.2.1-alpha.1` adds typed native Canvas2D path/stroke members in Calcit, without a JavaScript wrapper. Wait for the corresponding tag before installing. See the [contract and validation](docs/canvas-rect-batches.md) and [release checklist](docs/releases/0.2.1-alpha.1.md); these additions are not part of `0.2.0`.

The public API is split by runtime:

- `js-ffi.shared` contains runtime enums, normalized error/URL/date/HTTP data,
  cross-runtime console helpers, and small external-object contracts for Date,
  URL, URLSearchParams, AbortController, Headers, and Response.
- `js-ffi.browser` contains DOM, URL, storage, viewport, console, timer, and
  browser-global helpers.
- `js-ffi.node` contains `process`, filesystem, and path helpers.
- `js-ffi.webgpu` 保留浏览器端基础 adapter/device 请求、设备丢失监听、校验作用域、基础缓冲/纹理生命周期与名义位掩码（`BufferUsage`、`TextureUsage`、`ShaderStage`），供已有消费者向后兼容；完整 WebGPU 渲染管线与类型化描述符由 [`WebGPU-Art/webgpu-ffi.calcit`](https://github.com/WebGPU-Art/webgpu-ffi.calcit) 维护。See [WebGPU foundation](docs/webgpu.md).
- `js-ffi.contract` contains runtime-independent checks and boundary decoders
  shared by smoke tests and host adapters.
- `js-ffi.typed-arrays` 是跨 Node/浏览器共享的二进制缓冲与快照模块：同时提供同 realm 零拷贝宿主句柄（`ArrayBufferHost`、`Float32ArrayHost`、`Uint32ArrayHost`、`Uint16ArrayHost`、`Uint8ArrayHost`、`Int32ArrayHost`、`DataViewHost`）与外部联合类型 `BufferSource`，以及冻结复制的 `Float32SnapshotHost` 快照 API；`typed-arrays.mjs` 为包内宿主边界实现。See [TypedArrays & BufferSource](docs/typed-arrays.md).
- `js-ffi.canvas-batches` 保留 Calcit 类型化 Canvas2D 原生宿主方法、文字绘制/测量和单矩形变换/裁剪组合；Quamolit 的 Float32 批量绘制已迁出。见 [Canvas2D 接口与迁移](docs/canvas-rect-batches.md)。未发布的能力请以对应 PR/版本为准，不要从本地 main 推断已发布 tag。
- 0.2.0-alpha.1 移除了实验性 `js-ffi.canvas-scene` 整场景命令解释器；已发布的 0.1.x tag 不改写。See [Canvas scene migration](docs/canvas-scene-commands.md).
- `js-ffi.webgpu-capabilities` 保留带封闭结果分支和显式设备所有权的 Calcit WebGPU 探测（向后兼容）；完整 WebGPU 能力绑定见 [`WebGPU-Art/webgpu-ffi.calcit`](https://github.com/WebGPU-Art/webgpu-ffi.calcit)。See [WebGPU capability probe](docs/webgpu-capabilities.md).
- 0.2.0-alpha.2 移除了 Quamolit 专属的矩形批次 Calcit 类型与封送辅助；新项目使用 `js-ffi.webgpu` 的原生能力，Quamolit 使用自有类型。See [WebGPU migration](docs/webgpu-rect-batches.md).
- [平台 API 归属清单](docs/platform-api-inventory.md) 列出每个 JS 实现为何仍保留、Calcit 公共入口、失败/释放语义及下一步迁移边界。

Browser and Node namespaces should not be imported into each other; both may
depend on `js-ffi.shared`. A project
can therefore choose the `browser` or `node` Calcit entry without silently
pulling in the wrong host API. Stable host objects use explicit, non-generic
external-object traits. Public adapters normalize them to Struct, Enum,
`Option<T>`, `Result<T, E>`, or `Unit`; unmodeled values remain `JsObject`.

The package has no runtime npm dependencies. `@calcit/procs` is only the
Calcit compiler/runtime support package, and Vite is a development tool for
the browser smoke page. The Calcit and package versions are recorded in
`deps.cirru` and `package.json`.

See [Typed JavaScript host boundary](docs/typed-host-boundary.md) for the
runtime split, decoding policy, and guidance for keeping host effects outside
pure application logic. The page is indexed for `calcit docs read` and
`calcit docs search` when this module is installed.

在消费者项目中运行 `caps` 生成项目级模块视图后，可用现有 CLI 查询模块文档：

```sh
calcit docs list --module js-ffi
calcit docs search query --module js-ffi
calcit docs read typed-host-boundary.md --module js-ffi
```

文档分类复用 Calcit 支持的 `tools`、`features` 和 `reference`；无需新增命令或分类。

See [Standard host adapters](docs/standard-host-adapters.md) for 133 additional
URL, fetch/Response, Node HTTP client/server, query string, headers,
cancellation, DOM, timer, process, path and UTF-8 filesystem adapters with
signatures and error semantics. The
[checked async migration](docs/checked-async-adapters.md) shows the required
`js-await` boundary and `Result` handling.

## Find APIs and runnable examples

- `yarn api:generate` builds the complete API catalog in `.calcit/api/`
  (`api.md` and `api.json`); these reproducible files are not committed.
- [Executable Calcit recipes](docs/recipes.md) demonstrate URL query encoding,
  UTF-8 file access, and browser event cleanup.
- Search by runtime with `yarn api:search storage browser`.
- `yarn check:api` uses Calcit's target-aware public checker to preprocess every
  public definition without executing host effects; `yarn api:check`
  validates catalog generation and checks the committed recipe guide for drift.

See [API tooling](docs/api-tooling.md) for the editing workflow and upstream
Calcit requests. After API changes, run `yarn api:generate` before `yarn test`.

定义查询与生成的目录使用定义本身的元类型：`defstruct` 为 `StructDef`，
`defenum` 为 `EnumDef`，不要将它们当成运行时实例的 `Struct` / `Enum`。
`Viewport`、`DateSnapshot` 等旧标记已在本次候选中对齐；这只修正查询元数据，
不改变字段、构造写法或宿主运行行为。已有发布 tag 不随 main 自动更新。

## Method-style host access

Every host capability is an external-object trait, so adapters that return one
can be used with JavaScript-like method and field syntax. Trait methods compile
to the mapped native calls (`:ffi :names`), and fields compile to property reads.
Writable fields are assigned through `js-set` inside a `:js-ffi` adapter.

```cirru
; Method call on a DocumentHost capability.

let
    document $ browser/document-host
  document .query-selector |.app

; Read a trait field; normalize nullish values when a concrete type is needed.

let
    element $ browser/query-selector |.app
  element :text-content

; Writable fields (inner-html, text-content, class-name, hidden) via js-set.

defn relabel! (element text) (js-set element :text-content text) &unit

; WebSocketHost methods.

let
    socket $ browser/web-socket-create |ws://127.0.0.1:1/
  do (socket .close!) &unit
```

Typed free helpers (`storage-get`, `query-selector`, `fetch-request`, ...) decode
host values into Calcit `Option`/`Result` at the boundary, while method calls
stay closer to the host and may return `JsNullish` or trait values. Use method
style for direct host operations and the typed helpers when you want normalized
Calcit data.

## API examples

Node.js code can use typed helpers without touching raw JavaScript globals:

```cirru
; String

node/cwd

; Number

node/argv-count

; Option<String> for an existing argument

node/argv-at 2

; String with fallback

node/env-or |NODE_ENV |dev

; String

node/path-join |src |index.js

; Bool

node/file-exists? |package.json

; shared/Runtime :node

node/runtime
```

Browser code can guard capabilities and keep nullable host results out of the
rest of the application:

```cirru
when browser/document-available? $ browser/console-log! $ browser/document-title

; String

browser/storage-get-or |theme |light

; Number

browser/viewport-width

; browser/Viewport

browser/viewport

; Option<String>

browser/storage-get |theme

; browser/DocumentReadyState

browser/document-ready-state

browser/set-timeout!
  fn () $ browser/console-log! |ready
  10

; browser/DomElementHost

browser/create-element |section

browser/document-append-body! element

browser/element-first-child element

browser/element-clone element true

browser/element-set-style! element |opacity |0.5

browser/element-select! $ browser/selectable-element-host input

browser/element-dispatch-event! element event

browser/event-stop-propagation! event

browser/element-remove! element

browser/add-event-listener! |resize on-resize

browser/remove-event-listener! |resize on-resize

browser/set-before-unload! $ fn (event) (persist!)

shared/queue-microtask! $ fn () $ flush-render!
```

The listener passed to `remove-event-listener!` must be the same function
value registered by `add-event-listener!`. `create-element` intentionally
returns the small `DomElementHost` contract; a renderer that needs a richer
element contract should narrow it once at its own adapter boundary rather than
expanding the shared browser host type. Text selection is intentionally exposed
through `DomSelectableHost`, which covers selectable input and textarea nodes.

Shared adapters and normalized data work in either JavaScript target:

```cirru
; Unit

shared/console-log! |ready

; shared/DateSnapshot

shared/date-now-snapshot

; DateHost -> String

shared/date-local-string $ shared/date-from-ms 0

; String

shared/runtime-label $ shared/Runtime :browser
```

Host identity can be retained only when needed through contracts such as
`shared/DateHost`, `shared/UrlHost`, `browser/DocumentHost`,
`browser/StorageHost`, and `browser/DomElementHost`. These contracts describe
small member sets and JavaScript name mappings; they do not introduce a second
trait solver or TypeScript-style structural types.

The Node adapter applies the same rule to `process.argv`: `ProcessArgvHost`
exposes only its opaque/nullish `length`, so `node/argv-count` can read a declared
member and then validate it with `contract/expect-number` instead of performing
a literal access on a bare `JsObject` or trusting an unchecked numeric value.

`node/argv-at` 按索引读取命令行参数，缺失或越界时返回 `Option.none`；宿主值不是字符串时在边界报错，不会把未经验证的 JS 值传给业务代码。

Every public adapter in `calcit.cirru` has a schema and a runtime feature marker
where its own body crosses the JavaScript boundary. Inline Calcit examples are
kept for target-independent helpers; examples that require a live browser or
Node host are exercised by the corresponding smoke runs. Struct fields, Enum
payloads, and external trait members carry concrete types. Data-definition
CodeEntry schemas use Calcit’s explicit `StructDef`, `EnumDef`, `Trait`, or
`Impl` marker, so definition roots do not inflate Dynamic-type hygiene counts.

At an untrusted host-value boundary, an adapter must decode the value before it
returns a concrete Calcit type. `contract/expect-string`,
`contract/expect-number`, `contract/expect-bool`, `contract/expect-object`,
`contract/expect-function`, and `contract/object-field` provide shallow
primitive and capability guards with a stable failure identity. For example, `node/cwd`
and `node/argv-count` decode the opaque host results before returning `String`
or `Number`; a mismatched host value fails with a `JS FFI contract violation`
instead of escaping as an incorrectly typed value. Object and function guards
only prove the immediate host kind: adapters must still validate required
members, receiver behavior, and copy stable data into Calcit-owned structures.
See the compiler's
[JavaScript interop guide](https://github.com/calcit-lang/calcit/blob/main/docs/features/js-interop.md)
for the decoder and capability policy.

## Checks and smoke runs

This module adopts the RFC quality levels through Q3: its CI validates the
Snapshot and zero-tolerance static quality, then runs Node and browser-host
contracts. Calcit is installed from `deps.cirru` with
[`calcit-lang/setup-calcit@v1`](https://github.com/calcit-lang/setup-calcit).
The static gate does not replace the host smoke tests below. CI also runs
real Chromium tests, synchronous filesystem tests, shared Web API tests,
and invalid-consumer type checks.

现有 v2 baseline 按定义保存已审阅的宿主断言位置。新增断言或跨定义移动仍须显式审阅；运行 `yarn audit:unsafe` 查看当前断言及边界证据，不以文档中的手工计数代替查询。静态 baseline 不能证明宿主数据的运行时形状，仍须执行下面的 Node/Chromium 契约测试。

The remaining assertions stay at reviewed Calcit/JS platform boundaries,
including Float32 snapshots and the typed WebGPU capability probe. The
public API checks every definition and Node/Chromium exercise compiled
wrappers. Two assertions in `probe-device!` type this package's named async
probe import and narrow its validated `ready` host result; the public return
remains a closed Calcit enum rather than a nullable catch-all object.

本地命令要求 `PATH` 中的 Calcit 与 `deps.cirru` 的精确 `:calcit-version` 一致，npm `@calcit/procs` 也使用同一版本，并安装 Node.js 24 和 Yarn。CI 也使用同一精确版本；main 的升级不代表已有模块 tag 被改写：

```bash
yarn install
caps --strict --ci
caps verify --toolchain
calcit calcit.cirru --check-only
calcit fix --workflow strict --verify
yarn check:quality
yarn audit:unsafe
yarn check:node
yarn check:browser
yarn run:node
yarn test:contract:node
yarn build:browser
yarn playwright install chromium
yarn test
```

`yarn run:node` compiles the `node` entry and runs a real Node.js probe. It
checks `process.cwd()`, `process.argv`, and the runtime contract.

`yarn test:contract:node` replaces `process.cwd()` with an invalid JavaScript
value and verifies that the boundary decoder rejects it with the documented
contract error. This is intentionally separate from the smoke run: static
schemas alone cannot prove a host API continues to honour its runtime shape.

`yarn run:browser` starts Vite after compiling the `browser` entry. Open the
printed local URL and inspect the browser console for the runtime probe. The
browser probe checks `document` and performs a localStorage round trip.

`yarn test:node` runs the extended Node and shared tests. `yarn test:browser`
launches real Chromium and verifies shared APIs, DOM, storage, events, timers
and animation frames. `yarn test:types` verifies invalid consumers are rejected.

`yarn format` applies Calcit's canonical formatting to `calcit.cirru`.

`calcit analyze weak-types --only legacy-migration` 在 `js-ffi.contract` 保留 4 处受检的 JS 宿主边界谓词（`expect-bool` 的 `bool?`、`expect-number` 的 `number?`、`expect-string` 的 `string?` 和 `expect-object` 的 `type-of`），用于在不使用 `unsafe-coerce` 的情况下验证并收窄原始 JS 值或拒绝 Calcit 自有对象；因此 `calcit --deny-migration-warnings --check-only` 会在 `expect-string` 与 `expect-number` 处拦截，日常检查沿用工作流中的 `--check-only`、`calcit fix --workflow strict --verify` 与 `yarn check:quality`。

Every function that performs a host operation or `unsafe-coerce` declares
`:features $ #{} :js-ffi`. `JsNullish<T>` stays at the host trait boundary and
is normalized with `js-nullish->option` or a checked `contract/expect-*`
decoder before ordinary application code sees a concrete value.

## Historical scaffold plans

The six files in `docs/architectures/` are retained as historical design inputs
from the implementation work. They contain legacy type syntax and are not
supported as scaffold or replay inputs for Calcit 0.32.0. Current tooling and CI do not
consume them; all definitions they describe already exist in the Snapshot.
Some planned contracts have since changed, so merely updating their syntax
would not make them authoritative.

Use the current `calcit query schema` / `query def` views, generated API catalog,
and runtime tests for the maintained API contract. These historical files do
not establish that an implementation or consumer has passed validation.

## Design RFC

The proposed type model, complete `:js-ffi` capability gate, isolated
capability validation, and compiler migration stages are documented in the
Calcit compiler repository's
[typed JavaScript FFI boundary RFC](https://github.com/calcit-lang/calcit/blob/main/RFCs/08-18-calcit-typed-js-ffi-boundary-rfc.md).
