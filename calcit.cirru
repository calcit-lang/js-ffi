
{}
  :about "|Machine-generated snapshot. Do not edit directly — changes will be overwritten. Use `calcit query` to inspect and `calcit edit`/`calcit tree` to modify. Run `calcit docs agents --contract` before mutations; use `--full` for first orientation or changed contract digest. Manual edits must follow format and schema conventions, then run `calcit edit format`."
  :package |js-ffi
  :entries $ {}
    :browser $ {} (:init-fn 'js-ffi.browser-test/main!) (:reload-fn 'js-ffi.browser-test/reload!) (:target :browser)
      :feature-policy $ {} $ :js-ffi :error
      :modules $ []
    :default $ {} (:init-fn 'js-ffi.node-test/main!) (:mode :native) (:reload-fn 'js-ffi.node-test/reload!) (:target :node)
      :feature-policy $ {} $ :js-ffi :error
      :modules $ []
    :node $ {} (:init-fn 'js-ffi.node-test/main!) (:mode :native) (:reload-fn 'js-ffi.node-test/reload!) (:target :node)
      :feature-policy $ {} $ :js-ffi :error
      :modules $ []
  :files $ {}
    'js-ffi.ajax $ %{} 'FileEntry
      :defs $ {}
        'AjaxError $ %{} 'CodeEntry
          :doc "|Normalized Ajax error carrying HTTP status (0 for network or JSON parse errors), stable error code, human-readable message, and raw response body."
          :code $ quote $ defstruct AjaxError (:status Number) (:code String) (:message String) (:raw-body String)
          :schema $ quote StructDef
        'AjaxHeader $ %{} 'CodeEntry (:doc "|Typed HTTP request header name/value pair.")
          :code $ quote $ defstruct AjaxHeader (:name String) (:value String)
          :schema $ quote StructDef
        'AjaxPromiseHost $ %{} 'CodeEntry
          :doc "|External Promise capability for Ajax requests whose fulfillment and rejection callbacks may perform io, state, and js-ffi effects."
          :code $ quote $ deftrait AjaxPromiseHost
            .then-observe! $ Fn js-ffi.ajax/AjaxPromiseHost
              Fn (JsNullish JsObject) (-> Unit) (:features :io :js-ffi :state)
              Fn (JsNullish JsObject) (-> Unit) (:features :io :js-ffi :state)
              -> js-ffi.ajax/AjaxPromiseHost
          :ffi $ {} (:backend :js) (:kind :external-object)
            :names $ {} $ :then-observe! |then
          :schema $ quote Trait
          :tags $ #{} :ffi :js-host
        'AjaxTextReply $ %{} 'CodeEntry
          :doc "|Normalized HTTP text response with status code, ok flag, and UTF-8 response body."
          :code $ quote $ defstruct AjaxTextReply (:status Number) (:ok? Bool) (:body String)
          :schema $ quote StructDef
        'decode-api-error $ %{} 'CodeEntry
          :doc "|Decode an HTTP error status and raw response body into AjaxError. Parses JSON error envelopes (error.code/error.message or top-level code/message) and falls back to raw text or HTTP <status>."
          :code $ quote $ defn decode-api-error (status raw-body)
            let
                default-code $ if (= status 0) |network_error $ str |http_ status
                trimmed $ trim raw-body
                fallback-msg $ if (= trimmed |) (str "|HTTP " status) trimmed
                get-str $ fn (m key)
                  fn-type $ Fn (Map String JsonValue) String $ -> (Option String)
                  match (.get m key)
                    (:some v)
                      match v
                        (:string s)
                          if
                            = (trim s) |
                            , None $ Some s
                        _ None
                    (:none) None
              match (json:parse raw-body)
                (:ok parsed)
                  match parsed
                    (:object root)
                      let
                          nested $ match (.get root |error)
                            (:some err-val)
                              match err-val
                                (:object err-map) (Some err-map)
                                _ None
                            (:none) None
                          code $ match nested
                            (:some err-map)
                              match (get-str err-map |code)
                                (:some c) c
                                (:none)
                                  match (get-str root |code)
                                    (:some c) c
                                    (:none) default-code
                            (:none)
                              match (get-str root |code)
                                (:some c) c
                                (:none) default-code
                          message $ match nested
                            (:some err-map)
                              match (get-str err-map |message)
                                (:some msg) msg
                                (:none)
                                  match (get-str root |message)
                                    (:some msg) msg
                                    (:none) (str "|HTTP " status)
                            (:none)
                              match (get-str root |message)
                                (:some msg) msg
                                (:none) (str "|HTTP " status)
                        AjaxError :status status :code code :message message :raw-body raw-body
                    _ $ AjaxError :status status :code default-code :message fallback-msg :raw-body raw-body
                (:err _)
                  AjaxError :status status :code default-code :message fallback-msg :raw-body raw-body
          :schema $ quote $ Fn Number String (-> AjaxError)
          :tests $ [] $ %{} 'TestEntry (:name |api-error-decoding)
            :code $ quote $ do
              let
                  envelope-err $ decode-api-error 401 "|{\"ok\":false,\"error\":{\"code\":\"unauthorized\",\"message\":\"Login required\"}}"
                  top-level-msg $ decode-api-error 404 "|{\"message\":\"Not found\"}"
                  top-level-code $ decode-api-error 429 "|{\"code\":\"rate_limited\",\"message\":\"Slow down\"}"
                  empty-json $ decode-api-error 500 |{}
                  plain-text $ decode-api-error 504 "|  Gateway Timeout  "
                  empty-body $ decode-api-error 502 |
                  network-zero $ decode-api-error 0 |
                assert= 401 $ :status envelope-err
                assert= |unauthorized $ :code envelope-err
                assert= "|Login required" $ :message envelope-err
                assert= 404 $ :status top-level-msg
                assert= |http_404 $ :code top-level-msg
                assert= "|Not found" $ :message top-level-msg
                assert= 429 $ :status top-level-code
                assert= |rate_limited $ :code top-level-code
                assert= "|Slow down" $ :message top-level-code
                assert= 500 $ :status empty-json
                assert= |http_500 $ :code empty-json
                assert= "|HTTP 500" $ :message empty-json
                assert= 504 $ :status plain-text
                assert= |http_504 $ :code plain-text
                assert= "|Gateway Timeout" $ :message plain-text
                assert= 502 $ :status empty-body
                assert= |http_502 $ :code empty-body
                assert= "|HTTP 502" $ :message empty-body
                assert= 0 $ :status network-zero
                assert= |network_error $ :code network-zero
                assert= "|HTTP 0" $ :message network-zero
            :tags $ #{} :ajax :unit
        'delete-json! $ %{} 'CodeEntry
          :doc "|Send an HTTP DELETE JSON request with same-origin credentials and deliver Result<JsonValue, AjaxError> to on-done!."
          :code $ quote $ defn delete-json! (url on-done!)
            request-json! (shared/HttpMethod :delete) url ([]) None on-done!
          :schema $ quote $ Fn String
            Fn (Result JsonValue AjaxError) (-> Unit) (:features :io :js-ffi :state)
            -> Unit
            :features :io :js-ffi :state
        'get-json! $ %{} 'CodeEntry
          :doc "|Send an HTTP GET JSON request with same-origin credentials and deliver Result<JsonValue, AjaxError> to on-done!."
          :code $ quote $ defn get-json! (url on-done!)
            request-json! (shared/HttpMethod :get) url ([]) None on-done!
          :schema $ quote $ Fn String
            Fn (Result JsonValue AjaxError) (-> Unit) (:features :io :js-ffi :state)
            -> Unit
            :features :io :js-ffi :state
        'parse-json-reply $ %{} 'CodeEntry
          :doc "|Convert an AjaxTextReply into Result<JsonValue, AjaxError>. Non-ok responses decode via decode-api-error; malformed JSON returns AjaxError with status 0 and code invalid_json."
          :code $ quote $ defn parse-json-reply (reply)
            if
              not $ :ok? reply
              Result :err $ decode-api-error (:status reply) (:body reply)
              match
                json:parse $ :body reply
                (:ok value) (Result :ok value)
                (:err msg)
                  Result :err $ AjaxError :status 0 :code |invalid_json :message msg :raw-body $ :body reply
          :schema $ quote $ Fn AjaxTextReply
            -> $ Result JsonValue AjaxError
          :tests $ [] $ %{} 'TestEntry (:name |json-reply-parsing)
            :code $ quote $ do
              let
                  ok-reply $ parse-json-reply $ AjaxTextReply :status 200 :ok? true :body "|{\"ok\":true,\"count\":3}"
                  err-reply $ parse-json-reply $ AjaxTextReply :status 403 :ok? false :body "|{\"ok\":false,\"error\":{\"code\":\"forbidden\",\"message\":\"Access denied\"}}"
                  bad-json $ parse-json-reply $ AjaxTextReply :status 200 :ok? true :body |not-json{
                match ok-reply
                  (:ok value)
                    match value
                      (:object m)
                        do
                          assert=
                            Some $ JsonValue :bool true
                            .get m |ok
                          assert=
                            Some $ JsonValue :number 3
                            .get m |count
                      _ $ raise "|expected JSON object"
                  (:err _) (raise "|expected ok JSON reply")
                match err-reply
                  (:ok _) (raise "|expected error reply")
                  (:err err)
                    do
                      assert= 403 $ :status err
                      assert= |forbidden $ :code err
                      assert= "|Access denied" $ :message err
                match bad-json
                  (:ok _) (raise "|expected invalid_json error")
                  (:err err)
                    do
                      assert= 0 $ :status err
                      assert= |invalid_json $ :code err
                      assert= |not-json{ $ :raw-body err
            :tags $ #{} :ajax :unit
        'patch-json! $ %{} 'CodeEntry
          :doc "|Send an HTTP PATCH JSON request with same-origin credentials and deliver Result<JsonValue, AjaxError> to on-done!."
          :code $ quote $ defn patch-json! (url body on-done!)
            request-json! (shared/HttpMethod :patch) url ([]) (Some body) on-done!
          :schema $ quote $ Fn String JsonValue
            Fn (Result JsonValue AjaxError) (-> Unit) (:features :io :js-ffi :state)
            -> Unit
            :features :io :js-ffi :state
        'post-json! $ %{} 'CodeEntry
          :doc "|Send an HTTP POST JSON request with same-origin credentials and deliver Result<JsonValue, AjaxError> to on-done!."
          :code $ quote $ defn post-json! (url body on-done!)
            request-json! (shared/HttpMethod :post) url ([]) (Some body) on-done!
          :schema $ quote $ Fn String JsonValue
            Fn (Result JsonValue AjaxError) (-> Unit) (:features :io :js-ffi :state)
            -> Unit
            :features :io :js-ffi :state
        'put-json! $ %{} 'CodeEntry
          :doc "|Send an HTTP PUT JSON request with same-origin credentials and deliver Result<JsonValue, AjaxError> to on-done!."
          :code $ quote $ defn put-json! (url body on-done!)
            request-json! (shared/HttpMethod :put) url ([]) (Some body) on-done!
          :schema $ quote $ Fn String JsonValue
            Fn (Result JsonValue AjaxError) (-> Unit) (:features :io :js-ffi :state)
            -> Unit
            :features :io :js-ffi :state
        'request-json! $ %{} 'CodeEntry
          :doc "|Send a JSON fetch request with Accept: application/json (plus Content-Type: application/json and serialized body when Some) and deliver parsed Result<JsonValue, AjaxError> to on-done!."
          :code $ quote $ defn request-json! (method url headers body on-done!)
            let
                default-headers $ match body
                  (:some _)
                    [] (AjaxHeader :name |Accept :value |application/json) (AjaxHeader :name |Content-Type :value |application/json)
                  (:none)
                    [] $ AjaxHeader :name |Accept :value |application/json
                all-headers $ concat default-headers headers
                body-text $ match body
                  (:some json-val)
                    Some $ json:stringify json-val
                  (:none) None
              request-text! method url all-headers body-text $ fn (result)
                fn-type $ Fn (Result AjaxTextReply AjaxError) (-> Unit) (:features :io :js-ffi :state)
                match result
                  (:ok reply)
                    on-done! $ parse-json-reply reply
                  (:err err)
                    on-done! $ Result :err err
          :schema $ quote $ Fn shared/HttpMethod String (List AjaxHeader) (Option JsonValue)
            Fn (Result JsonValue AjaxError) (-> Unit) (:features :io :js-ffi :state)
            -> Unit
            :features :io :js-ffi :state
        'request-text! $ %{} 'CodeEntry
          :doc "|Send a fetch request with credentials set to same-origin and deliver Result<AjaxTextReply, AjaxError> to on-done!. Normalizes synchronous throws and Promise rejections as network_error."
          :code $ quote $ defn request-text! (method url headers body on-done!)
            let
                headers-host $ shared/headers-create
                _ $ each headers $ fn (header)
                  fn-type $ Fn AjaxHeader (-> Unit) (:features :js-ffi)
                  shared/headers-set! headers-host (:name header) (:value header)
                method-label $ shared/http-method-label method
                fail! $ fn (raw-err)
                  fn-type $ Fn (JsNullish JsObject) (-> Unit) (:features :io :js-ffi :state)
                  let
                      js-err $ shared/normalize-error raw-err
                    on-done! $ Result :err $ AjaxError :status 0 :code |network_error :message (:message js-err) :raw-body |
                fetch-result $ try-js $ match body
                  (:some b)
                    js/fetch url $ js-object (:method method-label) (:headers headers-host) (:credentials |same-origin) (:body b)
                  (:none)
                    js/fetch url $ js-object (:method method-label) (:headers headers-host) (:credentials |same-origin)
              match fetch-result
                (:err err)
                  let
                      js-err $ shared/normalize-error err
                    on-done! $ Result :err $ AjaxError :status 0 :code |network_error :message (:message js-err) :raw-body |
                (:ok raw-promise)
                  let
                      fetch-promise $ js-cast (js/Promise.resolve raw-promise) 'js-ffi.ajax/AjaxPromiseHost
                    fetch-promise .then-observe!
                      fn (raw-resp)
                        fn-type $ Fn (JsNullish JsObject) (-> Unit) (:features :io :js-ffi :state)
                        match
                          try-js $ let
                              resp $ shared/response-host raw-resp
                              status $ resp.:status
                              ok? $ resp.:ok?
                              text-promise $ js-cast
                                js/Promise.resolve $ resp .text
                                , 'js-ffi.ajax/AjaxPromiseHost
                            text-promise .then-observe!
                              fn (raw-text)
                                fn-type $ Fn (JsNullish JsObject) (-> Unit) (:features :io :js-ffi :state)
                                match
                                  try-js $ contract/expect-string |Response.text raw-text
                                  (:ok text)
                                    on-done! $ Result :ok $ AjaxTextReply :status status :ok? ok? :body text
                                  (:err text-err)
                                    let
                                        js-err $ shared/normalize-error text-err
                                      on-done! $ Result :err $ AjaxError :status 0 :code |network_error :message (:message js-err) :raw-body |
                              , fail!
                            , &unit
                          (:ok _) &unit
                          (:err resp-err)
                            let
                                js-err $ shared/normalize-error resp-err
                              on-done! $ Result :err $ AjaxError :status 0 :code |network_error :message (:message js-err) :raw-body |
                      , fail!
                    , &unit
          :schema $ quote $ Fn shared/HttpMethod String (List AjaxHeader) (Option String)
            Fn (Result AjaxTextReply AjaxError) (-> Unit) (:features :io :js-ffi :state)
            -> Unit
            :features :io :js-ffi :state
      :ns $ %{} 'NsEntry $ :code
        quote $ ns js-ffi.ajax $ :require (js-ffi.shared :as shared) (js-ffi.contract :as contract)
    'js-ffi.browser $ %{} 'FileEntry
      :defs $ {}
        'BlobHost $ %{} 'CodeEntry
          :doc "|External Blob capability exposing size, type, and an async UTF-8 text reader."
          :code $ quote $ deftrait BlobHost (:size 'Number) (:type 'String)
            .text $ Fn js-ffi.browser/BlobHost $ -> (JsPromise String)
          :examples $ [] $ quote BlobHost
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
            :names $ {} $ :text |text
          :schema $ quote Trait
          :tags $ #{} :ffi :js-host
        'BrowserProbe $ %{} 'CodeEntry
          :doc "|Typed browser smoke result replacing the former heterogeneous Map<Dynamic>."
          :code $ quote $ defstruct BrowserProbe (:runtime js-ffi.shared/Runtime) (:document? Bool) (:storage String) (:viewport js-ffi.browser/Viewport)
          :examples $ [] $ quote
            &%{} BrowserProbe :runtime (%:: shared/Runtime :browser) :document? true :storage |ok :viewport $ &%{} Viewport :width 1024 :height 768 :device-pixel-ratio 2
          :schema $ quote StructDef
        'Canvas2DContextHost $ %{} 'CodeEntry
          :doc "|External browser CanvasRenderingContext2D capability with writable style/font properties and core 2D drawing methods."
          :code $ quote $ deftrait Canvas2DContextHost (:fill-style 'String) (:stroke-style 'String) (:line-width 'Number) (:line-cap 'String) (:line-join 'String) (:miter-limit 'Number) (:font 'String) (:text-align 'String) (:text-baseline 'String) (:direction 'String) (:global-alpha 'Number)
            .save! $ Fn js-ffi.browser/Canvas2DContextHost $ -> Unit
            .restore! $ Fn js-ffi.browser/Canvas2DContextHost $ -> Unit
            .clear-rect! $ Fn js-ffi.browser/Canvas2DContextHost Number Number Number Number $ -> Unit
            .fill-rect! $ Fn js-ffi.browser/Canvas2DContextHost Number Number Number Number $ -> Unit
            .stroke-rect! $ Fn js-ffi.browser/Canvas2DContextHost Number Number Number Number $ -> Unit
            .begin-path! $ Fn js-ffi.browser/Canvas2DContextHost $ -> Unit
            .close-path! $ Fn js-ffi.browser/Canvas2DContextHost $ -> Unit
            .move-to! $ Fn js-ffi.browser/Canvas2DContextHost Number Number $ -> Unit
            .line-to! $ Fn js-ffi.browser/Canvas2DContextHost Number Number $ -> Unit
            .rect! $ Fn js-ffi.browser/Canvas2DContextHost Number Number Number Number $ -> Unit
            .arc! $ Fn js-ffi.browser/Canvas2DContextHost Number Number Number Number Number Bool $ -> Unit
            .bezier-curve-to! $ Fn js-ffi.browser/Canvas2DContextHost Number Number Number Number Number Number $ -> Unit
            .fill! $ Fn js-ffi.browser/Canvas2DContextHost $ -> Unit
            .stroke! $ Fn js-ffi.browser/Canvas2DContextHost $ -> Unit
            .clip! $ Fn js-ffi.browser/Canvas2DContextHost $ -> Unit
            .translate! $ Fn js-ffi.browser/Canvas2DContextHost Number Number $ -> Unit
            .scale! $ Fn js-ffi.browser/Canvas2DContextHost Number Number $ -> Unit
            .rotate! $ Fn js-ffi.browser/Canvas2DContextHost Number $ -> Unit
            .transform! $ Fn js-ffi.browser/Canvas2DContextHost Number Number Number Number Number Number $ -> Unit
            .set-transform! $ Fn js-ffi.browser/Canvas2DContextHost Number Number Number Number Number Number $ -> Unit
            .fill-text! $ Fn js-ffi.browser/Canvas2DContextHost String Number Number $ -> Unit
            .stroke-text! $ Fn js-ffi.browser/Canvas2DContextHost String Number Number $ -> Unit
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
            :names $ {} (:arc! |arc) (:begin-path! |beginPath) (:bezier-curve-to! |bezierCurveTo) (:clear-rect! |clearRect) (:clip! |clip) (:close-path! |closePath) (:direction |direction) (:fill! |fill) (:fill-rect! |fillRect) (:fill-style |fillStyle) (:fill-text! |fillText) (:font |font) (:global-alpha |globalAlpha) (:line-cap |lineCap) (:line-join |lineJoin) (:line-to! |lineTo) (:line-width |lineWidth) (:miter-limit |miterLimit) (:move-to! |moveTo) (:rect! |rect) (:restore! |restore) (:rotate! |rotate) (:save! |save) (:scale! |scale) (:set-transform! |setTransform) (:stroke! |stroke) (:stroke-rect! |strokeRect) (:stroke-style |strokeStyle) (:stroke-text! |strokeText) (:text-align |textAlign) (:text-baseline |textBaseline) (:transform! |transform) (:translate! |translate)
            :writable $ #{} :direction :fill-style :font :global-alpha :line-cap :line-join :line-width :miter-limit :stroke-style :text-align :text-baseline
          :schema $ quote Trait
          :tags $ #{} :ffi :js-host
          :tests $ [] $ %{} 'TestEntry (:name |typed-canvas2d-context-host-contract)
            :code $ quote $ let
                _contract $ fn (ctx)
                  fn-type $ Fn Canvas2DContextHost (-> Unit) (:features :js-ffi)
                  ctx .save!
                  calcit.js/set! (.-fillStyle ctx) |#000
                  calcit.js/set! (.-lineWidth ctx) 2
                  ctx .fill-rect! 0 0 10 10
                  ctx .restore!
                  , &unit
              assert= true true
        'DOMRectHost $ %{} 'CodeEntry
          :doc "|原生getBoundingClientRect结果的只读left/top/width/height能力，单位CSS px；不包含DPR缩放、逆矩阵或Scene几何。"
          :code $ quote $ deftrait DOMRectHost (:left 'Number) (:top 'Number) (:width 'Number) (:height 'Number)
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
            :names $ {} (:height |height) (:left |left) (:top |top) (:width |width)
          :schema $ quote Trait
        'DataTransferHost $ %{} 'CodeEntry
          :doc "|浏览器拖放数据传输能力；使用前通过 data-transfer-host 检查 getData 与 setData 可调用。"
          :code $ quote $ deftrait DataTransferHost
            .get-data $ Fn DataTransferHost String $ -> String
            .set-data! $ Fn DataTransferHost String String $ -> Unit
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
            :names $ {} (:get-data |getData) (:set-data! |setData)
          :schema $ quote Trait
        'DocumentHost $ %{} 'CodeEntry
          :doc "|External Document capability with typed state, title, and small selector/creation surface."
          :code $ quote $ deftrait DocumentHost (:title 'String) (:ready-state 'String) (:visibility-state 'String)
            :body $ JsNullish js-ffi.browser/DomElementHost
            :document-element $ JsNullish js-ffi.browser/DomElementHost
            :active-element $ JsNullish js-ffi.browser/DomElementHost
            .query-selector $ Fn js-ffi.browser/DocumentHost String $ -> (JsNullish js-ffi.browser/DomElementHost)
            .create-element $ Fn js-ffi.browser/DocumentHost String $ -> js-ffi.browser/DomElementHost
            .create-element-ns $ Fn js-ffi.browser/DocumentHost String String $ -> js-ffi.browser/DomElementHost
            .add-event-listener! $ Fn js-ffi.browser/DocumentHost String
              Fn js-ffi.browser/EventHost (-> Unit) (:features :io :state :js-ffi)
              -> Unit
            .remove-event-listener! $ Fn js-ffi.browser/DocumentHost String
              Fn js-ffi.browser/EventHost (-> Unit) (:features :io :state :js-ffi)
              -> Unit
            .add-event-listener-with-options! $ Fn js-ffi.browser/DocumentHost String
              Fn js-ffi.browser/EventHost (-> Unit) (:features :io :state :js-ffi)
              , JsObject $ -> Unit
            .remove-event-listener-with-options! $ Fn js-ffi.browser/DocumentHost String
              Fn js-ffi.browser/EventHost (-> Unit) (:features :io :state :js-ffi)
              , JsObject $ -> Unit
          :examples $ [] $ quote DocumentHost
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
            :names $ {} (:active-element |activeElement) (:add-event-listener! |addEventListener) (:add-event-listener-with-options! |addEventListener) (:body |body) (:create-element |createElement) (:create-element-ns |createElementNS) (:document-element |documentElement) (:query-selector |querySelector) (:ready-state |readyState) (:remove-event-listener! |removeEventListener) (:remove-event-listener-with-options! |removeEventListener) (:visibility-state |visibilityState)
            :writable $ #{} :title
          :schema $ quote Trait
          :tags $ #{} :ffi :js-host
        'DocumentReadyState $ %{} 'CodeEntry
          :doc "|Typed document.readyState values with an unknown String variant for forward compatibility."
          :code $ quote $ defenum DocumentReadyState (:loading) (:interactive) (:complete) (:unknown String)
          :examples $ [] $ quote (%:: DocumentReadyState :complete)
          :schema $ quote EnumDef
        'DomChildrenHost $ %{} 'CodeEntry
          :doc "|External DOM children collection with typed length and nullable indexed element lookup."
          :code $ quote $ deftrait DomChildrenHost (:length 'Number)
            .item $ Fn js-ffi.browser/DomChildrenHost Number $ -> (JsNullish js-ffi.browser/DomElementHost)
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
            :names $ {}
          :schema $ quote Trait
          :tags $ #{} :ffi :js-host
        'DomElementHost $ %{} 'CodeEntry
          :doc "|External DOM Element capability with stable fields, selector methods, attributes, and focus effects."
          :code $ quote $ deftrait DomElementHost (:id 'String) (:class-name 'String) (:hidden 'Bool)
            :text-content $ JsNullish String
            :child-element-count 'Number
            :offset-left 'Number
            :offset-top 'Number
            :client-width 'Number
            :client-height 'Number
            :dataset 'JsObject
            :style 'js-ffi.browser/StyleHost
            :parent-element $ JsNullish js-ffi.browser/DomElementHost
            :first-element-child $ JsNullish js-ffi.browser/DomElementHost
            .append-child! $ Fn T T (-> js-ffi.browser/DomElementHost) (:generics T)
            .clone-node $ Fn js-ffi.browser/DomElementHost Bool $ -> js-ffi.browser/DomElementHost
            .remove! $ Fn js-ffi.browser/DomElementHost $ -> Unit
            .dispatch-event! $ Fn js-ffi.browser/DomElementHost js-ffi.browser/EventHost $ -> Bool
            .matches? $ Fn js-ffi.browser/DomElementHost String $ -> Bool
            .query-selector $ Fn js-ffi.browser/DomElementHost String $ -> (JsNullish js-ffi.browser/DomElementHost)
            .get-attribute $ Fn js-ffi.browser/DomElementHost String $ -> (JsNullish String)
            .set-attribute! $ Fn js-ffi.browser/DomElementHost String String $ -> Unit
            .remove-attribute! $ Fn js-ffi.browser/DomElementHost String $ -> Unit
            .focus! $ Fn js-ffi.browser/DomElementHost $ -> Unit
            .blur! $ Fn js-ffi.browser/DomElementHost $ -> Unit
            .request-fullscreen! $ Fn js-ffi.browser/DomElementHost $ -> Unit
            .add-event-listener! $ Fn js-ffi.browser/DomElementHost String
              Fn js-ffi.browser/EventHost (-> Unit) (:features :io :state :js-ffi)
              -> Unit
            .remove-event-listener! $ Fn js-ffi.browser/DomElementHost String
              Fn js-ffi.browser/EventHost (-> Unit) (:features :io :state :js-ffi)
              -> Unit
            .add-event-listener-with-options! $ Fn js-ffi.browser/DomElementHost String
              Fn js-ffi.browser/EventHost (-> Unit) (:features :io :state :js-ffi)
              , JsObject $ -> Unit
            .remove-event-listener-with-options! $ Fn js-ffi.browser/DomElementHost String
              Fn js-ffi.browser/EventHost (-> Unit) (:features :io :state :js-ffi)
              , JsObject $ -> Unit
            :children 'js-ffi.browser/DomChildrenHost
            :inner-html 'String
            :local-name 'String
            :scroll-top 'Number
            :scroll-height 'Number
          :examples $ [] $ quote DomElementHost
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
            :names $ {} (:add-event-listener! |addEventListener) (:add-event-listener-with-options! |addEventListener) (:append-child! |appendChild) (:blur! |blur) (:child-element-count |childElementCount) (:class-name |className) (:client-height |clientHeight) (:client-width |clientWidth) (:clone-node |cloneNode) (:dispatch-event! |dispatchEvent) (:first-element-child |firstElementChild) (:focus! |focus) (:get-attribute |getAttribute) (:hidden |hidden) (:inner-html |innerHTML) (:local-name |localName) (:matches? |matches) (:offset-left |offsetLeft) (:offset-top |offsetTop) (:parent-element |parentElement) (:query-selector |querySelector) (:remove! |remove) (:remove-attribute! |removeAttribute) (:remove-event-listener! |removeEventListener) (:remove-event-listener-with-options! |removeEventListener) (:request-fullscreen! |requestFullscreen) (:scroll-height |scrollHeight) (:scroll-top |scrollTop) (:set-attribute! |setAttribute) (:text-content |textContent)
            :writable $ #{} :class-name :hidden :inner-html :scroll-top :text-content
          :schema $ quote Trait
          :tags $ #{} :ffi :js-host
        'DomInnerTextHost $ %{} 'CodeEntry
          :doc "|Minimal writable innerText capability for rendered HTML elements; not required of non-HTML elements such as SVG."
          :code $ quote $ deftrait DomInnerTextHost (:inner-text 'String)
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
            :names $ {} $ :inner-text |innerText
            :writable $ #{} :inner-text
          :schema $ quote Trait
          :tags $ #{} :ffi :js-host
        'DomInputHost $ %{} 'CodeEntry
          :doc "|External HTML input capability. Mutable fields are declared in FFI metadata, not in the core trait type."
          :code $ quote $ deftrait DomInputHost (:value 'String) (:checked 'Bool) (:disabled 'Bool) (:name 'String) (:input-type 'String)
            .focus! $ Fn js-ffi.browser/DomInputHost $ -> Unit
            .blur! $ Fn js-ffi.browser/DomInputHost $ -> Unit
          :examples $ [] $ quote DomInputHost
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
            :names $ {} (:blur! |blur) (:focus! |focus) (:input-type |type)
            :writable $ #{} :checked :disabled :input-type :name :value
          :schema $ quote Trait
          :tags $ #{} :ffi :js-host
        'DomPlaceholderHost $ %{} 'CodeEntry
          :doc "|Minimal writable placeholder capability shared by input and textarea; checked only at placeholder use."
          :code $ quote $ deftrait DomPlaceholderHost (:placeholder 'String)
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
            :writable $ #{} :placeholder
          :schema $ quote Trait
          :tags $ #{} :ffi :js-host
        'DomSelectableHost $ %{} 'CodeEntry
          :doc "|External selectable text-control capability shared by input and textarea elements."
          :code $ quote $ deftrait DomSelectableHost
            .select! $ Fn js-ffi.browser/DomSelectableHost $ -> Unit
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
            :names $ {} $ :select! |select
          :schema $ quote Trait
        'DomValueHost $ %{} 'CodeEntry
          :doc "|Minimal writable value capability shared by input, textarea and select elements; not required of ordinary DOM elements."
          :code $ quote $ deftrait DomValueHost (:value 'String)
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
            :writable $ #{} :value
          :schema $ quote Trait
          :tags $ #{} :ffi :js-host
        'DragEventHost $ %{} 'CodeEntry
          :doc "|浏览器拖拽事件能力；dataTransfer 可能为空，非空值通过 data-transfer-host 受检。"
          :code $ quote $ deftrait DragEventHost ('requires EventHost)
            :data-transfer $ JsNullish JsObject
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
            :names $ {} $ :data-transfer |dataTransfer
          :schema $ quote Trait
        'ElementRect $ %{} 'CodeEntry
          :doc "|Normalized element bounding box in CSS pixels copied from getBoundingClientRect."
          :code $ quote $ defstruct ElementRect (:x Number) (:y Number) (:width Number) (:height Number)
          :examples $ [] $ quote
            &%{} ElementRect :x 0 :y 0 :width 100 :height 50
          :schema $ quote StructDef
        'ElementSnapshot $ %{} 'CodeEntry
          :doc "|Calcit-owned subset of DOM element data suitable for business code without retaining host identity."
          :code $ quote $ defstruct ElementSnapshot (:id String) (:class-name String)
            :text-content $ Option String
            :child-count Number
          :examples $ [] $ quote
            ElementSnapshot :id |main :class-name |panel :text-content (Some |Ready) :child-count 1
          :schema $ quote StructDef
        'EventHost $ %{} 'CodeEntry
          :doc "|External Event capability. Targets stay nullable opaque objects unless a specific adapter narrows them."
          :code $ quote $ deftrait EventHost (:event-type 'String)
            :target $ JsNullish JsObject
            :current-target $ JsNullish JsObject
            :default-prevented? 'Bool
            :event-phase 'Number
            .prevent-default! $ Fn js-ffi.browser/EventHost $ -> Unit
            .stop-propagation! $ Fn js-ffi.browser/EventHost $ -> Unit
          :examples $ [] $ quote EventHost
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
            :names $ {} (:current-target |currentTarget) (:default-prevented? |defaultPrevented) (:event-phase |eventPhase) (:event-type |type) (:prevent-default! |preventDefault) (:stop-propagation! |stopPropagation)
          :schema $ quote Trait
          :tags $ #{} :ffi :js-host
        'EventListenerOptions $ %{} 'CodeEntry
          :doc "|Typed browser AddEventListenerOptions subset for capture, once, and passive flags. Omitted (None) fields are not written to the host options object."
          :code $ quote $ defstruct EventListenerOptions
            :capture $ Option Bool
            :once $ Option Bool
            :passive $ Option Bool
          :schema $ quote StructDef
        'FileHost $ %{} 'CodeEntry
          :doc "|External File capability extending BlobHost with file name and lastModified timestamp."
          :code $ quote $ deftrait FileHost ('requires BlobHost) (:name 'String) (:last-modified 'Number)
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
            :names $ {} (:last-modified |lastModified) (:text |text)
          :schema $ quote Trait
          :tags $ #{} :ffi :js-host
        'FileListHost $ %{} 'CodeEntry
          :doc "|External FileList capability exposing length and nullable indexed FileHost access."
          :code $ quote $ deftrait FileListHost (:length 'Number)
            .item $ Fn js-ffi.browser/FileListHost Number $ -> (JsNullish js-ffi.browser/FileHost)
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
            :names $ {}
          :schema $ quote Trait
          :tags $ #{} :ffi :js-host
        'FontFaceDescriptors $ %{} 'CodeEntry
          :doc "|Typed browser FontFaceDescriptors subset for font-face-create. Omitted (None) fields are not written to the host descriptors object."
          :code $ quote $ defstruct FontFaceDescriptors
            :style $ Option String
            :weight $ Option String
            :stretch $ Option String
            :unicode-range $ Option String
            :feature-settings $ Option String
            :display $ Option String
          :schema $ quote StructDef
        'FontFaceHost $ %{} 'CodeEntry
          :doc "|External FontFace capability exposing read-only font metadata, status, and its raw load Promise method."
          :code $ quote $ deftrait FontFaceHost (:family 'String) (:status 'String) (:style 'String) (:weight 'String) (:stretch 'String) (:unicode-range 'String) (:display 'String)
            .load $ Fn js-ffi.browser/FontFaceHost $ -> (JsPromise js-ffi.browser/FontFaceHost)
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
            :names $ {} (:display |display) (:family |family) (:load |load) (:status |status) (:stretch |stretch) (:style |style) (:unicode-range |unicodeRange) (:weight |weight)
          :schema $ quote Trait
          :tags $ #{} :ffi :js-host
        'FontFaceSetHost $ %{} 'CodeEntry
          :doc "|External FontFaceSet capability (such as document.fonts) exposing status, size, ready Promise, and add/delete/has/check/load methods."
          :code $ quote $ deftrait FontFaceSetHost (:status 'String) (:size 'Number)
            :ready $ JsPromise js-ffi.browser/FontFaceSetHost
            .add! $ Fn js-ffi.browser/FontFaceSetHost js-ffi.browser/FontFaceHost $ -> js-ffi.browser/FontFaceSetHost
            .delete! $ Fn js-ffi.browser/FontFaceSetHost js-ffi.browser/FontFaceHost $ -> Bool
            .has? $ Fn js-ffi.browser/FontFaceSetHost js-ffi.browser/FontFaceHost $ -> Bool
            .check? $ Fn js-ffi.browser/FontFaceSetHost String $ -> Bool
            .check-text? $ Fn js-ffi.browser/FontFaceSetHost String String $ -> Bool
            .load $ Fn js-ffi.browser/FontFaceSetHost String $ -> (JsPromise JsObject)
            .load-text $ Fn js-ffi.browser/FontFaceSetHost String String $ -> (JsPromise JsObject)
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
            :names $ {} (:add! |add) (:check-text? |check) (:check? |check) (:delete! |delete) (:has? |has) (:load |load) (:load-text |load) (:ready |ready) (:size |size) (:status |status)
          :schema $ quote Trait
          :tags $ #{} :ffi :js-host
        'FontFaceStatus $ %{} 'CodeEntry
          :doc "|Typed FontFace.status values with an unknown String variant for forward compatibility."
          :code $ quote $ defenum FontFaceStatus (:unloaded) (:loading) (:loaded) (:error) (:unknown String)
          :schema $ quote EnumDef
        'FormDataHost $ %{} 'CodeEntry
          :doc "|External FormData capability for building multipart request bodies from String, BlobHost, and FileHost fields."
          :code $ quote $ deftrait FormDataHost
            .append! $ Fn js-ffi.browser/FormDataHost String String $ -> Unit
            .append-blob! $ Fn js-ffi.browser/FormDataHost String js-ffi.browser/BlobHost $ -> Unit
            .append-blob-named! $ Fn js-ffi.browser/FormDataHost String js-ffi.browser/BlobHost String $ -> Unit
            .append-file! $ Fn js-ffi.browser/FormDataHost String js-ffi.browser/FileHost $ -> Unit
            .append-file-named! $ Fn js-ffi.browser/FormDataHost String js-ffi.browser/FileHost String $ -> Unit
            .delete! $ Fn js-ffi.browser/FormDataHost String $ -> Unit
            .has? $ Fn js-ffi.browser/FormDataHost String $ -> Bool
          :examples $ [] $ quote FormDataHost
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
            :names $ {} (:append! |append) (:append-blob! |append) (:append-blob-named! |append) (:append-file! |append) (:append-file-named! |append) (:delete! |delete) (:has? |has)
          :schema $ quote Trait
          :tags $ #{} :ffi :js-host
        'ImageHost $ %{} 'CodeEntry
          :doc "|External HTMLImageElement capability with source, natural size, and a decode promise."
          :code $ quote $ deftrait ImageHost (:natural-width 'Number) (:natural-height 'Number)
            :src $ JsNullish String
            .decode $ Fn js-ffi.browser/ImageHost $ -> (JsPromise Unit)
          :examples $ [] $ quote ImageHost
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
            :names $ {} (:decode |decode) (:natural-height |naturalHeight) (:natural-width |naturalWidth) (:src |src)
            :writable $ #{} :src
          :schema $ quote Trait
          :tags $ #{} :ffi :js-host
        'KeyModifiers $ %{} 'CodeEntry
          :doc "|Normalized keyboard or pointer modifier state shared by event adapters."
          :code $ quote $ defstruct KeyModifiers (:alt? Bool) (:ctrl? Bool) (:meta? Bool) (:shift? Bool)
          :examples $ [] $ quote
            &%{} KeyModifiers :alt? false :ctrl? true :meta? false :shift? false
          :schema $ quote StructDef
        'KeyboardEventHost $ %{} 'CodeEntry
          :doc "|External KeyboardEvent capability that requires EventHost, so a keyboard event also exposes the shared event members; adapters normalize keys and modifiers into Calcit data."
          :code $ quote $ deftrait KeyboardEventHost ('requires EventHost) (:key 'String) (:code 'String) (:key-code 'Number) (:repeat? 'Bool) (:alt-key? 'Bool) (:ctrl-key? 'Bool) (:meta-key? 'Bool) (:shift-key? 'Bool)
          :examples $ [] $ quote KeyboardEventHost
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
            :names $ {} (:alt-key? |altKey) (:ctrl-key? |ctrlKey) (:key-code |keyCode) (:meta-key? |metaKey) (:repeat? |repeat) (:shift-key? |shiftKey)
          :schema $ quote Trait
          :tags $ #{} :ffi :js-host
        'LocationHost $ %{} 'CodeEntry
          :doc "|External browser Location capability. Navigation methods are explicit effects; URL fields are readable."
          :code $ quote $ deftrait LocationHost (:href 'String) (:origin 'String) (:protocol 'String) (:host 'String) (:hostname 'String) (:port 'String) (:pathname 'String) (:search 'String) (:hash 'String)
            .assign! $ Fn js-ffi.browser/LocationHost String $ -> Unit
            .replace! $ Fn js-ffi.browser/LocationHost String $ -> Unit
            .reload! $ Fn js-ffi.browser/LocationHost $ -> Unit
          :examples $ [] $ quote LocationHost
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
            :names $ {} (:assign! |assign) (:origin |origin) (:reload! |reload) (:replace! |replace)
          :schema $ quote Trait
          :tags $ #{} :ffi :js-host
        'LocationSnapshot $ %{} 'CodeEntry
          :doc "|Typed copy of the stable browser Location URL fields."
          :code $ quote $ defstruct LocationSnapshot (:href String) (:origin String) (:protocol String) (:host String) (:hostname String) (:port String) (:pathname String) (:search String) (:hash String)
          :schema $ quote StructDef
        'MediaQueryListHost $ %{} 'CodeEntry
          :doc "|External matchMedia result with stable media and matches fields. Listener APIs remain adapter-specific."
          :code $ quote $ deftrait MediaQueryListHost (:media 'String) (:matches? 'Bool)
          :examples $ [] $ quote MediaQueryListHost
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
            :names $ {} $ :matches? |matches
          :schema $ quote Trait
          :tags $ #{} :ffi :js-host
        'MouseEventHost $ %{} 'CodeEntry
          :doc "|External MouseEvent capability that requires EventHost and exposes coordinates, button, and modifier fields used by adapters."
          :code $ quote $ deftrait MouseEventHost ('requires EventHost) (:client-x 'Number) (:client-y 'Number) (:button 'Number) (:alt-key? 'Bool) (:ctrl-key? 'Bool) (:meta-key? 'Bool) (:shift-key? 'Bool)
          :examples $ [] $ quote MouseEventHost
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
            :names $ {} (:alt-key? |altKey) (:client-x |clientX) (:client-y |clientY) (:ctrl-key? |ctrlKey) (:meta-key? |metaKey) (:shift-key? |shiftKey)
          :schema $ quote Trait
          :tags $ #{} :ffi :js-host
        'PointerCaptureElementHost $ %{} 'CodeEntry
          :doc "|原生Element的pointer capture与client边界最小能力。不要求表单/focus属性，不在平台层维护所有权、重复释放或退出策略；缺失active pointer等异常按浏览器传播。"
          :code $ quote $ deftrait PointerCaptureElementHost
            .get-bounding-client-rect $ Fn js-ffi.browser/PointerCaptureElementHost $ -> js-ffi.browser/DOMRectHost
            .set-pointer-capture! $ Fn js-ffi.browser/PointerCaptureElementHost Number $ -> Unit
            .release-pointer-capture! $ Fn js-ffi.browser/PointerCaptureElementHost Number $ -> Unit
            .has-pointer-capture? $ Fn js-ffi.browser/PointerCaptureElementHost Number $ -> Bool
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
            :names $ {} (:get-bounding-client-rect |getBoundingClientRect) (:has-pointer-capture? |hasPointerCapture) (:release-pointer-capture! |releasePointerCapture) (:set-pointer-capture! |setPointerCapture)
          :schema $ quote Trait
        'PointerEventHost $ %{} 'CodeEntry
          :doc "|External PointerEvent capability exposing target-relative layer coordinates used by gesture code."
          :code $ quote $ deftrait PointerEventHost (:layer-x 'Number) (:layer-y 'Number)
          :examples $ [] $ quote PointerEventHost
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
            :names $ {} (:layer-x |layerX) (:layer-y |layerY)
          :schema $ quote Trait
          :tags $ #{} :ffi :js-host
        'PointerInputEventHost $ %{} 'CodeEntry
          :doc "|原生PointerEvent输入能力：pointerId、client坐标、button/buttons、isPrimary与pointerType，并继承EventHost。只暴露平台数据，不进行命中、坐标逆变换或捕获策略；旧layer坐标PointerEventHost保留。"
          :code $ quote $ deftrait PointerInputEventHost ('requires EventHost) (:pointer-id 'Number) (:client-x 'Number) (:client-y 'Number) (:button 'Number) (:buttons 'Number) (:primary? 'Bool) (:pointer-type 'String)
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
            :names $ {} (:button |button) (:buttons |buttons) (:client-x |clientX) (:client-y |clientY) (:pointer-id |pointerId) (:pointer-type |pointerType) (:primary? |isPrimary)
          :schema $ quote Trait
        'PointerPosition $ %{} 'CodeEntry
          :doc "|Normalized pointer coordinates and button index copied from a MouseEvent-like object."
          :code $ quote $ defstruct PointerPosition (:client-x Number) (:client-y Number) (:button Number)
          :examples $ [] $ quote (&%{} PointerPosition :client-x 20 :client-y 30 :button 0)
          :schema $ quote StructDef
        'StorageHost $ %{} 'CodeEntry
          :doc "|External Web Storage capability with nullish lookup and explicit String mutation methods."
          :code $ quote $ deftrait StorageHost (:length 'Number)
            .get-item $ Fn js-ffi.browser/StorageHost String $ -> (JsNullish String)
            .key-at $ Fn js-ffi.browser/StorageHost Number $ -> (JsNullish String)
            .set-item! $ Fn js-ffi.browser/StorageHost String String $ -> Unit
            .remove-item! $ Fn js-ffi.browser/StorageHost String $ -> Unit
            .clear! $ Fn js-ffi.browser/StorageHost $ -> Unit
          :examples $ [] $ quote StorageHost
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
            :names $ {} (:clear! |clear) (:get-item |getItem) (:key-at |key) (:remove-item! |removeItem) (:set-item! |setItem)
          :schema $ quote Trait
          :tags $ #{} :ffi :js-host
        'StyleHost $ %{} 'CodeEntry
          :doc "|External CSSStyleDeclaration capability exposing cssText and property accessors."
          :code $ quote $ deftrait StyleHost (:css-text 'String)
          :examples $ [] $ quote StyleHost
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
            :names $ {} $ :css-text |cssText
            :writable $ #{} :css-text
          :schema $ quote Trait
          :tags $ #{} :ffi :js-host
        'TextSelection $ %{} 'CodeEntry (:doc "|文本选区快照；起止位置和文本长度均按浏览器 UTF-16 code unit 计数。")
          :code $ quote $ defstruct TextSelection
            :start $ Option Number
            :end $ Option Number
            :text-length Number
          :schema $ quote StructDef
        'TextSelectionHost $ %{} 'CodeEntry
          :doc "|输入控件的最小选区字段；selectionStart/End 可能为 null，读取时由 text-selection 逐项检查。"
          :code $ quote $ deftrait TextSelectionHost (:value 'String)
            :selection-start $ JsNullish Number
            :selection-end $ JsNullish Number
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
            :names $ {} (:selection-end |selectionEnd) (:selection-start |selectionStart)
          :schema $ quote Trait
          :tags $ #{} :ffi :js-host
        'Viewport $ %{} 'CodeEntry
          :doc "|Normalized viewport dimensions and device pixel ratio copied from Window."
          :code $ quote $ defstruct Viewport (:width Number) (:height Number) (:device-pixel-ratio Number)
          :examples $ [] $ quote (&%{} Viewport :width 1024 :height 768 :device-pixel-ratio 2)
          :schema $ quote StructDef
        'VisibilityState $ %{} 'CodeEntry
          :doc "|Typed document.visibilityState values with an unknown String variant."
          :code $ quote $ defenum VisibilityState (:visible) (:hidden) (:prerender) (:unknown String)
          :examples $ [] $ quote (%:: VisibilityState :visible)
          :schema $ quote EnumDef
        'WebSocketHost $ %{} 'CodeEntry
          :doc "|External WebSocket capability with readyState, typed event callbacks, and String send/close effects."
          :code $ quote $ deftrait WebSocketHost (:ready-state 'Number)
            :on-open $ Fn js-ffi.browser/EventHost $ -> Unit
            :on-message $ Fn js-ffi.browser/EventHost $ -> Unit
            :on-close $ Fn js-ffi.browser/EventHost $ -> Unit
            :on-error $ Fn js-ffi.browser/EventHost $ -> Unit
            .send! $ Fn js-ffi.browser/WebSocketHost String $ -> Unit
            .close! $ Fn js-ffi.browser/WebSocketHost $ -> Unit
          :examples $ [] $ quote WebSocketHost
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
            :names $ {} (:close! |close) (:on-close |onclose) (:on-error |onerror) (:on-message |onmessage) (:on-open |onopen) (:ready-state |readyState) (:send! |send)
            :writable $ #{} :on-close :on-error :on-message :on-open
          :schema $ quote Trait
          :tags $ #{} :ffi :js-host
        'WindowHost $ %{} 'CodeEntry
          :doc "|External browser Window capability restricted to stable viewport fields, matchMedia, and typed global event listeners."
          :code $ quote $ deftrait WindowHost (:inner-width 'Number) (:inner-height 'Number) (:device-pixel-ratio 'Number) (:document 'js-ffi.browser/DocumentHost)
            :on-before-unload $ Fn js-ffi.browser/EventHost (-> Unit) (:features :io :state :js-ffi)
            .match-media $ Fn js-ffi.browser/WindowHost String $ -> js-ffi.browser/MediaQueryListHost
            .add-event-listener! $ Fn js-ffi.browser/WindowHost String
              Fn js-ffi.browser/EventHost (-> Unit) (:features :io :state :js-ffi)
              -> Unit
            .remove-event-listener! $ Fn js-ffi.browser/WindowHost String
              Fn js-ffi.browser/EventHost (-> Unit) (:features :io :state :js-ffi)
              -> Unit
            .add-event-listener-with-options! $ Fn js-ffi.browser/WindowHost String
              Fn js-ffi.browser/EventHost (-> Unit) (:features :io :state :js-ffi)
              , JsObject $ -> Unit
            .remove-event-listener-with-options! $ Fn js-ffi.browser/WindowHost String
              Fn js-ffi.browser/EventHost (-> Unit) (:features :io :state :js-ffi)
              , JsObject $ -> Unit
            .post-message! $ Fn js-ffi.browser/WindowHost Dynamic String $ -> Unit
            .open $ Fn js-ffi.browser/WindowHost String $ -> (JsNullish js-ffi.browser/WindowHost)
          :examples $ [] $ quote WindowHost
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
            :names $ {} (:add-event-listener! |addEventListener) (:add-event-listener-with-options! |addEventListener) (:device-pixel-ratio |devicePixelRatio) (:document |document) (:inner-height |innerHeight) (:inner-width |innerWidth) (:match-media |matchMedia) (:on-before-unload |onbeforeunload) (:open |open) (:post-message! |postMessage) (:remove-event-listener! |removeEventListener) (:remove-event-listener-with-options! |removeEventListener)
            :writable $ #{} :on-before-unload
          :schema $ quote Trait
          :tags $ #{} :ffi :js-host
        'add-event-listener! $ %{} 'CodeEntry
          :doc "|Register a typed browser window event listener. The callback receives an EventHost and the wrapper returns Unit."
          :code $ quote $ defn add-event-listener! (event-name callback)
            let
                host-window $ window-host
              host-window .add-event-listener! event-name callback
          :examples $ []
            quote $ add-event-listener! |visibilitychange $ fn (event)
              fn-type $ Fn EventHost (-> Unit) (:features :io :js-ffi :state)
              &unit
            quote $ add-event-listener! |beforeunload $ fn (event)
              fn-type $ Fn EventHost (-> Unit) (:features :io :js-ffi :state)
              &unit
          :schema $ quote $ Fn String
            Fn EventHost (-> Unit) (:features :io :js-ffi :state)
            -> Unit
            :features :js-ffi
        'add-event-listener-with-options! $ %{} 'CodeEntry
          :doc "|Register a typed browser window event listener with explicit EventListenerOptions (e.g. passive:false for cancelable wheel/touch listeners)."
          :code $ quote $ defn add-event-listener-with-options! (event-name callback options)
            let
                host-window $ window-host
              host-window .add-event-listener-with-options! event-name callback $ event-listener-options->js options
              , &unit
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn String
            Fn EventHost (-> Unit) (:features :io :js-ffi :state)
            , EventListenerOptions (-> Unit) (:features :js-ffi)
        'alert! $ %{} 'CodeEntry
          :doc "|Show one blocking browser alert String and return Unit."
          :code $ quote $ defn alert! (message) (js/alert message) &unit
          :schema $ quote $ Fn String (-> Unit) (:features :js-ffi)
        'append-child! $ %{} 'CodeEntry
          :doc "|Appends one typed DOM host element to another and returns the child. This keeps DOM insertion inside the browser FFI boundary."
          :code $ quote $ defn append-child! (parent child) (parent .append-child! child)
          :schema $ quote $ Fn DomElementHost DomElementHost (-> DomElementHost) (:features :js-ffi)
        'blob-create $ %{} 'CodeEntry
          :doc "|Create a browser Blob containing one UTF-8 String part."
          :code $ quote $ defn blob-create (text)
            js-cast
              calcit.js/new js/Blob $ js/Array.of text
              , BlobHost
          :schema $ quote $ Fn String (-> BlobHost) (:features :js-ffi)
        'blob-text $ %{} 'CodeEntry
          :doc "|Await Blob.text once and decode the UTF-8 String or normalize a JsError."
          :code $ quote $ defn blob-text (blob)
            fn-type $ Fn BlobHost
              -> $ Result String shared/JsError
              :features :js-ffi
              :async
            match
              try-js $ contract/expect-string |blob.text $ calcit.js/js-await (blob .text)
              (:ok text) (Result :ok text)
              (:err message)
                Result :err $ shared/normalize-error message
          :schema $ quote $ Fn BlobHost
            -> $ Result String shared/JsError
            :features :js-ffi
        'cancel-animation-frame! $ %{} 'CodeEntry
          :doc "|Cancel a browser numeric handle; unknown handles are harmless."
          :code $ quote $ defn cancel-animation-frame! (handle) (js/cancelAnimationFrame handle) &unit
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn Number (-> Unit) (:features :js-ffi)
        'child-element-at $ %{} 'CodeEntry
          :doc "|Return the indexed child element as Option, normalizing the host nullish result."
          :code $ quote $ defn child-element-at (children idx)
            js-nullish->option $ children .item idx
          :schema $ quote $ Fn DomChildrenHost Number
            -> $ Option DomElementHost
            :features :js-ffi
        'clear-interval! $ %{} 'CodeEntry
          :doc "|Cancel a browser numeric handle; unknown handles are harmless."
          :code $ quote $ defn clear-interval! (handle) (js/clearInterval handle) &unit
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn Number (-> Unit) (:features :js-ffi)
        'clear-timeout! $ %{} 'CodeEntry
          :doc "|Cancel a browser numeric handle; unknown handles are harmless."
          :code $ quote $ defn clear-timeout! (handle) (js/clearTimeout handle) &unit
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn Number (-> Unit) (:features :js-ffi)
        'clipboard-read-text! $ %{} 'CodeEntry
          :doc "|Await navigator.clipboard.readText exactly once and normalize failures as Result.err<JsError>."
          :code $ quote $ defn clipboard-read-text! ()
            fn-type $ Fn
              -> $ Result String shared/JsError
              :features :js-ffi
              :async
            match
              try-js $ contract/expect-string |navigator.clipboard.readText $ calcit.js/js-await (js/navigator.clipboard.readText)
              (:ok text) (Result :ok text)
              (:err message)
                Result :err $ shared/normalize-error message
          :schema $ quote $ Fn
            -> $ Result String shared/JsError
            :features :js-ffi
        'clipboard-write-text! $ %{} 'CodeEntry
          :doc "|Write text to the browser clipboard through navigator.clipboard. The host Promise is not awaited and the adapter returns Unit."
          :code $ quote $ defn clipboard-write-text! (text) (js/navigator.clipboard.writeText text) &unit
          :schema $ quote $ Fn String (-> Unit) (:features :js-ffi)
        'console-error! $ %{} 'CodeEntry
          :doc "|Compatibility wrapper for shared/console-error!. It accepts one String and returns Unit."
          :code $ quote $ defn console-error! (message) (shared/console-error! message)
          :examples $ [] $ quote (console-error! |failed)
          :schema $ quote $ Fn String (-> Unit)
        'console-log! $ %{} 'CodeEntry
          :doc "|Compatibility wrapper for shared/console-log!. It accepts one String and returns Unit instead of leaking host undefined."
          :code $ quote $ defn console-log! (message) (shared/console-log! message)
          :examples $ [] $ quote (console-log! |ready)
          :schema $ quote $ Fn String (-> Unit)
        'create-element $ %{} 'CodeEntry
          :doc "|Create a DOM element through DocumentHost and return its typed host capability."
          :code $ quote $ defn create-element (tag-name)
            let
                host-document $ document-host
              host-document .create-element tag-name
          :schema $ quote $ Fn String (-> DomElementHost) (:features :js-ffi)
        'create-element-ns $ %{} 'CodeEntry
          :doc "|Create a namespaced DOM element (for example SVG) through DocumentHost."
          :code $ quote $ defn create-element-ns (namespace tag-name)
            let
                host $ document-host
              host .create-element-ns namespace tag-name
          :schema $ quote $ Fn String String (-> DomElementHost) (:features :js-ffi)
        'data-transfer-host $ %{} 'CodeEntry (:doc "|受检转换 DataTransfer 宿主能力，保持对象身份并检查方法可调用。")
          :code $ quote $ defn data-transfer-host (value) (js-cast value 'DataTransferHost)
          :schema $ quote $ Fn T (-> DataTransferHost) (:generics T) (:features :js-ffi)
        'decode-document-ready-state $ %{} 'CodeEntry
          :doc "|Decode document.readyState String to DocumentReadyState while preserving unknown values."
          :code $ quote $ defn decode-document-ready-state (raw)
            match raw
              |loading $ DocumentReadyState :loading
              |interactive $ DocumentReadyState :interactive
              |complete $ DocumentReadyState :complete
              _ $ DocumentReadyState :unknown raw
          :examples $ []
            quote $ decode-document-ready-state |complete
            quote $ decode-document-ready-state |future-state
          :schema $ quote $ Fn String (-> DocumentReadyState)
          :tests $ [] $ %{} 'TestEntry (:name |literal-state-contract)
            :code $ quote $ do
              assert= (DocumentReadyState :loading) (decode-document-ready-state |loading)
              assert= (DocumentReadyState :interactive) (decode-document-ready-state |interactive)
              assert= (DocumentReadyState :complete) (decode-document-ready-state |complete)
              assert= (DocumentReadyState :unknown |future-state) (decode-document-ready-state |future-state)
              assert= (DocumentReadyState :unknown |) (decode-document-ready-state |)
            :tags $ #{} :state-decoder :unit
        'decode-font-face-status $ %{} 'CodeEntry
          :doc "|Decode FontFace.status String to FontFaceStatus while preserving unknown values."
          :code $ quote $ defn decode-font-face-status (raw)
            match raw
              |unloaded $ FontFaceStatus :unloaded
              |loading $ FontFaceStatus :loading
              |loaded $ FontFaceStatus :loaded
              |error $ FontFaceStatus :error
              _ $ FontFaceStatus :unknown raw
          :schema $ quote $ Fn String (-> FontFaceStatus)
          :tests $ [] $ %{} 'TestEntry (:name |decode-variants)
            :code $ quote $ do
              assert= (decode-font-face-status |unloaded) (FontFaceStatus :unloaded)
              assert= (decode-font-face-status |loading) (FontFaceStatus :loading)
              assert= (decode-font-face-status |loaded) (FontFaceStatus :loaded)
              assert= (decode-font-face-status |error) (FontFaceStatus :error)
              assert= (decode-font-face-status |custom) (FontFaceStatus :unknown |custom)
            :tags $ #{} :state-decoder
        'decode-visibility-state $ %{} 'CodeEntry
          :doc "|Decode document.visibilityState String to VisibilityState while preserving unknown values."
          :code $ quote $ defn decode-visibility-state (raw)
            match raw
              |visible $ VisibilityState :visible
              |hidden $ VisibilityState :hidden
              |prerender $ VisibilityState :prerender
              _ $ VisibilityState :unknown raw
          :examples $ [] $ quote (decode-visibility-state |hidden)
          :schema $ quote $ Fn String (-> VisibilityState)
          :tests $ [] $ %{} 'TestEntry (:name |literal-state-contract)
            :code $ quote $ do
              assert= (VisibilityState :visible) (decode-visibility-state |visible)
              assert= (VisibilityState :hidden) (decode-visibility-state |hidden)
              assert= (VisibilityState :prerender) (decode-visibility-state |prerender)
              assert= (VisibilityState :unknown |future-state) (decode-visibility-state |future-state)
              assert= (VisibilityState :unknown |) (decode-visibility-state |)
            :tags $ #{} :state-decoder :unit
        'document-active-element $ %{} 'CodeEntry
          :doc "|Return the focused element as Option<DomElementHost>; an absent active element yields none."
          :code $ quote $ defn document-active-element ()
            let
                host $ document-host
              js-nullish->option $ host :active-element
          :schema $ quote $ Fn
            -> $ Option DomElementHost
            :features :js-ffi
        'document-add-event-listener! $ %{} 'CodeEntry
          :doc "|在document上注册事件监听器；visibilitychange等事件无需将document转换成DOM元素。"
          :code $ quote $ defn document-add-event-listener! (event-name callback)
            let
                document $ document-host
              document .add-event-listener! event-name callback
          :schema $ quote $ Fn String
            Fn EventHost (-> Unit) (:features :io :js-ffi :state)
            -> Unit
            :features :js-ffi
        'document-add-event-listener-with-options! $ %{} 'CodeEntry
          :doc "|Register a typed document event listener with explicit EventListenerOptions (capture, once, passive)."
          :code $ quote $ defn document-add-event-listener-with-options! (event-name callback options)
            let
                document $ document-host
              document .add-event-listener-with-options! event-name callback $ event-listener-options->js options
              , &unit
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn String
            Fn EventHost (-> Unit) (:features :io :js-ffi :state)
            , EventListenerOptions (-> Unit) (:features :js-ffi)
        'document-append-body! $ %{} 'CodeEntry
          :doc "|将元素附加到 document.body，返回 Unit；若 body 尚不存在，则明确报告 JS FFI 契约错误。"
          :code $ quote $ defn document-append-body! (element)
            match (document-body)
              (:some body-element)
                do (append-child! body-element element) &unit
              (:none)
                raise "|JS FFI contract violation: document.body expected Object, got nullish"
          :schema $ quote $ Fn DomElementHost (-> Unit) (:features :js-ffi)
        'document-available? $ %{} 'CodeEntry
          :doc "|Return whether document is present. Use this guard before touching DOM objects so shared code can be checked in both Node.js and browsers. Example: (document-available?) => true"
          :code $ quote $ defn document-available? () (calcit.js/exists? js/document)
          :examples $ [] $ quote (document-available?)
          :ffi $ {} (:backend :js) (:target :browser)
            :js $ {} $ :file |js-ffi-assets/document-available.js
          :schema $ quote $ Fn (-> Bool) (:features :js-ffi)
        'document-body $ %{} 'CodeEntry
          :doc "|Return document.body as a typed DomElementHost through DocumentHost."
          :code $ quote $ defn document-body ()
            let
                host $ document-host
              js-nullish->option $ host :body
          :schema $ quote $ Fn
            -> $ Option DomElementHost
            :features :js-ffi
        'document-element $ %{} 'CodeEntry
          :doc "|Return document.documentElement as Option<DomElementHost>."
          :code $ quote $ defn document-element ()
            let
                host $ document-host
              js-nullish->option $ host :document-element
          :schema $ quote $ Fn
            -> $ Option DomElementHost
            :features :js-ffi
        'document-fonts $ %{} 'CodeEntry
          :doc "|Return document.fonts as the typed FontFaceSetHost capability while preserving the shared host FontFaceSet identity."
          :code $ quote $ defn document-fonts ()
            js-cast
              js/Reflect.get (document-host) |fonts
              , FontFaceSetHost
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn (-> FontFaceSetHost) (:features :js-ffi)
        'document-host $ %{} 'CodeEntry
          :doc "|Return the typed DocumentHost capability for the current browser document."
          :code $ quote $ defn document-host () (unsafe-coerce js/document DocumentHost)
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn (-> DocumentHost) (:features :js-ffi)
        'document-ready-state $ %{} 'CodeEntry
          :doc "|Read and decode document.readyState through the typed DocumentHost contract."
          :code $ quote $ defn document-ready-state ()
            let
                host-document $ document-host
              decode-document-ready-state $ host-document :ready-state
          :examples $ [] $ quote (document-ready-state)
          :schema $ quote $ Fn (-> DocumentReadyState) (:features :js-ffi)
        'document-remove-event-listener! $ %{} 'CodeEntry (:doc "|移除先前在document上注册的监听器；必须传入注册时的同一个回调函数。")
          :code $ quote $ defn document-remove-event-listener! (event-name callback)
            let
                document $ document-host
              document .remove-event-listener! event-name callback
          :schema $ quote $ Fn String
            Fn EventHost (-> Unit) (:features :io :js-ffi :state)
            -> Unit
            :features :js-ffi
        'document-remove-event-listener-with-options! $ %{} 'CodeEntry
          :doc "|Remove a previously registered document event listener with matching EventListenerOptions (capture flag)."
          :code $ quote $ defn document-remove-event-listener-with-options! (event-name callback options)
            let
                document $ document-host
              document .remove-event-listener-with-options! event-name callback $ event-listener-options->js options
              , &unit
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn String
            Fn EventHost (-> Unit) (:features :io :js-ffi :state)
            , EventListenerOptions (-> Unit) (:features :js-ffi)
        'document-title $ %{} 'CodeEntry
          :doc "|Read document.title through DocumentHost. Returns an empty String when document is unavailable."
          :code $ quote $ defn document-title () (str js/document.title)
          :examples $ [] $ quote (document-title)
          :schema $ quote $ Fn (-> String) (:features :js-ffi)
        'document-title! $ %{} 'CodeEntry (:doc "|Set document.title through DocumentHost.")
          :code $ quote $ defn document-title! (title)
            let
                host $ document-host
              calcit.js/set! (.-title host) title
              , &unit
          :schema $ quote $ Fn String (-> Unit) (:features :js-ffi)
        'drag-event-host $ %{} 'CodeEntry (:doc "|受检转换拖拽事件宿主能力；dataTransfer 允许为空。")
          :code $ quote $ defn drag-event-host (value) (js-cast value 'DragEventHost)
          :schema $ quote $ Fn T (-> DragEventHost) (:generics T) (:features :js-ffi)
        'element-add-event-listener! $ %{} 'CodeEntry (:doc "|Register a typed event listener on one element.")
          :code $ quote $ defn element-add-event-listener! (element event-name callback) (element .add-event-listener! event-name callback) &unit
          :schema $ quote $ Fn DomElementHost String
            Fn EventHost (-> Unit) (:features :io :js-ffi :state)
            -> Unit
            :features :js-ffi
        'element-add-event-listener-with-options! $ %{} 'CodeEntry
          :doc "|Register a typed event listener on one element with explicit EventListenerOptions (e.g. passive:false for wheel/touch preventDefault)."
          :code $ quote $ defn element-add-event-listener-with-options! (element event-name callback options)
            element .add-event-listener-with-options! event-name callback $ event-listener-options->js options
            , &unit
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn DomElementHost String
            Fn EventHost (-> Unit) (:features :io :js-ffi :state)
            , EventListenerOptions (-> Unit) (:features :js-ffi)
        'element-blur! $ %{} 'CodeEntry (:doc "|Blur an HTML element with blur capability.")
          :code $ quote $ defn element-blur! (element) (element .blur!) &unit
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn DomElementHost (-> Unit) (:features :js-ffi)
        'element-bounding-client-rect $ %{} 'CodeEntry (:doc "|读取原生client边界并受检为只读DOMRectHost；不缓存，不乘DPR，原生异常保留。")
          :code $ quote $ defn element-bounding-client-rect (element)
            js-cast (element .get-bounding-client-rect) 'DOMRectHost
          :schema $ quote $ Fn PointerCaptureElementHost (-> DOMRectHost) (:features :js-ffi)
        'element-bounding-rect $ %{} 'CodeEntry
          :doc "|Copy getBoundingClientRect into a normalized ElementRect; a non-object result or non-Number field raises a contract violation."
          :code $ quote $ defn element-bounding-rect (element)
            let
                rect $ contract/expect-object |element.getBoundingClientRect $ js/Reflect.apply (js/Reflect.get element |getBoundingClientRect) element (js/Array.of)
              ElementRect :x
                contract/expect-number |rect.x $ js/Reflect.get rect |x
                , :y
                  contract/expect-number |rect.y $ js/Reflect.get rect |y
                  , :width
                    contract/expect-number |rect.width $ js/Reflect.get rect |width
                    , :height $ contract/expect-number |rect.height $ js/Reflect.get rect |height
          :examples $ [] $ quote (element-bounding-rect element)
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn DomElementHost (-> ElementRect) (:features :js-ffi)
        'element-checked? $ %{} 'CodeEntry
          :doc "|Read element.checked as Bool; a missing or non-Bool value raises a contract violation."
          :code $ quote $ defn element-checked? (element)
            contract/expect-bool |element.checked $ js/Reflect.get element |checked
          :examples $ [] $ quote (element-checked? checkbox)
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn DomElementHost (-> Bool) (:features :js-ffi)
        'element-class-add! $ %{} 'CodeEntry
          :doc "|Add one class token through element.classList; an empty or whitespace-containing token raises the host DOMException."
          :code $ quote $ defn element-class-add! (element class-name)
            let
                tokens $ contract/expect-object |element.classList $ js/Reflect.get element |classList
              js/Reflect.apply (js/Reflect.get tokens |add) tokens $ js/Array.of class-name
            , &unit
          :examples $ [] $ quote (element-class-add! element |active)
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn DomElementHost String (-> Unit) (:features :js-ffi)
        'element-class-remove! $ %{} 'CodeEntry
          :doc "|Remove one class token through element.classList; an empty or whitespace-containing token raises the host DOMException."
          :code $ quote $ defn element-class-remove! (element class-name)
            let
                tokens $ contract/expect-object |element.classList $ js/Reflect.get element |classList
              js/Reflect.apply (js/Reflect.get tokens |remove) tokens $ js/Array.of class-name
            , &unit
          :examples $ [] $ quote (element-class-remove! element |active)
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn DomElementHost String (-> Unit) (:features :js-ffi)
        'element-class-toggle! $ %{} 'CodeEntry
          :doc "|Toggle one class token and return whether it is present afterwards; an invalid token raises the host DOMException and a non-Bool host result raises a contract violation."
          :code $ quote $ defn element-class-toggle! (element class-name)
            let
                tokens $ contract/expect-object |element.classList $ js/Reflect.get element |classList
              contract/expect-bool |element.classList.toggle $ js/Reflect.apply (js/Reflect.get tokens |toggle) tokens $ js/Array.of class-name
          :examples $ [] $ quote (element-class-toggle! element |active)
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn DomElementHost String (-> Bool) (:features :js-ffi)
        'element-clone $ %{} 'CodeEntry
          :doc "|Clone a DOM element, optionally including its descendants."
          :code $ quote $ defn element-clone (element deep?) (.clone-node element deep?)
          :schema $ quote $ Fn DomElementHost Bool (-> DomElementHost) (:features :js-ffi)
        'element-data-get $ %{} 'CodeEntry
          :doc "|Read one data-* attribute as Option<String> through element.dataset."
          :code $ quote $ defn element-data-get (element key)
            let
                dataset $ contract/expect-object |element.dataset $ element :dataset
                value $
                  shared/reflect-host
                  , .get dataset key
              if (js-nullish? value) None $ Some $ contract/expect-string |element.dataset value
          :schema $ quote $ Fn DomElementHost String
            -> $ Option String
            :features :js-ffi
        'element-data-remove! $ %{} 'CodeEntry
          :doc "|Remove one data-* attribute through element.dataset."
          :code $ quote $ defn element-data-remove! (element key)
            (shared/reflect-host) .delete-property (element :dataset) key
            , &unit
          :schema $ quote $ Fn DomElementHost String (-> Unit) (:features :js-ffi)
        'element-data-set! $ %{} 'CodeEntry
          :doc "|Set one data-* attribute through element.dataset."
          :code $ quote $ defn element-data-set! (element key value)
            (shared/reflect-host) .set (element :dataset) key value
            , &unit
          :schema $ quote $ Fn DomElementHost String String (-> Unit) (:features :js-ffi)
        'element-dataset $ %{} 'CodeEntry
          :doc "|Returns the raw DOM element dataset object. Prefer element-data-get / element-data-set! / element-data-remove! for typed access; this raw accessor is deprecated and will be removed in a future release."
          :code $ quote $ defn element-dataset (element) (element :dataset)
          :schema $ quote $ Fn DomElementHost (-> JsObject) (:features :js-ffi)
        'element-dispatch-event! $ %{} 'CodeEntry
          :doc "|Dispatch a host Event through an element and return whether it was not canceled."
          :code $ quote $ defn element-dispatch-event! (element event)
            contract/expect-bool |element.dispatchEvent $ element .dispatch-event! event
          :schema $ quote $ Fn DomElementHost EventHost (-> Bool) (:features :js-ffi)
        'element-files $ %{} 'CodeEntry
          :doc "|Read element.files as Option<FileListHost>. A file input with no selected files returns Some of an empty FileListHost; elements without files return None; non-FileList truthy values fail the checked cast."
          :code $ quote $ defn element-files (element)
            match
              js-nullish->option $ js/Reflect.get element |files
              (:some raw)
                Some $ js-cast raw FileListHost
              (:none) None
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn DomElementHost
            -> $ Option FileListHost
            :features :js-ffi
        'element-first-child $ %{} 'CodeEntry
          :doc "|Return the first child element as Option, normalizing a missing child."
          :code $ quote $ defn element-first-child (element)
            js-nullish->option $ element :first-element-child
          :schema $ quote $ Fn DomElementHost
            -> $ Option DomElementHost
            :features :js-ffi
        'element-focus! $ %{} 'CodeEntry (:doc "|Focus an HTML element with focus capability.")
          :code $ quote $ defn element-focus! (element) (element .focus!) &unit
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn DomElementHost (-> Unit) (:features :js-ffi)
        'element-get-attribute $ %{} 'CodeEntry (:doc "|Read a DOM attribute as Option<String>.")
          :code $ quote $ defn element-get-attribute (element key)
            js-nullish->option $ element .get-attribute key
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn DomElementHost String
            -> $ Option String
            :features :js-ffi
        'element-has-class? $ %{} 'CodeEntry
          :doc "|Return whether an element has one class token; a non-Bool host result raises a contract violation."
          :code $ quote $ defn element-has-class? (element class-name)
            let
                tokens $ contract/expect-object |element.classList $ js/Reflect.get element |classList
              contract/expect-bool |element.classList.contains $ js/Reflect.apply (js/Reflect.get tokens |contains) tokens $ js/Array.of class-name
          :examples $ [] $ quote (element-has-class? element |active)
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn DomElementHost String (-> Bool) (:features :js-ffi)
        'element-has-pointer-capture? $ %{} 'CodeEntry
          :doc "|直接调用原生Element pointer capture方法；Number不保证pointer已active，值域/异常/隐式释放遵守浏览器语义。"
          :code $ quote $ defn element-has-pointer-capture? (element pointer-id) (element .has-pointer-capture? pointer-id)
          :schema $ quote $ Fn PointerCaptureElementHost Number (-> Bool) (:features :js-ffi)
        'element-host $ %{} 'CodeEntry
          :doc "|Validate an opaque host value as an object and expose the shared DOM element capability."
          :code $ quote $ defn element-host (value)
            unsafe-coerce (expect-host-kind |DOM.element-host |element value) 'js-ffi.browser/DomElementHost
          :schema $ quote $ Fn T (-> DomElementHost) (:generics T) (:features :js-ffi)
        'element-inner-text $ %{} 'CodeEntry
          :doc "|Read rendered element.innerText as String; unlike textContent, innerText reflects CSS visibility and line breaks. Missing or non-String innerText (such as SVG elements) raises a contract violation."
          :code $ quote $ defn element-inner-text (element)
            contract/expect-string |element.innerText $ js/Reflect.get element |innerText
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn DomElementHost (-> String) (:features :js-ffi)
        'element-matches? $ %{} 'CodeEntry
          :doc "|Match a CSS selector; invalid selectors raise DOMException."
          :code $ quote $ defn element-matches? (element selector) (element .matches? selector)
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn DomElementHost String (-> Bool) (:features :js-ffi)
        'element-query-selector $ %{} 'CodeEntry (:doc "|Find a descendant or return Option.none.")
          :code $ quote $ defn element-query-selector (element selector)
            js-nullish->option $ element .query-selector selector
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn DomElementHost String
            -> $ Option DomElementHost
            :features :js-ffi
        'element-release-pointer-capture! $ %{} 'CodeEntry
          :doc "|直接调用原生Element pointer capture方法；Number不保证pointer已active，值域/异常/隐式释放遵守浏览器语义。"
          :code $ quote $ defn element-release-pointer-capture! (element pointer-id) (element .release-pointer-capture! pointer-id)
          :schema $ quote $ Fn PointerCaptureElementHost Number (-> Unit) (:features :js-ffi)
        'element-remove! $ %{} 'CodeEntry
          :doc "|Remove a DOM element from its current parent and return Unit."
          :code $ quote $ defn element-remove! (element) (element .remove!)
          :schema $ quote $ Fn DomElementHost (-> Unit) (:features :js-ffi)
        'element-remove-attribute! $ %{} 'CodeEntry (:doc "|Remove a DOM attribute.")
          :code $ quote $ defn element-remove-attribute! (element key) (element .remove-attribute! key) &unit
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn DomElementHost String (-> Unit) (:features :js-ffi)
        'element-remove-event-listener! $ %{} 'CodeEntry (:doc "|Remove a typed event listener from one element.")
          :code $ quote $ defn element-remove-event-listener! (element event-name callback) (element .remove-event-listener! event-name callback) &unit
          :schema $ quote $ Fn DomElementHost String
            Fn EventHost (-> Unit) (:features :io :js-ffi :state)
            -> Unit
            :features :js-ffi
        'element-remove-event-listener-with-options! $ %{} 'CodeEntry
          :doc "|Remove a previously registered event listener from one element with matching EventListenerOptions (capture flag)."
          :code $ quote $ defn element-remove-event-listener-with-options! (element event-name callback options)
            element .remove-event-listener-with-options! event-name callback $ event-listener-options->js options
            , &unit
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn DomElementHost String
            Fn EventHost (-> Unit) (:features :io :js-ffi :state)
            , EventListenerOptions (-> Unit) (:features :js-ffi)
        'element-request-fullscreen! $ %{} 'CodeEntry
          :doc "|Request fullscreen for a typed element. The host Promise is not awaited and the adapter returns Unit."
          :code $ quote $ defn element-request-fullscreen! (element) (element .request-fullscreen!) &unit
          :schema $ quote $ Fn DomElementHost (-> Unit) (:features :js-ffi)
        'element-scroll-height $ %{} 'CodeEntry
          :doc "|Read DOM scrollHeight after a Number check; this is content height, not clientHeight. Host getter exceptions propagate."
          :code $ quote $ defn element-scroll-height (element)
            contract/expect-number |DOM.element.scrollHeight $ element :scroll-height
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn DomElementHost (-> Number) (:features :js-ffi)
        'element-scroll-into-view! $ %{} 'CodeEntry
          :doc "|Scroll an element into view with the default host options; host exceptions propagate."
          :code $ quote $ defn element-scroll-into-view! (element)
            js/Reflect.apply (js/Reflect.get element |scrollIntoView) element $ js/Array.of
            , &unit
          :examples $ [] $ quote (element-scroll-into-view! element)
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn DomElementHost (-> Unit) (:features :js-ffi)
        'element-scroll-to-bottom! $ %{} 'CodeEntry
          :doc "|Assign checked scrollHeight to scrollTop immediately. Native DOM clamps the value; no smooth scrolling, viewport scroll or exception fallback."
          :code $ quote $ defn element-scroll-to-bottom! (element)
            calcit.js/set! (.-scrollTop element) (element-scroll-height element)
            , &unit
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn DomElementHost (-> Unit) (:features :js-ffi)
        'element-select! $ %{} 'CodeEntry
          :doc "|Select the editable text of an input or textarea element and return Unit."
          :code $ quote $ defn element-select! (element) (element .select!) &unit
          :schema $ quote $ Fn DomSelectableHost (-> Unit) (:features :js-ffi)
        'element-set-attribute! $ %{} 'CodeEntry (:doc "|Set a DOM attribute.")
          :code $ quote $ defn element-set-attribute! (element key text) (element .set-attribute! key text) &unit
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn DomElementHost String String (-> Unit) (:features :js-ffi)
        'element-set-checked! $ %{} 'CodeEntry
          :doc "|Set element.checked from a Bool and return Unit."
          :code $ quote $ defn element-set-checked! (element checked) (js/Reflect.set element |checked checked) &unit
          :examples $ [] $ quote (element-set-checked! checkbox true)
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn DomElementHost Bool (-> Unit) (:features :js-ffi)
        'element-set-class-name! $ %{} 'CodeEntry
          :doc "|Replace one element className through DomElementHost.className."
          :code $ quote $ defn element-set-class-name! (element class-name)
            calcit.js/set! (.-className element) class-name
            , &unit
          :schema $ quote $ Fn DomElementHost String (-> Unit) (:features :js-ffi)
        'element-set-css-text! $ %{} 'CodeEntry
          :doc "|Replace one element full inline style text through element.style.cssText."
          :code $ quote $ defn element-set-css-text! (element text)
            let
                style $ element-style element
              calcit.js/set! (.-cssText style) text
              , &unit
          :schema $ quote $ Fn DomElementHost String (-> Unit) (:features :js-ffi)
        'element-set-hidden! $ %{} 'CodeEntry
          :doc "|Toggle one element hidden flag through DomElementHost.hidden."
          :code $ quote $ defn element-set-hidden! (element hidden)
            calcit.js/set! (.-hidden element) hidden
            , &unit
          :schema $ quote $ Fn DomElementHost Bool (-> Unit) (:features :js-ffi)
        'element-set-inner-html! $ %{} 'CodeEntry
          :doc "|Replace one element HTML through DomElementHost.innerHTML."
          :code $ quote $ defn element-set-inner-html! (element html)
            calcit.js/set! (.-innerHTML element) html
            , &unit
          :schema $ quote $ Fn DomElementHost String (-> Unit) (:features :js-ffi)
        'element-set-inner-text! $ %{} 'CodeEntry
          :doc "|Replace rendered element.innerText through checked DomInnerTextHost; unlike textContent, writing innerText normalizes line breaks into rendered breaks and rejects non-HTML elements before writing."
          :code $ quote $ defn element-set-inner-text! (element text)
            let
                host $ js-cast element 'js-ffi.browser/DomInnerTextHost
              calcit.js/set! (.-innerText host) text
              , &unit
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn DomElementHost String (-> Unit) (:features :js-ffi)
        'element-set-placeholder! $ %{} 'CodeEntry
          :doc "|Set an input-like element placeholder through checked DomPlaceholderHost; unsupported elements fail before writing."
          :code $ quote $ defn element-set-placeholder! (element text)
            let
                host $ js-cast element 'js-ffi.browser/DomPlaceholderHost
              calcit.js/set! (.-placeholder host) text
              , &unit
          :schema $ quote $ Fn DomElementHost String (-> Unit) (:features :js-ffi)
        'element-set-pointer-capture! $ %{} 'CodeEntry
          :doc "|直接调用原生Element pointer capture方法；Number不保证pointer已active，值域/异常/隐式释放遵守浏览器语义。"
          :code $ quote $ defn element-set-pointer-capture! (element pointer-id) (element .set-pointer-capture! pointer-id)
          :schema $ quote $ Fn PointerCaptureElementHost Number (-> Unit) (:features :js-ffi)
        'element-set-style! $ %{} 'CodeEntry
          :doc "|Set one inline CSS property on an element and return Unit."
          :code $ quote $ defn element-set-style! (element property value)
            (shared/reflect-host) .set (element :style) property value
            , &unit
          :schema $ quote $ Fn DomElementHost String String (-> Unit) (:features :js-ffi)
        'element-set-text-content! $ %{} 'CodeEntry
          :doc "|Replace one element text content through DomElementHost.textContent."
          :code $ quote $ defn element-set-text-content! (element text)
            calcit.js/set! (.-textContent element) text
            , &unit
          :schema $ quote $ Fn DomElementHost String (-> Unit) (:features :js-ffi)
        'element-set-value! $ %{} 'CodeEntry
          :doc "|Set an input-like element value through checked DomValueHost; unsupported elements fail before writing."
          :code $ quote $ defn element-set-value! (element value)
            let
                host $ js-cast element 'js-ffi.browser/DomValueHost
              calcit.js/set! (.-value host) value
              , &unit
          :schema $ quote $ Fn DomElementHost String (-> Unit) (:features :js-ffi)
        'element-snapshot $ %{} 'CodeEntry
          :doc "|Copy a typed DOM element into ElementSnapshot, converting nullish textContent to Option<String>."
          :code $ quote $ defn element-snapshot (element)
            &%{} ElementSnapshot :id (element :id) :class-name (element :class-name) :text-content
              js-nullish->option $ element :text-content
              , :child-count $ element :child-element-count
          :examples $ [] $ quote ElementSnapshot
          :schema $ quote $ Fn DomElementHost (-> ElementSnapshot) (:features :js-ffi)
        'element-style $ %{} 'CodeEntry
          :doc "|Returns the raw DOM element style object. Prefer element-style-get / element-set-style! for typed access; this raw accessor is deprecated and will be removed in a future release."
          :code $ quote $ defn element-style (element) (element :style)
          :schema $ quote $ Fn DomElementHost (-> StyleHost) (:features :js-ffi)
        'element-style-get $ %{} 'CodeEntry
          :doc "|Read one inline CSS property as Option<String> through element.style."
          :code $ quote $ defn element-style-get (element key)
            let
                style $ element :style
                kind $ if (js-nullish? style) |nullish $ js/typeof style
              if (= |object kind)
                let
                    value $
                      shared/reflect-host
                      , .get style key
                  if (js-nullish? value) None $ Some $ contract/expect-string |element.style value
                raise $ str "|JS FFI contract violation: " |element.style "| expected Object, got " kind
          :schema $ quote $ Fn DomElementHost String
            -> $ Option String
            :features :js-ffi
        'element-value $ %{} 'CodeEntry
          :doc "|Read element.value as String; a missing or non-String value raises a contract violation."
          :code $ quote $ defn element-value (element)
            contract/expect-string |element.value $ js/Reflect.get element |value
          :examples $ [] $ quote (element-value input)
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn DomElementHost (-> String) (:features :js-ffi)
        'event-host $ %{} 'CodeEntry
          :doc "|Validate an opaque host value as an object and expose the shared browser Event capability."
          :code $ quote $ defn event-host (value)
            unsafe-coerce (expect-host-kind |DOM.event-host |event value) 'js-ffi.browser/EventHost
          :schema $ quote $ Fn T (-> EventHost) (:generics T) (:features :js-ffi)
        'event-listener-host $ %{} 'CodeEntry
          :doc "|Validate an opaque host value as a browser Event listener callback."
          :code $ quote $ defn event-listener-host (value)
            js-cast (contract/expect-function |DOM.event-listener-host value)
              Fn js-ffi.browser/EventHost $ -> Unit
          :schema $ quote $ Fn T
            -> $ Fn EventHost $ -> Unit
            :generics T
            :features :js-ffi
        'event-listener-options->js $ %{} 'CodeEntry
          :doc "|Convert EventListenerOptions into a plain JavaScript options object containing only fields explicitly set to Some."
          :code $ quote $ defn event-listener-options->js (options) (to-js-dict options)
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn EventListenerOptions (-> JsObject) (:features :js-ffi)
        'event-stop-propagation! $ %{} 'CodeEntry
          :doc "|Stop propagation of a browser Event and return Unit."
          :code $ quote $ defn event-stop-propagation! (event) (event .stop-propagation!) &unit
          :schema $ quote $ Fn EventHost (-> Unit) (:features :js-ffi)
        'event-target-element $ %{} 'CodeEntry
          :doc "|Decode the event target as Option<DomElementHost>; non-element or absent targets yield none."
          :code $ quote $ defn event-target-element (event)
            let
                target $ event :target
              if (host-kind? |element target)
                Some $ unsafe-coerce target 'js-ffi.browser/DomElementHost
                , None
          :schema $ quote $ Fn EventHost
            -> $ Option DomElementHost
            :features :js-ffi
        'event-target-value $ %{} 'CodeEntry
          :doc "|Read event.target.value as Option<String>; a null target or a non-String value becomes none and never throws."
          :code $ quote $ defn event-target-value (event)
            let
                target $ event :target
              if (js-nullish? target) None $ let
                  value $ js/Reflect.get target |value
                if
                  = |string $ js/typeof value
                  Some $ contract/expect-string |event.target.value value
                  , None
          :examples $ [] $ quote (event-target-value event)
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn EventHost
            -> $ Option String
            :features :js-ffi
        'expect-host-kind $ %{} 'CodeEntry
          :doc "|Validate that an opaque host value is an object of the given DOM host kind (see host-kind?) and return it as JsObject; otherwise raise a JS FFI contract violation naming the label. Adapters use it before coercing to an external trait."
          :code $ quote $ defn expect-host-kind (label kind value)
            let
                host $ contract/expect-object label value
              if (host-kind? kind host) host $ raise $ str "|JS FFI contract violation: " label "| expected " kind "| host, got another object"
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn String String T (-> JsObject) (:generics T) (:features :js-ffi)
        'file-host $ %{} 'CodeEntry
          :doc "|Validate an opaque host value against FileHost (BlobHost members plus name and lastModified) and retain its object identity."
          :code $ quote $ defn file-host (value) (js-cast value FileHost)
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn T (-> FileHost) (:generics T) (:features :js-ffi)
        'file-list->list $ %{} 'CodeEntry
          :doc "|Copy a FileListHost into a checked List<FileHost> by iterating 0..length; rejects invalid lengths or missing/non-File items within length instead of faking a List on unknown host values."
          :code $ quote $ defn file-list->list (files)
            let
                total $ contract/expect-number |file-list.length $ js/Reflect.get files |length
              if
                or (< total 0)
                  not= total $ floor total
                raise $ str "|file-list.length expected a non-negative integer, got " total
                loop
                    idx 0
                    acc $ []
                  if (< idx total)
                    match (file-list-at files idx)
                      (:some item)
                        recur (+ idx 1) (conj acc item)
                      (:none)
                        raise $ str "|file-list.item(" idx "|) returned nullish within length " total
                    , acc
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn FileListHost
            -> $ List FileHost
            :features :js-ffi
        'file-list-at $ %{} 'CodeEntry
          :doc "|Return the indexed FileHost from a FileListHost as Option, validating each present item against FileHost."
          :code $ quote $ defn file-list-at (files idx)
            match
              js-nullish->option $ files .item idx
              (:some raw)
                Some $ js-cast raw FileHost
              (:none) None
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn FileListHost Number
            -> $ Option FileHost
            :features :js-ffi
        'file-list-host $ %{} 'CodeEntry
          :doc "|Validate an opaque host value against FileListHost (length and item) and retain its object identity."
          :code $ quote $ defn file-list-host (value) (js-cast value FileListHost)
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn T (-> FileListHost) (:generics T) (:features :js-ffi)
        'font-face-create $ %{} 'CodeEntry
          :doc "|Construct a native browser FontFace from family, CSS source string (such as url(...) or local(...)), and optional FontFaceDescriptors. Preserves native constructor errors."
          :code $ quote $ defn font-face-create (family source descriptors)
            match descriptors
              (:some desc)
                js-cast
                  calcit.js/new js/FontFace family source $ font-face-descriptors->js desc
                  , FontFaceHost
              (:none)
                js-cast (calcit.js/new js/FontFace family source) FontFaceHost
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn String String (Option FontFaceDescriptors) (-> FontFaceHost) (:features :js-ffi)
        'font-face-descriptors->js $ %{} 'CodeEntry
          :doc "|Convert FontFaceDescriptors into a plain JavaScript descriptors object containing only fields explicitly set to Some."
          :code $ quote $ defn font-face-descriptors->js (descriptors) (to-js-dict descriptors)
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn FontFaceDescriptors (-> JsObject) (:features :js-ffi)
        'font-face-host $ %{} 'CodeEntry
          :doc "|Validate an opaque host value against FontFaceHost and preserve its host object identity."
          :code $ quote $ defn font-face-host (value) (js-cast value FontFaceHost)
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn T (-> FontFaceHost) (:generics T) (:features :js-ffi)
        'font-face-load! $ %{} 'CodeEntry
          :doc "|Await FontFace.load once and return Result<FontFaceHost, JsError>, preserving the loaded FontFace identity on success and normalizing rejection into JsError without swallowing failures."
          :code $ quote $ defn font-face-load! (face)
            fn-type $ Fn FontFaceHost
              -> $ Result FontFaceHost shared/JsError
              :features :js-ffi
              :async
            match
              try-js $ js-cast
                calcit.js/js-await $ face .load
                , FontFaceHost
              (:ok loaded) (Result :ok loaded)
              (:err message)
                Result :err $ shared/normalize-error message
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn FontFaceHost
            -> $ Result FontFaceHost shared/JsError
            :features :js-ffi
        'font-face-set-add! $ %{} 'CodeEntry
          :doc "|Add a FontFaceHost to a FontFaceSetHost and return the same FontFaceSetHost."
          :code $ quote $ defn font-face-set-add! (font-set face)
            js-cast (font-set .add! face) FontFaceSetHost
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn FontFaceSetHost FontFaceHost (-> FontFaceSetHost) (:features :js-ffi)
        'font-face-set-check? $ %{} 'CodeEntry
          :doc "|Check whether all fonts matching the CSS font shorthand (and optional sample text) are loaded in the FontFaceSetHost."
          :code $ quote $ defn font-face-set-check? (font-set font text)
            contract/expect-bool |fontFaceSet.check $ match text
              (:some sample) (font-set .check-text? font sample)
              (:none) (font-set .check? font)
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn FontFaceSetHost String (Option String) (-> Bool) (:features :js-ffi)
        'font-face-set-delete! $ %{} 'CodeEntry
          :doc "|Remove a FontFaceHost from a FontFaceSetHost and return true if it was present and removed."
          :code $ quote $ defn font-face-set-delete! (font-set face)
            contract/expect-bool |fontFaceSet.delete $ font-set .delete! face
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn FontFaceSetHost FontFaceHost (-> Bool) (:features :js-ffi)
        'font-face-set-has? $ %{} 'CodeEntry
          :doc "|Return whether a FontFaceSetHost currently contains the given FontFaceHost."
          :code $ quote $ defn font-face-set-has? (font-set face)
            contract/expect-bool |fontFaceSet.has $ font-set .has? face
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn FontFaceSetHost FontFaceHost (-> Bool) (:features :js-ffi)
        'font-face-set-host $ %{} 'CodeEntry
          :doc "|Validate an opaque host value against FontFaceSetHost and preserve its host object identity."
          :code $ quote $ defn font-face-set-host (value) (js-cast value FontFaceSetHost)
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn T (-> FontFaceSetHost) (:generics T) (:features :js-ffi)
        'font-face-set-load! $ %{} 'CodeEntry
          :doc "|Await FontFaceSet.load(font, text?) and return Result<List<FontFaceHost>, JsError>, validating the returned Array and each FontFaceHost element."
          :code $ quote $ defn font-face-set-load! (font-set font text)
            fn-type $ Fn FontFaceSetHost String (Option String)
              -> $ Result (List FontFaceHost) shared/JsError
              :features :js-ffi
              :async
            match
              try-js $ let
                  raw-promise $ match text
                    (:some sample) (font-set .load-text font sample)
                    (:none) (font-set .load font)
                  loaded $ contract/expect-object |fontFaceSet.load $ calcit.js/js-await raw-promise
                if
                  contract/expect-bool |Array.isArray $ js/Array.isArray loaded
                  let
                      total $ contract/expect-number |fontFaceSet.load.length $ js/Reflect.get loaded |length
                    if
                      or (< total 0)
                        not= total $ floor total
                      raise $ str "|JS FFI contract violation: fontFaceSet.load.length expected a non-negative integer, got " total
                      map (range total)
                        fn (idx)
                          js-cast (js/Reflect.get loaded idx) FontFaceHost
                  raise "|JS FFI contract violation: fontFaceSet.load expected Array, got another value"
              (:ok faces) (Result :ok faces)
              (:err message)
                Result :err $ shared/normalize-error message
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn FontFaceSetHost String (Option String)
            -> $ Result (List FontFaceHost) shared/JsError
            :features :js-ffi
        'font-face-set-ready! $ %{} 'CodeEntry
          :doc "|Await FontFaceSet.ready once and return Result<FontFaceSetHost, JsError>, preserving the FontFaceSet identity on resolution."
          :code $ quote $ defn font-face-set-ready! (font-set)
            fn-type $ Fn FontFaceSetHost
              -> $ Result FontFaceSetHost shared/JsError
              :features :js-ffi
              :async
            match
              try-js $ js-cast
                calcit.js/js-await $ font-set :ready
                , FontFaceSetHost
              (:ok ready-set) (Result :ok ready-set)
              (:err message)
                Result :err $ shared/normalize-error message
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn FontFaceSetHost
            -> $ Result FontFaceSetHost shared/JsError
            :features :js-ffi
        'font-face-status $ %{} 'CodeEntry
          :doc "|Read and decode FontFace.status into FontFaceStatus."
          :code $ quote $ defn font-face-status (face)
            decode-font-face-status $ contract/expect-string |fontFace.status $ face :status
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn FontFaceHost (-> FontFaceStatus) (:features :js-ffi)
        'form-data-append! $ %{} 'CodeEntry
          :doc "|Append one String field to a FormData capability."
          :code $ quote $ defn form-data-append! (form name value) (form .append! name value) &unit
          :schema $ quote $ Fn FormDataHost String String (-> Unit) (:features :js-ffi)
        'form-data-append-blob! $ %{} 'CodeEntry
          :doc "|Append a BlobHost field to FormDataHost with an optional filename; None calls the 2-argument native append without passing undefined."
          :code $ quote $ defn form-data-append-blob! (form name value filename)
            match filename
              (:some file-name) (form .append-blob-named! name value file-name)
              (:none) (form .append-blob! name value)
            , &unit
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn FormDataHost String BlobHost (Option String) (-> Unit) (:features :js-ffi)
        'form-data-append-file! $ %{} 'CodeEntry
          :doc "|Append a FileHost field to FormDataHost with an optional override filename; None preserves the File own name via the 2-argument native append."
          :code $ quote $ defn form-data-append-file! (form name value filename)
            match filename
              (:some file-name) (form .append-file-named! name value file-name)
              (:none) (form .append-file! name value)
            , &unit
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn FormDataHost String FileHost (Option String) (-> Unit) (:features :js-ffi)
        'form-data-create $ %{} 'CodeEntry
          :doc "|Create an empty FormData capability for multipart request bodies."
          :code $ quote $ defn form-data-create ()
            js-cast (calcit.js/new js/FormData) FormDataHost
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn (-> FormDataHost) (:features :js-ffi)
        'history-push-state! $ %{} 'CodeEntry
          :doc "|Push a history entry through history.pushState without reloading the document."
          :code $ quote $ defn history-push-state! (url) (js/history.pushState 0 | url) &unit
          :schema $ quote $ Fn String (-> Unit) (:features :js-ffi)
        'history-replace-state! $ %{} 'CodeEntry
          :doc "|Replace the current history entry through history.replaceState without reloading the document."
          :code $ quote $ defn history-replace-state! (url) (js/history.replaceState 0 | url) &unit
          :schema $ quote $ Fn String (-> Unit) (:features :js-ffi)
        'host-kind? $ %{} 'CodeEntry
          :doc "|Return whether an opaque host value has the stable shape of a DOM host kind: element, event, keyboard-event, mouse-event, pointer-event, or selectable (input or textarea). The check reads documented properties instead of instanceof, so values from other frames are recognized and plain Calcit data is rejected. Example: (host-kind? |element js/document.body) => true"
          :code $ quote $ defn host-kind? (kind value)
            and (not= kind |) (js-present? value)
              = |object $ js/typeof value
          :ffi $ {} (:backend :js) (:target :browser)
            :js $ {} $ :file |js-ffi-assets/host-kind.js
          :schema $ quote $ Fn String (JsNullish JsObject) (-> Bool) (:features :js-ffi)
        'image-create $ %{} 'CodeEntry
          :doc "|Create an empty HTMLImageElement host capability."
          :code $ quote $ defn image-create ()
            js-cast (calcit.js/new js/Image) ImageHost
          :schema $ quote $ Fn (-> ImageHost) (:features :js-ffi)
        'image-decode! $ %{} 'CodeEntry
          :doc "|Await image.decode once so the natural size is available, or normalize a JsError."
          :code $ quote $ defn image-decode! (image)
            fn-type $ Fn ImageHost
              -> $ Result Unit shared/JsError
              :features :js-ffi
              :async
            match
              try-js $ do
                calcit.js/js-await $ image .decode
                , &unit
              (:ok _) (Result :ok &unit)
              (:err message)
                Result :err $ shared/normalize-error message
          :schema $ quote $ Fn ImageHost
            -> $ Result Unit shared/JsError
            :features :js-ffi
        'image-natural-height $ %{} 'CodeEntry
          :doc "|Return image.naturalHeight after the image has decoded."
          :code $ quote $ defn image-natural-height (image)
            identity $ image :natural-height
          :schema $ quote $ Fn ImageHost (-> Number) (:features :js-ffi)
        'image-natural-width $ %{} 'CodeEntry
          :doc "|Return image.naturalWidth after the image has decoded."
          :code $ quote $ defn image-natural-width (image)
            identity $ image :natural-width
          :schema $ quote $ Fn ImageHost (-> Number) (:features :js-ffi)
        'image-src! $ %{} 'CodeEntry (:doc "|Set the image source URL.")
          :code $ quote $ defn image-src! (image src)
            calcit.js/set! (.-src image) src
            , &unit
          :schema $ quote $ Fn ImageHost String (-> Unit) (:features :js-ffi)
        'keyboard-event-host $ %{} 'CodeEntry
          :doc "|Validate an opaque host value as an object and expose keyboard-event fields."
          :code $ quote $ defn keyboard-event-host (value)
            unsafe-coerce (expect-host-kind |DOM.keyboard-event-host |keyboard-event value) 'js-ffi.browser/KeyboardEventHost
          :schema $ quote $ Fn T (-> KeyboardEventHost) (:generics T) (:features :js-ffi)
        'keyboard-event-key $ %{} 'CodeEntry
          :doc "|Read KeyboardEvent.key through the typed host capability."
          :code $ quote $ defn keyboard-event-key (event)
            let
                key $ event :key
              , key
          :schema $ quote $ Fn KeyboardEventHost (-> String) (:features :js-ffi)
        'local-storage-available? $ %{} 'CodeEntry
          :doc "|Return whether localStorage is available. Browsers may deny storage in privacy or sandboxed modes, where merely reading window.localStorage throws a SecurityError; that case returns false instead of throwing, so callers can branch on this Boolean. Example: (local-storage-available?) => true"
          :code $ quote $ defn local-storage-available? ()
            match
              try-js $ calcit.js/exists? js/localStorage
              (:ok available?) available?
              (:err _) false
          :examples $ [] $ quote "(local-storage-available?)"
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn (-> Bool) (:features :js-ffi)
        'location-host $ %{} 'CodeEntry
          :doc "|Return the typed LocationHost capability for browser navigation fields and effects."
          :code $ quote $ defn location-host () (js-cast js/location LocationHost)
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn (-> LocationHost) (:features :js-ffi)
        'location-href $ %{} 'CodeEntry
          :doc "|Read location.href through the typed LocationHost contract."
          :code $ quote $ defn location-href () (str js/location.href)
          :examples $ [] $ quote (location-href)
          :schema $ quote $ Fn (-> String) (:features :js-ffi)
        'location-replace! $ %{} 'CodeEntry
          :doc "|Replace the current history entry with the given URL through LocationHost.replace."
          :code $ quote $ defn location-replace! (url)
            let
                host $ location-host
              host .replace! url
              , &unit
          :schema $ quote $ Fn String (-> Unit) (:features :js-ffi)
        'location-snapshot $ %{} 'CodeEntry
          :doc "|Read the stable Location URL fields once and return a typed LocationSnapshot."
          :code $ quote $ defn location-snapshot ()
            let
                host $ location-host
              &%{} LocationSnapshot :href (host :href) :origin (host :origin) :protocol (host :protocol) :host (host :host) :hostname (host :hostname) :port (host :port) :pathname (host :pathname) :search (host :search) :hash $ host :hash
          :schema $ quote $ Fn (-> LocationSnapshot) (:features :js-ffi)
        'media-matches? $ %{} 'CodeEntry
          :doc "|Return window.matchMedia(query).matches as Bool; false when window or matchMedia is unavailable or yields no list, while a non-Bool matches value raises a contract violation."
          :code $ quote $ defn media-matches? (query)
            if
              match
                try-js $ = |function $ js/typeof js/window.matchMedia
                (:ok ok?) ok?
                (:err _) false
              let
                  result $ js/window.matchMedia query
                if
                  and
                    = |object $ js/typeof result
                    not= "|[object Null]" $ contract/expect-string |Object.prototype.toString $ js/Reflect.apply js/Object.prototype.toString result (js/Array.of)
                  contract/expect-bool |matchMedia.matches $ js/Reflect.get result |matches
                  , false
              , false
          :examples $ [] $ quote (media-matches? "|(prefers-color-scheme: dark)")
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn String (-> Bool) (:features :js-ffi)
        'mouse-event-from-event $ %{} 'CodeEntry
          :doc "|Create a MouseEvent that preserves the source Event type and compatible initialization fields."
          :code $ quote $ defn mouse-event-from-event (event)
            js-cast
              calcit.js/new js/MouseEvent (event :event-type) event
              quote js-ffi.browser/EventHost
          :schema $ quote $ Fn EventHost (-> EventHost) (:features :js-ffi)
        'mouse-event-host $ %{} 'CodeEntry
          :doc "|Validate an opaque host value as a MouseEvent capability."
          :code $ quote $ defn mouse-event-host (value)
            unsafe-coerce (expect-host-kind |MouseEvent.host |mouse-event value) (quote js-ffi.browser/MouseEventHost)
          :schema $ quote $ Fn T (-> MouseEventHost) (:generics T) (:features :js-ffi)
        'notification-request-permission! $ %{} 'CodeEntry
          :doc "|Await Notification.requestPermission once and normalize the String permission or JsError."
          :code $ quote $ defn notification-request-permission! ()
            fn-type $ Fn
              -> $ Result String shared/JsError
              :features :js-ffi
              :async
            match
              try-js $ contract/expect-string |Notification.requestPermission $ calcit.js/js-await (js/Notification.requestPermission)
              (:ok permission) (Result :ok permission)
              (:err message)
                Result :err $ shared/normalize-error message
          :schema $ quote $ Fn
            -> $ Result String shared/JsError
            :features :js-ffi
        'object-url-create $ %{} 'CodeEntry
          :doc "|Create an object URL for a Blob after a runtime String check."
          :code $ quote $ defn object-url-create (blob)
            contract/expect-string |URL.createObjectURL $ js/URL.createObjectURL blob
          :schema $ quote $ Fn BlobHost (-> String) (:features :js-ffi)
        'object-url-revoke! $ %{} 'CodeEntry
          :doc "|Revoke an object URL created by object-url-create."
          :code $ quote $ defn object-url-revoke! (url) (js/URL.revokeObjectURL url) &unit
          :schema $ quote $ Fn String (-> Unit) (:features :js-ffi)
        'pointer-capture-element-host $ %{} 'CodeEntry
          :doc "|受检转换元素capture/getBoundingClientRect能力，检查最小方法形状，不安装监听或维护路由状态。"
          :code $ quote $ defn pointer-capture-element-host (value) (js-cast value 'PointerCaptureElementHost)
          :schema $ quote $ Fn T (-> PointerCaptureElementHost) (:generics T) (:features :js-ffi)
        'pointer-event-host $ %{} 'CodeEntry
          :doc "|Validate an opaque host value as a PointerEvent capability (layerX/layerY)."
          :code $ quote $ defn pointer-event-host (value)
            unsafe-coerce (expect-host-kind |PointerEvent.host |pointer-event value) (quote js-ffi.browser/PointerEventHost)
          :schema $ quote $ Fn T (-> PointerEventHost) (:generics T) (:features :js-ffi)
        'pointer-input-event-host $ %{} 'CodeEntry
          :doc "|受检转换原生PointerEvent的client输入能力，检查成员存在/方法可调用并保持对象身份；不是字段值域的深层解码。"
          :code $ quote $ defn pointer-input-event-host (value) (js-cast value 'PointerInputEventHost)
          :schema $ quote $ Fn T (-> PointerInputEventHost) (:generics T) (:features :js-ffi)
        'probe $ %{} 'CodeEntry
          :doc "|Run the browser capability smoke probe and return typed BrowserProbe data."
          :code $ quote $ defn probe ()
            &%{} BrowserProbe :runtime (runtime) :document? (document-available?) :storage (storage-roundtrip!) :viewport $ viewport
          :examples $ [] $ quote (probe)
          :schema $ quote $ Fn (-> BrowserProbe)
        'prompt! $ %{} 'CodeEntry
          :doc "|Show a blocking browser prompt and return the entered text as Option<String>; cancellation yields none."
          :code $ quote $ defn prompt! (message)
            let
                raw $ js/prompt message
              if (js-nullish? raw) None $ Some $ contract/expect-string |prompt raw
          :schema $ quote $ Fn String
            -> $ Option String
            :features :js-ffi
        'query-selector $ %{} 'CodeEntry
          :doc "|Query document for a selector and normalize a missing element into Option<DomElementHost>."
          :code $ quote $ defn query-selector (selector)
            let
                host-document $ document-host
              js-nullish->option $ host-document .query-selector selector
          :examples $ []
            quote $ query-selector |.app
            quote $
              query-selector |#main
              , .some?
          :schema $ quote $ Fn String
            -> $ Option DomElementHost
            :features :js-ffi
        'random $ %{} 'CodeEntry
          :doc "|Return a browser-compatible random number in the range 0 inclusive to 1 exclusive. The concrete return type is Number. Example: (random) => 0.42"
          :code $ quote $ defn random ()
            js-ffi.contract/expect-number |Math.random $ js/Math.random
          :examples $ [] $ quote "(random)"
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn (-> Number) (:features :js-ffi)
        'remove-event-listener! $ %{} 'CodeEntry
          :doc "|Remove a previously registered typed browser window listener."
          :code $ quote $ defn remove-event-listener! (event-name callback)
            let
                host-window $ window-host
              host-window .remove-event-listener! event-name callback
              , &unit
          :schema $ quote $ Fn String
            Fn EventHost (-> Unit) (:features :io :js-ffi :state)
            -> Unit
            :features :js-ffi
        'remove-event-listener-with-options! $ %{} 'CodeEntry
          :doc "|Remove a previously registered browser window event listener with matching EventListenerOptions (capture flag)."
          :code $ quote $ defn remove-event-listener-with-options! (event-name callback options)
            let
                host-window $ window-host
              host-window .remove-event-listener-with-options! event-name callback $ event-listener-options->js options
              , &unit
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn String
            Fn EventHost (-> Unit) (:features :io :js-ffi :state)
            , EventListenerOptions (-> Unit) (:features :js-ffi)
        'request-animation-frame! $ %{} 'CodeEntry
          :doc "|Schedule a frame callback receiving a timestamp; returns a cancellable numeric handle."
          :code $ quote $ defn request-animation-frame! (callback)
            contract/expect-number |requestAnimationFrame $ js/requestAnimationFrame callback
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn
            Fn Number (-> Unit) (:features :io :js-ffi :state)
            -> Number
            :features :js-ffi
        'runtime $ %{} 'CodeEntry
          :doc "|Return the normalized Runtime browser enum variant."
          :code $ quote $ defn runtime () (shared/Runtime :browser)
          :examples $ [] $ quote (runtime)
          :schema $ quote $ Fn (-> shared/Runtime)
        'runtime-name $ %{} 'CodeEntry
          :doc "|Return the literal runtime identifier |browser. This is useful for environment contracts and keeps callers independent from host-specific globals. Example: (runtime-name) => |browser"
          :code $ quote $ defn runtime-name () |browser
          :examples $ [] $ quote "(runtime-name)"
          :schema $ quote $ Fn (-> String)
        'screen-height $ %{} 'CodeEntry
          :doc "|Read screen.height after a runtime Number check."
          :code $ quote $ defn screen-height () (contract/expect-number |screen.height js/window.screen.height)
          :schema $ quote $ Fn (-> Number) (:features :js-ffi)
        'screen-width $ %{} 'CodeEntry (:doc "|Read screen.width after a runtime Number check.")
          :code $ quote $ defn screen-width () (contract/expect-number |screen.width js/window.screen.width)
          :schema $ quote $ Fn (-> Number) (:features :js-ffi)
        'selectable-element-host $ %{} 'CodeEntry
          :doc "|Validate an opaque host value as an object and expose the selectable input or textarea capability."
          :code $ quote $ defn selectable-element-host (value)
            unsafe-coerce (expect-host-kind |DOM.selectable-element-host |selectable value) 'js-ffi.browser/DomSelectableHost
          :schema $ quote $ Fn T (-> DomSelectableHost) (:generics T) (:features :js-ffi)
        'session-storage-get $ %{} 'CodeEntry
          :doc "|Read one sessionStorage key as Option<String>. A missing key, unavailable storage and a host exception while reading all become none, while a non-String host value raises a contract violation."
          :code $ quote $ defn session-storage-get (key)
            match
              try-js $ if (calcit.js/exists? js/sessionStorage)
                js-value:from $ js/sessionStorage.getItem key
                js-value:from js/undefined
              (:ok raw)
                if (js-value:nullish? raw) None $ Some $ contract/expect-string |sessionStorage.getItem raw
              (:err _) None
          :examples $ [] $ quote (session-storage-get |draft)
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn String
            -> $ Option String
            :features :js-ffi
        'session-storage-set! $ %{} 'CodeEntry
          :doc "|Write a String key/value pair to sessionStorage and return Unit. Unavailable storage is skipped; a full storage quota still raises the host QuotaExceededError."
          :code $ quote $ defn session-storage-set! (key value)
            when
              match
                try-js $ calcit.js/exists? js/sessionStorage
                (:ok ok?) ok?
                (:err _) false
              js/sessionStorage.setItem key value
            , &unit
          :examples $ [] $ quote (session-storage-set! |draft |text)
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn String String (-> Unit) (:features :js-ffi)
        'set-before-unload! $ %{} 'CodeEntry (:doc "|Install a typed browser beforeunload callback.")
          :code $ quote $ defn set-before-unload! (callback)
            let
                host-window $ window-host
              calcit.js/set! (.-onbeforeunload host-window) callback
              , &unit
          :schema $ quote $ Fn
            Fn EventHost (-> Unit) (:features :io :js-ffi :state)
            -> Unit
            :features :js-ffi
        'set-interval! $ %{} 'CodeEntry
          :doc "|Schedule a repeated browser callback and return the numeric timer identifier. The callback receives no arguments and returns Unit."
          :code $ quote $ defn set-interval! (callback delay)
            contract/expect-number |setInterval $ js/Number $ js/setInterval callback delay
          :examples $ [] $ quote
            set-interval!
              fn () $ console-log! |heartbeat
              , 60000
          :schema $ quote $ Fn
            Fn (-> Unit) (:features :io :state)
            , Number (-> Number) (:features :js-ffi)
        'set-timeout! $ %{} 'CodeEntry
          :doc "|Schedule a Unit callback and return the browser numeric timer id. Node timer handles intentionally use a separate contract."
          :code $ quote $ defn set-timeout! (callback delay)
            contract/expect-number |setTimeout $ js/Number $ js/setTimeout callback delay
          :examples $ [] $ quote
            set-timeout!
              fn () nil
              , 10
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn
            Fn (-> Unit) (:features :io :js-ffi :state)
            , Number (-> Number) (:features :js-ffi)
        'speech-synthesis-cancel! $ %{} 'CodeEntry
          :doc "|Cancel all pending browser speech synthesis utterances."
          :code $ quote $ defn speech-synthesis-cancel! () (js/speechSynthesis.cancel) &unit
          :schema $ quote $ Fn (-> Unit) (:features :js-ffi)
        'speech-synthesis-speak! $ %{} 'CodeEntry
          :doc "|Speak one String through the browser SpeechSynthesis API."
          :code $ quote $ defn speech-synthesis-speak! (text)
            js/speechSynthesis.speak $ calcit.js/new js/SpeechSynthesisUtterance text
            , &unit
          :schema $ quote $ Fn String (-> Unit) (:features :js-ffi)
        'storage-get $ %{} 'CodeEntry
          :doc "|Read one localStorage key as Option<String>. A missing key, a JavaScript nullish value, unavailable storage (server-side rendering, sandboxed or privacy-restricted pages) and a host exception while reading all become none."
          :code $ quote $ defn storage-get (key)
            if (local-storage-available?)
              match
                try-js $ let
                    storage $ window-local-storage
                  js-nullish->option $ storage .get-item key
                (:ok value) value
                (:err _) None
              , None
          :examples $ [] $ quote (storage-get |theme)
          :schema $ quote $ Fn String
            -> $ Option String
            :features :js-ffi
        'storage-get-or $ %{} 'CodeEntry
          :doc "|Read localStorage as Option<String> internally and return the supplied fallback for a missing key."
          :code $ quote $ defn storage-get-or (key fallback)
            (storage-get key) .unwrap-or fallback
          :examples $ [] $ quote (storage-get-or |theme |light)
          :schema $ quote $ Fn String String (-> String)
        'storage-remove! $ %{} 'CodeEntry
          :doc "|Remove a localStorage key through StorageHost and return Unit."
          :code $ quote $ defn storage-remove! (key)
            when (local-storage-available?)
              let
                  storage $ window-local-storage
                storage .remove-item! key
            , &unit
          :examples $ [] $ quote (storage-remove! |js-ffi-smoke)
          :schema $ quote $ Fn String (-> Unit) (:features :js-ffi)
        'storage-roundtrip! $ %{} 'CodeEntry
          :doc "|Exercise localStorage with a deterministic String result for smoke tests. It writes |ok, reads it back, and returns |unavailable when storage is missing. Example: (storage-roundtrip!) => |ok"
          :code $ quote $ defn storage-roundtrip! ()
            if (local-storage-available?)
              do (storage-set! |js-ffi-smoke |ok) (storage-get-or |js-ffi-smoke |unavailable)
              , |unavailable
          :examples $ [] $ quote "(storage-roundtrip!)"
          :schema $ quote $ Fn (-> String) (:features :js-ffi)
        'storage-set! $ %{} 'CodeEntry
          :doc "|Write a String key/value pair through StorageHost and normalize the host return to Unit. Unavailable storage is skipped; a full storage quota still raises the host QuotaExceededError."
          :code $ quote $ defn storage-set! (key value)
            when (local-storage-available?)
              let
                  storage $ window-local-storage
                storage .set-item! key value
            , &unit
          :examples $ [] $ quote (storage-set! |theme |dark)
          :schema $ quote $ Fn String String (-> Unit) (:features :js-ffi)
        'text-selection $ %{} 'CodeEntry (:doc "|读取可空选区和文本 UTF-16 长度；字段类型无效时报告宿主合同错误。")
          :code $ quote $ defn text-selection (host)
            let
                text $ contract/expect-string |text-selection.value $ js/Reflect.get host |value
                start $ match
                  js-nullish->option $ js/Reflect.get host |selectionStart
                  (:some v)
                    Some $ contract/expect-number |text-selection.selectionStart v
                  (:none) None
                end $ match
                  js-nullish->option $ js/Reflect.get host |selectionEnd
                  (:some v)
                    Some $ contract/expect-number |text-selection.selectionEnd v
                  (:none) None
                length $ contract/expect-number |text-selection.length $ js/Reflect.get (js/Object text) |length
              TextSelection :start start :end end :text-length length
          :schema $ quote $ Fn TextSelectionHost (-> TextSelection) (:features :js-ffi)
        'text-selection-host $ %{} 'CodeEntry
          :doc "|受检确认文本控件包含 value 和 selectionStart/End 字段，保留宿主对象身份。"
          :code $ quote $ defn text-selection-host (value) (js-cast value 'TextSelectionHost)
          :schema $ quote $ Fn T (-> TextSelectionHost) (:generics T) (:features :js-ffi)
        'user-agent $ %{} 'CodeEntry
          :doc "|Read navigator.userAgent after a runtime String check."
          :code $ quote $ defn user-agent () (contract/expect-string |navigator.userAgent js/window.navigator.userAgent)
          :schema $ quote $ Fn (-> String) (:features :js-ffi)
        'viewport $ %{} 'CodeEntry
          :doc "|Read Window viewport fields once and return normalized Viewport data."
          :code $ quote $ defn viewport ()
            let
                host-window $ window-host
              &%{} Viewport :width (host-window :inner-width) :height (host-window :inner-height) :device-pixel-ratio $ host-window :device-pixel-ratio
          :examples $ [] $ quote (viewport)
          :schema $ quote $ Fn (-> Viewport) (:features :js-ffi)
        'viewport-height $ %{} 'CodeEntry
          :doc "|Return the height field from normalized Viewport data."
          :code $ quote $ defn viewport-height ()
            :height $ viewport
          :examples $ [] $ quote (viewport-height)
          :schema $ quote $ Fn (-> Number)
        'viewport-width $ %{} 'CodeEntry
          :doc "|Return the width field from normalized Viewport data."
          :code $ quote $ defn viewport-width ()
            :width $ viewport
          :examples $ [] $ quote (viewport-width)
          :schema $ quote $ Fn (-> Number)
        'visibility-state $ %{} 'CodeEntry
          :doc "|Read and decode document.visibilityState through the typed DocumentHost contract."
          :code $ quote $ defn visibility-state ()
            let
                host-document $ document-host
              decode-visibility-state $ host-document :visibility-state
          :examples $ [] $ quote (visibility-state)
          :schema $ quote $ Fn (-> VisibilityState) (:features :js-ffi)
        'web-socket-close! $ %{} 'CodeEntry (:doc "|Close the socket.")
          :code $ quote $ defn web-socket-close! (socket) (socket .close!) &unit
          :schema $ quote $ Fn WebSocketHost (-> Unit) (:features :js-ffi)
        'web-socket-create $ %{} 'CodeEntry
          :doc "|Create a WebSocket connection to the given ws:// or wss:// URL."
          :code $ quote $ defn web-socket-create (url)
            js-cast (calcit.js/new js/WebSocket url) WebSocketHost
          :schema $ quote $ Fn String (-> WebSocketHost) (:features :js-ffi)
        'web-socket-on-close! $ %{} 'CodeEntry (:doc "|Install a typed close-event callback.")
          :code $ quote $ defn web-socket-on-close! (socket callback)
            calcit.js/set! (.-onclose socket) callback
            , &unit
          :schema $ quote $ Fn WebSocketHost
            Fn EventHost $ -> Unit
            -> Unit
            :features :js-ffi
        'web-socket-on-error! $ %{} 'CodeEntry (:doc "|Install a typed error-event callback.")
          :code $ quote $ defn web-socket-on-error! (socket callback)
            calcit.js/set! (.-onerror socket) callback
            , &unit
          :schema $ quote $ Fn WebSocketHost
            Fn EventHost $ -> Unit
            -> Unit
            :features :js-ffi
        'web-socket-on-message! $ %{} 'CodeEntry
          :doc "|Install a callback receiving each incoming message decoded as String."
          :code $ quote $ defn web-socket-on-message! (socket callback)
            calcit.js/set! (.-onmessage socket)
              fn (event)
                fn-type $ Fn EventHost (-> Unit) (:features :js-ffi)
                callback $ contract/expect-string |ws.message $ contract/object-field |ws.message event |data
            , &unit
          :schema $ quote $ Fn WebSocketHost
            Fn String $ -> Unit
            -> Unit
            :features :js-ffi
        'web-socket-on-open! $ %{} 'CodeEntry (:doc "|Install a typed open-event callback.")
          :code $ quote $ defn web-socket-on-open! (socket callback)
            calcit.js/set! (.-onopen socket) callback
            , &unit
          :schema $ quote $ Fn WebSocketHost
            Fn EventHost $ -> Unit
            -> Unit
            :features :js-ffi
        'web-socket-ready-state $ %{} 'CodeEntry
          :doc "|Return the numeric readyState: 0 connecting, 1 open, 2 closing, 3 closed."
          :code $ quote $ defn web-socket-ready-state (socket)
            identity $ socket :ready-state
          :schema $ quote $ Fn WebSocketHost (-> Number) (:features :js-ffi)
        'web-socket-send! $ %{} 'CodeEntry (:doc "|Send one String frame through the socket.")
          :code $ quote $ defn web-socket-send! (socket text) (socket .send! text) &unit
          :schema $ quote $ Fn WebSocketHost String (-> Unit) (:features :js-ffi)
        'window-host $ %{} 'CodeEntry
          :doc "|Return the typed WindowHost capability for the current browser window."
          :code $ quote $ defn window-host () (js-cast js/window WindowHost)
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn (-> WindowHost) (:features :js-ffi)
        'window-local-storage $ %{} 'CodeEntry
          :doc "|Return window.localStorage as the typed StorageHost capability."
          :code $ quote $ defn window-local-storage () (js-cast js/window.localStorage 'js-ffi.browser/StorageHost)
          :schema $ quote $ Fn (-> StorageHost) (:features :js-ffi)
        'window-open $ %{} 'CodeEntry
          :doc "|Open a browser window or tab through WindowHost and return the typed WindowHost as Option; popup blocking yields none."
          :code $ quote $ defn window-open (url)
            let
                host $ window-host
              js-nullish->option $ host .open url
          :schema $ quote $ Fn String
            -> $ Option WindowHost
            :features :js-ffi
      :ns $ %{} 'NsEntry
        :doc "|Typed browser JavaScript FFI with normalized Struct/Enum results and explicit external-object contracts for Window, Document, Location, Storage, DOM elements, and events."
        :code $ quote $ ns js-ffi.browser
          :require (js-ffi.shared :as shared) (js-ffi.contract :as contract)
    'js-ffi.browser-test $ %{} 'FileEntry
      :defs $ {}
        'cast-element-host $ %{} 'CodeEntry
          :code $ quote $ defn cast-element-host (value) (js-cast value 'js-ffi.browser/DomElementHost)
          :schema $ quote $ Fn JsObject (-> browser/DomElementHost) (:features :js-ffi)
        'main! $ %{} 'CodeEntry
          :doc "|Run the typed browser smoke probe and verify its Runtime enum."
          :code $ quote $ defn main! () cast-element-host
            let
                result $ browser/probe
                element $ browser/create-element |div
                on-resize $ fn (event)
                  fn-type $ Fn browser/EventHost $ -> Unit
                  , &unit
              assert-type result browser/BrowserProbe
              assert-type element browser/DomElementHost
              browser/add-event-listener! |resize on-resize
              browser/remove-event-listener! |resize on-resize
              browser/set-before-unload! $ fn (event) &unit
              shared/queue-microtask! $ fn () $ shared/console-log! |js-ffi-browser-microtask-passed
              shared/console-log! |js-ffi-browser-smoke
              if
                contract/valid-runtime? (shared/Runtime :browser) (:runtime result)
                shared/console-log! |js-ffi-browser-smoke-passed
                shared/console-error! |js-ffi-browser-smoke-failed
              , &unit
          :examples $ [] $ quote (main!)
          :schema $ quote $ Fn (-> Unit)
        'reload! $ %{} 'CodeEntry (:doc "|No-op browser reload hook returning Unit.")
          :code $ quote $ defn reload! () &unit
          :examples $ [] $ quote (reload!)
          :schema $ quote $ Fn (-> Unit)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns js-ffi.browser-test $ :require (js-ffi.browser :as browser) (js-ffi.contract :as contract) (js-ffi.shared :as shared) (js-ffi.webgpu :as webgpu)
    'js-ffi.canvas-batches $ %{} 'FileEntry
      :defs $ {}
        'CanvasAffine2D $ %{} 'CodeEntry (:doc "|Canvas2D 六系数仿射矩阵；传给原生 transform，单位和坐标系由调用方决定。")
          :code $ quote $ defstruct CanvasAffine2D (:a Number) (:b Number) (:c Number) (:d Number) (:e Number) (:f Number)
          :schema $ quote StructDef
        'CanvasContextHost $ %{} 'CodeEntry
          :doc "|浏览器 CanvasRenderingContext2D 的类型化原生能力：矩形、路径 fill/stroke、arc/bezier 曲线、仿射变换、裁剪、文字及图像绘制。图像方法接收 js-ffi.browser/ImageHost，公开三、五、九参数 drawImage 形式。fillStyle/strokeStyle 仅覆盖纯色 String；font、textAlign、textBaseline、direction 保留原生 String 值域，非法值按浏览器规则处理。measureText 仅暴露 TextMetrics 的 width。当前 path 不随 save/restore 恢复；调用方管理路径、合法值及异常时的状态恢复，不包含 Scene 或动画逻辑。 global-alpha对应可写原生globalAlpha；三个draw-surface方法接受CanvasSurfaceHost，仅扩展canvas来源子集，不声称全部CanvasImageSource。"
          :code $ quote $ deftrait CanvasContextHost (:fill-style 'String)
            .save! $ Fn js-ffi.canvas-batches/CanvasContextHost $ -> Unit
            .restore! $ Fn js-ffi.canvas-batches/CanvasContextHost $ -> Unit
            .fill-rect! $ Fn js-ffi.canvas-batches/CanvasContextHost Number Number Number Number $ -> Unit
            .set-transform! $ Fn js-ffi.canvas-batches/CanvasContextHost Number Number Number Number Number Number $ -> Unit
            .transform! $ Fn js-ffi.canvas-batches/CanvasContextHost Number Number Number Number Number Number $ -> Unit
            .begin-path! $ Fn js-ffi.canvas-batches/CanvasContextHost $ -> Unit
            .rect! $ Fn js-ffi.canvas-batches/CanvasContextHost Number Number Number Number $ -> Unit
            .clip! $ Fn js-ffi.canvas-batches/CanvasContextHost $ -> Unit
            .clear-rect! $ Fn js-ffi.canvas-batches/CanvasContextHost Number Number Number Number $ -> Unit
            :stroke-style 'String
            :line-width 'Number
            :line-cap 'String
            :line-join 'String
            :miter-limit 'Number
            .move-to! $ Fn js-ffi.canvas-batches/CanvasContextHost Number Number $ -> Unit
            .line-to! $ Fn js-ffi.canvas-batches/CanvasContextHost Number Number $ -> Unit
            .close-path! $ Fn js-ffi.canvas-batches/CanvasContextHost $ -> Unit
            .stroke! $ Fn js-ffi.canvas-batches/CanvasContextHost $ -> Unit
            .fill! $ Fn js-ffi.canvas-batches/CanvasContextHost $ -> Unit
            .arc! $ Fn js-ffi.canvas-batches/CanvasContextHost Number Number Number Number Number Bool $ -> Unit
            .bezier-curve-to! $ Fn js-ffi.canvas-batches/CanvasContextHost Number Number Number Number Number Number $ -> Unit
            :font 'String
            :text-align 'String
            :text-baseline 'String
            :direction 'String
            .fill-text! $ Fn js-ffi.canvas-batches/CanvasContextHost String Number Number $ -> Unit
            .measure-text $ Fn js-ffi.canvas-batches/CanvasContextHost String $ -> js-ffi.canvas-batches/CanvasTextMetricsHost
            .draw-image! $ Fn js-ffi.canvas-batches/CanvasContextHost js-ffi.browser/ImageHost Number Number Number Number Number Number Number Number $ -> Unit
            .draw-image-at! $ Fn js-ffi.canvas-batches/CanvasContextHost js-ffi.browser/ImageHost Number Number $ -> Unit
            .draw-image-sized! $ Fn js-ffi.canvas-batches/CanvasContextHost js-ffi.browser/ImageHost Number Number Number Number $ -> Unit
            :global-alpha 'Number
            .draw-surface-at! $ Fn js-ffi.canvas-batches/CanvasContextHost js-ffi.canvas-batches/CanvasSurfaceHost Number Number $ -> Unit
            .draw-surface-sized! $ Fn js-ffi.canvas-batches/CanvasContextHost js-ffi.canvas-batches/CanvasSurfaceHost Number Number Number Number $ -> Unit
            .draw-surface-crop! $ Fn js-ffi.canvas-batches/CanvasContextHost js-ffi.canvas-batches/CanvasSurfaceHost Number Number Number Number Number Number Number Number $ -> Unit
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
            :names $ {} (:arc! |arc) (:begin-path! |beginPath) (:bezier-curve-to! |bezierCurveTo) (:clear-rect! |clearRect) (:clip! |clip) (:close-path! |closePath) (:direction |direction) (:draw-image-at! |drawImage) (:draw-image-sized! |drawImage) (:draw-surface-at! |drawImage) (:draw-surface-crop! |drawImage) (:draw-surface-sized! |drawImage) (:fill! |fill) (:fill-rect! |fillRect) (:fill-style |fillStyle) (:fill-text! |fillText) (:font |font) (:global-alpha |globalAlpha) (:line-cap |lineCap) (:line-join |lineJoin) (:line-to! |lineTo) (:line-width |lineWidth) (:measure-text |measureText) (:miter-limit |miterLimit) (:move-to! |moveTo) (:rect! |rect) (:restore! |restore) (:save! |save) (:set-transform! |setTransform) (:stroke! |stroke) (:stroke-style |strokeStyle) (:text-align |textAlign) (:text-baseline |textBaseline) (:transform! |transform)
            :writable $ #{} :direction :fill-style :font :global-alpha :line-cap :line-join :line-width :miter-limit :stroke-style :text-align :text-baseline
          :schema $ quote Trait
        'CanvasRect $ %{} 'CodeEntry
          :doc "|Canvas2D 矩形的 x/y/width/height 基础数据，不绑定任何 Scene IR。"
          :code $ quote $ defstruct CanvasRect (:x Number) (:y Number) (:width Number) (:height Number)
          :schema $ quote StructDef
        'CanvasSurfaceHost $ %{} 'CodeEntry
          :doc "|原生 HTMLCanvasElement / OffscreenCanvas 的共同宽高与context能力；不含Scene或回退策略。get-context返回JsNullish<JsObject>，任意名称不承诺2D类型。"
          :code $ quote $ deftrait CanvasSurfaceHost (:width 'Number) (:height 'Number)
            .get-context $ Fn js-ffi.canvas-batches/CanvasSurfaceHost String $ -> (JsNullish JsObject)
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
            :names $ {} (:get-context |getContext) (:height |height) (:width |width)
            :writable $ #{} :height :width
          :schema $ quote Trait
        'CanvasTextInkMetricsHost $ %{} 'CodeEntry
          :doc "|原生 TextMetrics 的墨迹边界只读字段，继承旧 width 能力。距离相对调用方当前 textAlign/textBaseline，保留原生符号和 CSS px 单位；不计算 Scene 命中、不管理字体 ready、DPR 或排版缓存。旧 CanvasTextMetricsHost 仍只要求 width。"
          :code $ quote $ deftrait CanvasTextInkMetricsHost ('requires CanvasTextMetricsHost) (:actual-bounding-box-left 'Number) (:actual-bounding-box-right 'Number) (:actual-bounding-box-ascent 'Number) (:actual-bounding-box-descent 'Number)
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
            :names $ {} (:actual-bounding-box-ascent |actualBoundingBoxAscent) (:actual-bounding-box-descent |actualBoundingBoxDescent) (:actual-bounding-box-left |actualBoundingBoxLeft) (:actual-bounding-box-right |actualBoundingBoxRight)
          :schema $ quote Trait
        'CanvasTextMetricsHost $ %{} 'CodeEntry
          :doc "|浏览器原生 TextMetrics 的只读宽度投影；width 以 CSS 像素计。其余平台字段暂不纳入公共契约。"
          :code $ quote $ deftrait CanvasTextMetricsHost (:width 'Number)
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
            :names $ {} $ :width |width
          :schema $ quote Trait
        'clear-canvas! $ %{} 'CodeEntry (:doc "|在单位变换下清除给定实际像素区域，再恢复 Canvas 绘制状态；调用方传入像素宽高。")
          :code $ quote $ defn clear-canvas! (context pixel-width pixel-height)
            fn-type $ Fn CanvasContextHost Number Number (-> Unit) (:features :js-ffi)
            context .save!
            context .set-transform! 1 0 0 1 0 0
            context .clear-rect! 0 0 pixel-width pixel-height
            context .restore!
            , &unit
          :schema $ quote $ Fn CanvasContextHost Number Number (-> Unit) (:features :js-ffi)
        'dom-canvas-create $ %{} 'CodeEntry
          :doc "|创建未挂载的HTMLCanvasElement并设置像素宽高；复用类型化DOM入口，不包含动画或隔离策略。"
          :code $ quote $ defn dom-canvas-create (width height)
            let
                surface $ js-cast (js-ffi.browser/create-element |canvas) 'CanvasSurfaceHost
              calcit.js/set! (.-width surface) width
              calcit.js/set! (.-height surface) height
              , surface
          :schema $ quote $ Fn Number Number (-> CanvasSurfaceHost) (:features :js-ffi)
        'draw-image-at! $ %{} 'CodeEntry
          :doc "|按图像固有尺寸在 Canvas2D 的 (x,y) 绘制 ImageHost；图像须由调用方管理解码与加载。"
          :code $ quote $ defn draw-image-at! (context image x y) (context .draw-image-at! image x y)
          :schema $ quote $ Fn CanvasContextHost js-ffi.browser/ImageHost Number Number (-> Unit) (:features :js-ffi)
        'draw-image-crop! $ %{} 'CodeEntry
          :doc "|将解码后的 ImageHost 的来源矩形绘制到 CanvasContextHost 的目标矩形；宽高为 0 或图像未就绪时保留浏览器原生行为与异常。"
          :code $ quote $ defn draw-image-crop!
            context image sx sy sw sh dx dy dw dh
            context .draw-image! image sx sy sw sh dx dy dw dh
          :schema $ quote $ Fn CanvasContextHost js-ffi.browser/ImageHost Number Number Number Number Number Number Number Number (-> Unit) (:features :js-ffi)
        'draw-image-sized! $ %{} 'CodeEntry
          :doc "|将完整 ImageHost 缩放绘制到 Canvas2D 指定矩形；尺寸值域和异常遵循浏览器原生 drawImage。"
          :code $ quote $ defn draw-image-sized! (context image x y width height) (context .draw-image-sized! image x y width height)
          :schema $ quote $ Fn CanvasContextHost js-ffi.browser/ImageHost Number Number Number Number (-> Unit) (:features :js-ffi)
        'draw-surface-at! $ %{} 'CodeEntry
          :doc "|原生drawImage三参数形式，来源是CanvasSurfaceHost；不拓宽已有ImageHost接口，不管理状态或组透明度。"
          :code $ quote $ defn draw-surface-at! (context surface x y) (context .draw-surface-at! surface x y)
          :schema $ quote $ Fn CanvasContextHost CanvasSurfaceHost Number Number (-> Unit) (:features :js-ffi)
        'draw-surface-crop! $ %{} 'CodeEntry
          :doc "|原生drawImage九参数形式，裁剪CanvasSurfaceHost并绘制到目标矩形；不含Scene遍历或图层政策。"
          :code $ quote $ defn draw-surface-crop!
            context surface sx sy sw sh dx dy dw dh
            context .draw-surface-crop! surface sx sy sw sh dx dy dw dh
          :schema $ quote $ Fn CanvasContextHost CanvasSurfaceHost Number Number Number Number Number Number Number Number (-> Unit) (:features :js-ffi)
        'draw-surface-sized! $ %{} 'CodeEntry
          :doc "|原生drawImage五参数形式，缩放CanvasSurfaceHost到目标矩形；值域和异常保持浏览器语义。"
          :code $ quote $ defn draw-surface-sized! (context surface x y width height) (context .draw-surface-sized! surface x y width height)
          :schema $ quote $ Fn CanvasContextHost CanvasSurfaceHost Number Number Number Number (-> Unit) (:features :js-ffi)
        'fill-solid-rect! $ %{} 'CodeEntry (:doc "|通过 Calcit 类型化 Canvas2D 基础方法绘制一个纯色矩形，并恢复绘制状态。")
          :code $ quote $ defn fill-solid-rect! (context x y width height fill-style)
            fn-type $ Fn CanvasContextHost Number Number Number Number String (-> Unit) (:features :js-ffi)
            context .save!
            calcit.js/set! (.-fillStyle context) fill-style
            context .fill-rect! x y width height
            context .restore!
            , &unit
          :schema $ quote $ Fn CanvasContextHost Number Number Number Number String (-> Unit) (:features :js-ffi)
        'fill-transformed-clipped-rect! $ %{} 'CodeEntry
          :doc "|通用 Calcit 组合：在 save/restore 作用域内应用变换、矩形裁剪并绘制纯色矩形；当前路径不是 Canvas 保存状态的一部分，调用后路径会变更。"
          :code $ quote $ defn fill-transformed-clipped-rect! (context transform clip rect fill-style)
            fn-type $ Fn CanvasContextHost CanvasAffine2D CanvasRect CanvasRect String (-> Unit) (:features :js-ffi)
            context .save!
            context .transform! (:a transform) (:b transform) (:c transform) (:d transform) (:e transform) (:f transform)
            context .begin-path!
            context .rect! (:x clip) (:y clip) (:width clip) (:height clip)
            context .clip!
            calcit.js/set! (.-fillStyle context) fill-style
            context .fill-rect! (:x rect) (:y rect) (:width rect) (:height rect)
            context .restore!
            , &unit
          :schema $ quote $ Fn CanvasContextHost CanvasAffine2D CanvasRect CanvasRect String (-> Unit) (:features :js-ffi)
        'measure-text-ink $ %{} 'CodeEntry
          :doc "|在当前原生 Canvas2D 状态下调用 measureText，并以受检 js-cast 暴露 width 与四个实际墨迹边界；不改变字体、对齐、基线、变换、当前路径或像素，保留返回对象身份和原生异常。缺少边界能力明确失败，不用近似宽度补齐。"
          :code $ quote $ defn measure-text-ink (context text)
            js-cast (context .measure-text text) CanvasTextInkMetricsHost
          :schema $ quote $ Fn CanvasContextHost String (-> CanvasTextInkMetricsHost) (:features :js-ffi)
        'offscreen-canvas-create $ %{} 'CodeEntry
          :doc "|创建原生OffscreenCanvas；宽高转换、异常及支持边界保持平台语义，不自动回退DOM。"
          :code $ quote $ defn offscreen-canvas-create (width height)
            js-cast (calcit.js/new js/OffscreenCanvas width height) 'CanvasSurfaceHost
          :schema $ quote $ Fn Number Number (-> CanvasSurfaceHost) (:features :js-ffi)
        'surface-2d-context $ %{} 'CodeEntry
          :doc "|固定请求getContext(\"2d\")，将null转换为Option.none；成功结果以js-cast校验原生2D成员后返回Option.some。不伪造已绑定其他context的2D能力，宿主异常原样传播。"
          :code $ quote $ defn surface-2d-context (surface)
            match
              js-nullish->option $ surface .get-context |2d
              (:some value)
                Some $ js-cast value 'CanvasContextHost
              (:none) None
          :schema $ quote $ Fn CanvasSurfaceHost
            -> $ Option CanvasContextHost
            :features :js-ffi
      :ns $ %{} 'NsEntry
        :doc "|浏览器 Canvas2D 原生方法的 Calcit 类型化接口与基础组合；Quamolit 实例批量宿主循环已迁至 Quamolit，不再由本模块提供。"
        :code $ quote $ ns js-ffi.canvas-batches
          :require (js-ffi.contract :as contract) (js-ffi.typed-arrays :as typed-arrays)
    'js-ffi.contract $ %{} 'FileEntry
      :defs $ {}
        'expect-bool $ %{} 'CodeEntry
          :doc "|Decode an opaque JavaScript value as Bool after a runtime kind check. Null and undefined are reported as nullish; other mismatches raise a stable JS FFI contract violation."
          :code $ quote $ defn expect-bool (label value)
            match
              js-value:as-bool $ js-value:from value
              (:some result) result
              (:none)
                raise $ str "|JS FFI contract violation: " label "| expected Bool, got " $ if (js-nullish? value) |nullish (js/typeof value)
          :schema $ quote $ Fn String T (-> Bool) (:generics T) (:features :js-ffi)
        'expect-function $ %{} 'CodeEntry
          :doc "|Validate that an opaque JavaScript value is a non-null JavaScript function and return its opaque host identity. Use a small typed adapter for its call schema and receiver contract."
          :code $ quote $ defn expect-function (label value)
            let
                kind $ if (js-nullish? value) |nullish $ js/typeof value
              if (= |function kind) (unsafe-coerce value JsObject)
                raise $ str "|JS FFI contract violation: " label "| expected Function, got " kind
          :schema $ quote $ Fn String T (-> JsObject) (:generics T) (:features :js-ffi)
        'expect-number $ %{} 'CodeEntry
          :doc "|Decode an opaque JavaScript value as a finite Number via js-value:as-number. Null, undefined, NaN, infinities, and non-Number values raise a stable JS FFI contract violation."
          :code $ quote $ defn expect-number (label value)
            match
              js-value:as-number $ js-value:from value
              (:some result) result
              (:none)
                raise $ str "|JS FFI contract violation: " label "| expected Number, got " $ if (js-nullish? value) |nullish (js/typeof value)
          :schema $ quote $ Fn String T (-> Number) (:generics T) (:features :js-ffi)
        'expect-object $ %{} 'CodeEntry
          :doc "|Validate that an opaque JavaScript value is a non-null host object and return it as JsObject. Calcit-owned values (lists, maps, structs, enums, refs and other runtime data) are rejected even though JavaScript reports them as objects, so a Calcit value cannot be mistaken for a host capability. This proves only the shallow host kind; decode or check members before exposing concrete data."
          :code $ quote $ defn expect-object (label value)
            let
                wrapped $ js-value:from value
              if (js-value:nullish? wrapped)
                raise $ str "|JS FFI contract violation: " label "| expected Object, got nullish"
                match (js-value:as-object wrapped)
                  (:some obj) obj
                  (:none)
                    match (js-value:as-array wrapped)
                      (:some arr) arr
                      (:none)
                        match (js-value:as-buffer wrapped)
                          (:some _) (unsafe-coerce value JsObject)
                          (:none)
                            let
                                kind $ js/typeof value
                              if (= |object kind)
                                raise $ str "|JS FFI contract violation: " label "| expected host Object, got Calcit value"
                                raise $ str "|JS FFI contract violation: " label "| expected Object, got " kind
          :schema $ quote $ Fn String T (-> JsObject) (:generics T) (:features :js-ffi)
        'expect-string $ %{} 'CodeEntry
          :doc "|Decode an opaque JavaScript value as String after a runtime kind check. Null and undefined are reported as nullish; other mismatches raise a stable JS FFI contract violation."
          :code $ quote $ defn expect-string (label value)
            match
              js-value:as-string $ js-value:from value
              (:some result) result
              (:none)
                raise $ str "|JS FFI contract violation: " label "| expected String, got " $ if (js-nullish? value) |nullish (js/typeof value)
          :schema $ quote $ Fn String T (-> String) (:generics T) (:features :js-ffi)
        'object-field $ %{} 'CodeEntry
          :doc "|Read one named field from an opaque JavaScript object after checking the receiver. The result remains JsNullish<JsObject>; pass it through an expect primitive guard or explicitly normalize absence before returning concrete data."
          :code $ quote $ defn object-field (label object key)
            (shared/reflect-host) .get (expect-object label object) key
          :schema $ quote $ Fn String T String
            -> $ JsNullish JsObject
            :generics T
            :features :js-ffi
        'valid-runtime? $ %{} 'CodeEntry
          :doc "|Compare two normalized Runtime values without relying on open String identifiers."
          :code $ quote $ defn valid-runtime? (expected actual) (= expected actual)
          :examples $ [] $ quote
            valid-runtime? (shared/Runtime :node) (shared/Runtime :node)
          :schema $ quote $ Fn shared/Runtime shared/Runtime (-> Bool)
      :ns $ %{} 'NsEntry
        :doc "|Environment-independent typed contracts shared by Node.js and browser smoke tests."
        :code $ quote $ ns js-ffi.contract
          :require $ js-ffi.shared :as shared
    'js-ffi.node $ %{} 'FileEntry
      :defs $ {}
        'BufferEncoding $ %{} 'CodeEntry
          :doc "|Closed set of Node Buffer text encodings supported by buffer-from-encoding and buffer->string-with-encoding."
          :code $ quote $ defenum BufferEncoding (:utf8) (:base64) (:base64url) (:hex) (:latin1) (:ascii) (:utf16le)
          :schema $ quote EnumDef
        'BufferHost $ %{} 'CodeEntry
          :doc "|External Node Buffer capability exposing UTF-8 decoding and byte length."
          :code $ quote $ deftrait BufferHost
            .to-string $ Fn js-ffi.node/BufferHost String $ -> String
            .byte-length $ Fn js-ffi.node/BufferHost $ -> Number
          :examples $ [] $ quote BufferHost
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :node)
            :names $ {} (:byte-length |length) (:to-string |toString)
          :schema $ quote Trait
          :tags $ #{} :ffi :js-host
        'NodeIncomingResponseHost $ %{} 'CodeEntry
          :doc "|External Node client IncomingMessage capability with status, headers and body hooks."
          :code $ quote $ deftrait NodeIncomingResponseHost
            :status-code $ JsNullish Number
            :status-message $ JsNullish String
            :headers 'JsObject
            .set-encoding! $ Fn js-ffi.node/NodeIncomingResponseHost String $ -> Unit
            .on! $ Fn js-ffi.node/NodeIncomingResponseHost String
              Fn JsObject $ -> Unit
              -> js-ffi.node/NodeIncomingResponseHost
          :examples $ [] $ quote NodeIncomingResponseHost
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :node)
            :names $ {} (:on! |on) (:set-encoding! |setEncoding) (:status-code |statusCode) (:status-message |statusMessage)
          :schema $ quote Trait
          :tags $ #{} :ffi :js-host
        'NodeProbe $ %{} 'CodeEntry
          :doc "|Typed Node smoke result replacing the former heterogeneous Map<Dynamic>."
          :code $ quote $ defstruct NodeProbe (:runtime js-ffi.shared/Runtime) (:cwd String) (:argv-count Number)
          :examples $ [] $ quote
            &%{} NodeProbe :runtime (%:: shared/Runtime :node) :cwd |/tmp :argv-count 2
          :schema $ quote StructDef
        'NodeRequestHost $ %{} 'CodeEntry
          :doc "|External Node IncomingMessage capability with request fields and an event hook."
          :code $ quote $ deftrait NodeRequestHost
            :url $ JsNullish String
            :method $ JsNullish String
            :headers 'JsObject
            .set-encoding! $ Fn js-ffi.node/NodeRequestHost String $ -> Unit
            .on! $ Fn js-ffi.node/NodeRequestHost String
              Fn JsObject $ -> Unit
              -> js-ffi.node/NodeRequestHost
          :examples $ [] $ quote NodeRequestHost
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :node)
            :names $ {} (:on! |on) (:set-encoding! |setEncoding)
          :schema $ quote Trait
          :tags $ #{} :ffi :js-host
        'NodeServerHost $ %{} 'CodeEntry
          :doc "|External Node HTTP server capability exposing listen and close."
          :code $ quote $ deftrait NodeServerHost
            .listen! $ Fn js-ffi.node/NodeServerHost Number String
              Fn $ -> Unit
              -> js-ffi.node/NodeServerHost
            .close! $ Fn js-ffi.node/NodeServerHost $ -> Unit
          :examples $ [] $ quote NodeServerHost
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :node)
            :names $ {} (:close! |close) (:listen! |listen)
          :schema $ quote Trait
          :tags $ #{} :ffi :js-host
        'NodeServerResponseHost $ %{} 'CodeEntry
          :doc "|External Node ServerResponse capability with writable status and send helpers."
          :code $ quote $ deftrait NodeServerResponseHost
            :status-code $ JsNullish Number
            :status-message $ JsNullish String
            .set-header! $ Fn js-ffi.node/NodeServerResponseHost String String $ -> Unit
            .end! $ Fn js-ffi.node/NodeServerResponseHost String $ -> Unit
          :examples $ [] $ quote NodeServerResponseHost
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :node)
            :names $ {} (:end! |end) (:set-header! |setHeader) (:status-code |statusCode) (:status-message |statusMessage)
            :writable $ #{} :status-code :status-message
          :schema $ quote Trait
          :tags $ #{} :ffi :js-host
        'NodeStatsHost $ %{} 'CodeEntry
          :doc "|External node:fs.Stats capability exposing opaque size, mtimeMs, and isDirectory() validated at runtime."
          :code $ quote $ deftrait NodeStatsHost
            :size $ JsNullish JsObject
            :mtime-ms $ JsNullish JsObject
            .is-directory $ Fn js-ffi.node/NodeStatsHost $ -> (JsNullish JsObject)
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :node)
            :names $ {} (:is-directory |isDirectory) (:mtime-ms |mtimeMs) (:size |size)
          :schema $ quote Trait
          :tags $ #{} :ffi :js-host
        'NodeTimerHost $ %{} 'CodeEntry
          :doc "|Node 定时器返回的不透明句柄；由 clear-timeout! 或 clear-interval! 取消。"
          :code $ quote $ deftrait NodeTimerHost
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :node)
          :schema $ quote Trait
          :tags $ #{} :ffi :js-host
        'ProcessArgvHost $ %{} 'CodeEntry
          :doc "|External process.argv capability exposing only an opaque/nullish length that argv-count validates at runtime."
          :code $ quote $ deftrait ProcessArgvHost
            :length $ JsNullish JsObject
          :examples $ [] $ quote ProcessArgvHost
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :node)
            :names $ {}
          :schema $ quote Trait
          :tags $ #{} :ffi :js-host
        'append-text! $ %{} 'CodeEntry
          :doc "|Synchronous node:fs.appendFileSync adapter. Text uses UTF-8; filesystem failures raise the original host exception. No recursive deletion."
          :code $ quote $ defn append-text! (file-path text) (fs/appendFileSync file-path text |utf8) &unit
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn String String (-> Unit) (:features :js-ffi)
        'argv-at $ %{} 'CodeEntry (:doc "|按索引读取进程参数，缺失时返回Option.none；非字符串值会在边界报错。")
          :code $ quote $ defn argv-at (index)
            if
              and
                = index $ floor index
                >= index 0
                < index $ argv-count
              let
                  argv $ contract/expect-object |process.argv js/process.argv
                  value $
                    shared/reflect-host
                    , .get argv index
                if (js-present? value)
                  Some $ contract/expect-string |process.argv[index] value
                  , None
              , None
          :schema $ quote $ Fn Number
            -> $ Option String
            :features :js-ffi
        'argv-count $ %{} 'CodeEntry
          :doc "|Return process.argv.length as Number. This deliberately narrows the host array at the boundary. Example: (argv-count) => 3"
          :code $ quote $ defn argv-count ()
            contract/expect-number |process.argv.length $ contract/object-field |process.argv js/process.argv |length
          :examples $ [] $ quote "(argv-count)"
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn (-> Number) (:features :js-ffi)
        'buffer->string $ %{} 'CodeEntry (:doc "|Decode a typed BufferHost as a UTF-8 String.")
          :code $ quote $ defn buffer->string (value)
            contract/expect-string |Buffer.toString $ value .to-string |utf8
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn BufferHost (-> String) (:features :js-ffi)
        'buffer->string-with-encoding $ %{} 'CodeEntry
          :doc "|Decode a complete BufferHost with a typed BufferEncoding using native Buffer.prototype.toString semantics. Do not use per-chunk on raw binary streams; use setEncoding on Node Readable streams instead."
          :code $ quote $ defn buffer->string-with-encoding (value encoding)
            contract/expect-string |Buffer.toString $ value .to-string $ match encoding
              (:utf8) |utf8
              (:base64) |base64
              (:base64url) |base64url
              (:hex) |hex
              (:latin1) |latin1
              (:ascii) |ascii
              (:utf16le) |utf16le
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn BufferHost BufferEncoding (-> String) (:features :js-ffi)
        'buffer-from-encoding $ %{} 'CodeEntry
          :doc "|Create a Node Buffer from text using a typed BufferEncoding (preserving native Buffer.from semantics) and return a checked BufferHost."
          :code $ quote $ defn buffer-from-encoding (text encoding)
            buffer-host $ js/Buffer.from text $ match encoding
              (:utf8) |utf8
              (:base64) |base64
              (:base64url) |base64url
              (:hex) |hex
              (:latin1) |latin1
              (:ascii) |ascii
              (:utf16le) |utf16le
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn String BufferEncoding (-> BufferHost) (:features :js-ffi)
        'buffer-from-string $ %{} 'CodeEntry
          :doc "|Create a Node Buffer from a UTF-8 String and return a typed BufferHost."
          :code $ quote $ defn buffer-from-string (text)
            buffer-host $ js/Buffer.from text |utf8
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn String (-> BufferHost) (:features :js-ffi)
        'buffer-host $ %{} 'CodeEntry
          :doc "|Validate an external Node Buffer with Buffer.isBuffer and expose its typed BufferHost capability. Rejects plain Uint8Array, plain objects, primitives, and nullish values."
          :code $ quote $ defn buffer-host (value)
            if (node-buffer? value) (unsafe-coerce value BufferHost)
              raise $ str "|JS FFI contract violation: Node.Buffer expected Buffer, got " $ if (js-nullish? value) |nullish (js/typeof value)
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn T (-> BufferHost) (:generics T) (:features :js-ffi)
        'clear-interval! $ %{} 'CodeEntry (:doc "|取消 set-interval! 返回的 Node 定时器句柄，返回 Unit。")
          :code $ quote $ defn clear-interval! (handle) (js/clearInterval handle) &unit
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn NodeTimerHost (-> Unit) (:features :js-ffi)
        'clear-timeout! $ %{} 'CodeEntry (:doc "|取消 set-timeout! 返回的 Node 定时器句柄，返回 Unit。")
          :code $ quote $ defn clear-timeout! (handle) (js/clearTimeout handle) &unit
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn NodeTimerHost (-> Unit) (:features :js-ffi)
        'copy-file! $ %{} 'CodeEntry
          :doc "|Synchronous node:fs.copyFileSync adapter. Text uses UTF-8; filesystem failures raise the original host exception. No recursive deletion."
          :code $ quote $ defn copy-file! (source destination) (fs/copyFileSync source destination) &unit
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn String String (-> Unit) (:features :js-ffi)
        'cwd $ %{} 'CodeEntry
          :doc "|Return process.cwd() as String. This is a Node-only API and is emitted through the node entry. Example: (cwd) => |/workspace/project"
          :code $ quote $ defn cwd ()
            contract/expect-string |process.cwd $ js/process.cwd
          :examples $ [] $ quote "(cwd)"
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn (-> String) (:features :js-ffi)
        'env-get $ %{} 'CodeEntry
          :doc "|Read one process.env variable as Option<String>."
          :code $ quote $ defn env-get (key)
            let
                env $ contract/expect-object |process.env js/process.env
                raw $
                  shared/reflect-host
                  , .get env key
              if (js-nullish? raw) None $ Some $ contract/expect-string (str |process.env[ key |]) raw
          :schema $ quote $ Fn String
            -> $ Option String
            :features :js-ffi
        'env-or $ %{} 'CodeEntry
          :doc "|通过类型化 env-get 读取 process.env；键不存在时返回 String fallback。"
          :code $ quote $ defn env-or (key fallback)
            (env-get key) .unwrap-or fallback
          :examples $ [] $ quote "(env-or |NODE_ENV |development)"
          :schema $ quote $ Fn String String (-> String)
        'exit! $ %{} 'CodeEntry
          :doc "|Terminate the Node.js process with a numeric exit code. This effectful escape hatch has the Unit contract because it has no business result. Example: (exit! 1)"
          :code $ quote $ defn exit! (code) (js/process.exit code) &unit
          :examples $ [] $ quote "(exit! 1)"
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn Number (-> Unit) (:features :js-ffi)
        'file-exists? $ %{} 'CodeEntry
          :doc "|Return whether a local filesystem path exists as Bool. The fs module is kept behind the Node namespace. Example: (file-exists? |package.json) => true"
          :code $ quote $ defn file-exists? (file-path)
            js-ffi.contract/expect-bool |fs.existsSync $ fs/existsSync file-path
          :examples $ [] $ quote "(file-exists? |package.json)"
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn String (-> Bool) (:features :js-ffi)
        'file-mtime-ms! $ %{} 'CodeEntry
          :doc "|Return the modification time of a path in epoch milliseconds from node:fs.statSync as Number; filesystem failures raise the original host exception."
          :code $ quote $ defn file-mtime-ms! (file-path)
            let
                stats $ js-cast (fs/statSync file-path) NodeStatsHost
              contract/expect-number |stats.mtimeMs $ stats :mtime-ms
          :examples $ [] $ quote (file-mtime-ms! |package.json)
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn String (-> Number) (:features :js-ffi)
        'file-size! $ %{} 'CodeEntry
          :doc "|Return the byte size of a path from node:fs.statSync as Number; filesystem failures raise the original host exception."
          :code $ quote $ defn file-size! (file-path)
            let
                stats $ js-cast (fs/statSync file-path) NodeStatsHost
              contract/expect-number |stats.size $ stats :size
          :examples $ [] $ quote (file-size! |package.json)
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn String (-> Number) (:features :js-ffi)
        'http-create-server $ %{} 'CodeEntry
          :doc "|Create a Node HTTP server from a typed request/response handler."
          :code $ quote $ defn http-create-server (handler)
            js-cast
              http/createServer $ fn (raw-request raw-response)
                fn-type $ Fn JsObject JsObject $ -> Unit
                handler (js-cast raw-request NodeRequestHost) (js-cast raw-response NodeServerResponseHost)
              , NodeServerHost
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn
            Fn NodeRequestHost NodeServerResponseHost $ -> Unit
            -> NodeServerHost
            :features :js-ffi
        'http-get! $ %{} 'CodeEntry
          :doc "|Start a Node HTTP GET and return the opaque client request object. The request has no error listener, so a connection failure (for example ECONNREFUSED) is an unhandled 'error' event that terminates the Node process. Prefer js-ffi.shared/fetch-response, which returns Result<ResponseHost, JsError>."
          :code $ quote $ defn http-get! (url callback)
            contract/expect-object |http.get $ http/get url $ fn (raw-response)
              fn-type $ Fn JsObject $ -> Unit
              callback $ js-cast raw-response NodeIncomingResponseHost
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn String
            Fn NodeIncomingResponseHost $ -> Unit
            -> JsObject
            :features :js-ffi
        'import-meta-url $ %{} 'CodeEntry
          :doc "|Read import.meta.url after a runtime String check."
          :code $ quote $ defn import-meta-url () (contract/expect-string |import.meta.url js/import.meta.url)
          :schema $ quote $ Fn (-> String) (:features :js-ffi)
        'is-directory? $ %{} 'CodeEntry
          :doc "|Return whether a path is a directory as Bool; a missing path returns false while other node:fs.statSync failures raise the original host exception."
          :code $ quote $ defn is-directory? (dir-path)
            let
                raw $ js-value:from $ fs/statSync dir-path
                  js-object $ :throwIfNoEntry false
              if (js-value:nullish? raw) false $ let
                  stats $ js-cast raw NodeStatsHost
                contract/expect-bool |stats.isDirectory $ stats .is-directory
          :examples $ [] $ quote (is-directory? |src)
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn String (-> Bool) (:features :js-ffi)
        'make-temp-dir! $ %{} 'CodeEntry
          :doc "|Synchronous node:fs.mkdtempSync adapter. Text uses UTF-8; filesystem failures raise the original host exception. No recursive deletion."
          :code $ quote $ defn make-temp-dir! (prefix)
            contract/expect-string |fs.mkdtempSync $ fs/mkdtempSync prefix
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn String (-> String) (:features :js-ffi)
        'mkdir! $ %{} 'CodeEntry
          :doc "|Synchronous node:fs.mkdirSync adapter. Text uses UTF-8; filesystem failures raise the original host exception. No recursive deletion."
          :code $ quote $ defn mkdir! (directory) (fs/mkdirSync directory) &unit
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn String (-> Unit) (:features :js-ffi)
        'node-buffer? $ %{} 'CodeEntry
          :doc "|Check whether a JavaScript value is a Node Buffer via Buffer.isBuffer without using js-cast."
          :code $ quote $ defn node-buffer? (value)
            contract/expect-bool |Buffer.isBuffer $ js/Buffer.isBuffer value
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn T (-> Bool) (:generics T) (:features :js-ffi)
        'node-version $ %{} 'CodeEntry (:doc "|Read and validate Node process metadata.")
          :code $ quote $ defn node-version () (contract/expect-string |process.version js/process.version)
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn (-> String) (:features :js-ffi)
        'path-absolute? $ %{} 'CodeEntry
          :doc "|Call node:path.isAbsolute using native platform path rules and validate its result."
          :code $ quote $ defn path-absolute? (value)
            contract/expect-bool |path.isAbsolute $ path/isAbsolute value
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn String (-> Bool) (:features :js-ffi)
        'path-basename $ %{} 'CodeEntry
          :doc "|通过模块内 inline JS 调用 node:path.basename，按当前平台路径规则返回 String；参数由 Calcit Fn schema 检查，宿主异常原样传播。"
          :code $ quote $ defn path-basename (value)
            contract/expect-string |path.basename $ path/basename value
          :ffi $ {} (:backend :js) (:target :node)
            :js $ {} (:inline "|(value) => path.basename(value)")
              :modules $ {} $ :path |node:path
          :schema $ quote $ Fn String (-> String) (:features :js-ffi)
        'path-dirname $ %{} 'CodeEntry
          :doc "|Call node:path.dirname using native platform path rules and validate its result."
          :code $ quote $ defn path-dirname (value)
            contract/expect-string |path.dirname $ path/dirname value
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn String (-> String) (:features :js-ffi)
        'path-extname $ %{} 'CodeEntry
          :doc "|Call node:path.extname using native platform path rules and validate its result."
          :code $ quote $ defn path-extname (value)
            contract/expect-string |path.extname $ path/extname value
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn String (-> String) (:features :js-ffi)
        'path-join $ %{} 'CodeEntry
          :doc "|Join two path segments using node:path and return String. Example: (path-join |src |index.js) => |src/index.js"
          :code $ quote $ defn path-join (base child) (path/join base child)
          :examples $ [] $ quote (path-join |src |index.js)
          :ffi $ {} (:backend :js) (:target :node)
            :js $ {} (:file |js-ffi-assets/path-join.js)
              :modules $ {} $ :path |node:path
          :schema $ quote $ Fn String String (-> String) (:features :js-ffi)
        'path-normalize $ %{} 'CodeEntry
          :doc "|Call node:path.normalize using native platform path rules and validate its result."
          :code $ quote $ defn path-normalize (value)
            contract/expect-string |path.normalize $ path/normalize value
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn String (-> String) (:features :js-ffi)
        'path-relative $ %{} 'CodeEntry
          :doc "|Call node:path.relative using native platform path rules and validate its result."
          :code $ quote $ defn path-relative (base child)
            contract/expect-string |path.relative $ path/relative base child
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn String String (-> String) (:features :js-ffi)
        'path-resolve $ %{} 'CodeEntry
          :doc "|Call node:path.resolve using native platform path rules and validate its result."
          :code $ quote $ defn path-resolve (base child)
            contract/expect-string |path.resolve $ path/resolve base child
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn String String (-> String) (:features :js-ffi)
        'pid $ %{} 'CodeEntry (:doc "|Read and validate Node process metadata.")
          :code $ quote $ defn pid () (contract/expect-number |process.pid js/process.pid)
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn (-> Number) (:features :js-ffi)
        'platform $ %{} 'CodeEntry (:doc "|Read and validate Node process metadata.")
          :code $ quote $ defn platform () (contract/expect-string |process.platform js/process.platform)
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn (-> String) (:features :js-ffi)
        'probe $ %{} 'CodeEntry
          :doc "|Run the Node capability smoke probe and return typed NodeProbe data."
          :code $ quote $ defn probe ()
            &%{} NodeProbe :runtime (runtime) :cwd (cwd) :argv-count $ argv-count
          :examples $ [] $ quote (probe)
          :schema $ quote $ Fn (-> NodeProbe) (:features :io)
        'read-dir! $ %{} 'CodeEntry
          :doc "|Synchronous node:fs.readdirSync adapter returning entry names as List<String>; filesystem failures raise the original host exception and a non-String entry raises a contract violation."
          :code $ quote $ defn read-dir! (dir-path)
            let
                entries $ contract/expect-object |fs.readdirSync $ fs/readdirSync dir-path
              if
                contract/expect-bool |Array.isArray $ js/Array.isArray entries
                map
                  range $ contract/expect-number |fs.readdirSync.length $ js/Reflect.get entries |length
                  fn (index)
                    contract/expect-string |fs.readdirSync $ js/Reflect.get entries index
                raise "|JS FFI contract violation: fs.readdirSync expected Array, got another value"
          :examples $ [] $ quote (read-dir! |.)
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn String
            -> $ List String
            :features :js-ffi
        'read-stdin-text! $ %{} 'CodeEntry
          :doc "|Synchronously read all of standard input as UTF-8 String through node:fs.readFileSync(0); host failures such as EAGAIN raise the original exception."
          :code $ quote $ defn read-stdin-text! ()
            contract/expect-string |fs.readFileSync.stdin $ fs/readFileSync 0 |utf8
          :examples $ [] $ quote (read-stdin-text!)
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn (-> String) (:features :js-ffi)
        'read-text! $ %{} 'CodeEntry
          :doc "|Synchronous node:fs.readFileSync adapter. Text uses UTF-8; filesystem failures raise the original host exception. No recursive deletion."
          :code $ quote $ defn read-text! (file-path)
            contract/expect-string |fs.readFileSync $ fs/readFileSync file-path |utf8
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn String (-> String) (:features :js-ffi)
        'read-text-async! $ %{} 'CodeEntry
          :doc "|Await node:fs/promises.readFile exactly once and return UTF-8 text or normalized JsError."
          :code $ quote $ defn read-text-async! (file-path)
            fn-type $ Fn String
              -> $ Result String shared/JsError
              :features :js-ffi
              :async
            match
              try-js $ contract/expect-string |fs.promises.readFile $ calcit.js/js-await (fs-promises/readFile file-path |utf8)
              (:ok text) (Result :ok text)
              (:err message)
                Result :err $ shared/normalize-error message
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn String
            -> $ Result String shared/JsError
            :features :js-ffi
        'real-path! $ %{} 'CodeEntry
          :doc "|Synchronous node:fs.realpathSync adapter. Text uses UTF-8; filesystem failures raise the original host exception. No recursive deletion."
          :code $ quote $ defn real-path! (file-path)
            contract/expect-string |fs.realpathSync $ fs/realpathSync file-path
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn String (-> String) (:features :js-ffi)
        'rename! $ %{} 'CodeEntry
          :doc "|Synchronous node:fs.renameSync adapter. Text uses UTF-8; filesystem failures raise the original host exception. No recursive deletion."
          :code $ quote $ defn rename! (source destination) (fs/renameSync source destination) &unit
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn String String (-> Unit) (:features :js-ffi)
        'request-body-text $ %{} 'CodeEntry
          :doc "|Collect a Node request body into UTF-8 text and resolve a PromiseHost, optionally invoking a callback."
          :code $ quote $ defn request-body-text (request callback)
            shared/promise-create $ fn (resolve reject)
              fn-type $ Fn
                Fn String $ -> Unit
                Fn JsObject $ -> Unit
                -> Unit
                :features :js-ffi
              let
                  body-text-ref $ ref |
                request .set-encoding! |utf8
                request .on! |error $ fn (error) (reject error) &unit
                request .on! |data $ fn (data) (swap! body-text-ref str data) &unit
                request .on! |end $ fn (_end)
                  let
                      text @body-text-ref
                    match callback
                      (:some cb) (cb text)
                      (:none) &unit
                    resolve text
                  , &unit
                , &unit
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn NodeRequestHost
            Option $ Fn String $ -> Unit
            -> shared/PromiseHost
            :features :js-ffi
        'request-header $ %{} 'CodeEntry (:doc "|Read one Node request header as Option<String>.")
          :code $ quote $ defn request-header (request key)
            let
                headers $ request :headers
                value $ contract/object-field |request.header headers key
              if (js-nullish? value) None $ Some $ contract/expect-string |request.header value
          :schema $ quote $ Fn NodeRequestHost String
            -> $ Option String
            :features :js-ffi
        'response-body-text $ %{} 'CodeEntry
          :doc "|Collect a Node response body as UTF-8 text and invoke the callback."
          :code $ quote $ defn response-body-text (response callback)
            let
                body-text-ref $ ref |
              response .set-encoding! |utf8
              response .on! |data $ fn (chunk) (swap! body-text-ref str chunk) &unit
              response .on! |end $ fn (_end) (callback @body-text-ref) &unit
            , &unit
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn NodeIncomingResponseHost
            Fn String $ -> Unit
            -> Unit
            :features :js-ffi
        'response-header $ %{} 'CodeEntry
          :doc "|Read one Node response header as Option<String>."
          :code $ quote $ defn response-header (response key)
            let
                headers $ response :headers
                value $ contract/object-field |response.header headers key
              if (js-nullish? value) None $ Some $ contract/expect-string |response.header value
          :schema $ quote $ Fn NodeIncomingResponseHost String
            -> $ Option String
            :features :js-ffi
        'rmdir! $ %{} 'CodeEntry
          :doc "|Synchronous node:fs.rmdirSync adapter. Text uses UTF-8; filesystem failures raise the original host exception. No recursive deletion."
          :code $ quote $ defn rmdir! (directory) (fs/rmdirSync directory) &unit
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn String (-> Unit) (:features :js-ffi)
        'runtime $ %{} 'CodeEntry
          :doc "|Return the normalized Runtime node enum variant."
          :code $ quote $ defn runtime () (shared/Runtime :node)
          :examples $ [] $ quote (runtime)
          :schema $ quote $ Fn (-> shared/Runtime)
        'runtime-name $ %{} 'CodeEntry
          :doc "|Return the literal runtime identifier |node. Example: (runtime-name) => |node"
          :code $ quote $ defn runtime-name () |node
          :examples $ [] $ quote "(runtime-name)"
          :schema $ quote $ Fn (-> String)
        'server-close! $ %{} 'CodeEntry (:doc "|Close a Node HTTP server.")
          :code $ quote $ defn server-close! (server) (server .close!) &unit
          :schema $ quote $ Fn NodeServerHost (-> Unit) (:features :js-ffi)
        'server-listen! $ %{} 'CodeEntry
          :doc "|Bind a Node HTTP server to a port and host, invoking the callback after start."
          :code $ quote $ defn server-listen! (server port host callback) (server .listen! port host callback)
          :schema $ quote $ Fn NodeServerHost Number String
            Fn $ -> Unit
            -> NodeServerHost
            :features :js-ffi
        'set-interval! $ %{} 'CodeEntry
          :doc "|安排重复执行的 Node 回调，返回不透明 NodeTimerHost；使用 clear-interval! 取消。"
          :code $ quote $ defn set-interval! (callback millis)
            js-cast (js/setInterval callback millis) NodeTimerHost
          :examples $ [] $ quote
            let
                handle $ set-interval!
                  fn () &unit
                  , 1000
              clear-interval! handle
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn
            Fn (-> Unit) (:features :io :state)
            , Number (-> NodeTimerHost) (:features :js-ffi)
        'set-timeout! $ %{} 'CodeEntry
          :doc "|安排 Node 定时器并返回不透明 NodeTimerHost；与浏览器数值 timer id 不同。"
          :code $ quote $ defn set-timeout! (callback millis)
            js-cast (js/setTimeout callback millis) NodeTimerHost
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn
            Fn (-> Unit) (:features :io :js-ffi :state)
            , Number (-> NodeTimerHost) (:features :js-ffi)
        'stderr-write! $ %{} 'CodeEntry
          :doc "|Write one String to process.stderr without adding a newline and return Unit; host stream failures propagate."
          :code $ quote $ defn stderr-write! (text) (js/process.stderr.write text) &unit
          :examples $ [] $ quote (stderr-write! "|warning\n")
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn String (-> Unit) (:features :js-ffi)
        'stdout-write! $ %{} 'CodeEntry
          :doc "|Write one String to process.stdout without adding a newline and return Unit; host stream failures propagate."
          :code $ quote $ defn stdout-write! (text) (js/process.stdout.write text) &unit
          :examples $ [] $ quote (stdout-write! "|ready\n")
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn String (-> Unit) (:features :js-ffi)
        'unlink! $ %{} 'CodeEntry
          :doc "|Synchronous node:fs.unlinkSync adapter. Text uses UTF-8; filesystem failures raise the original host exception. No recursive deletion."
          :code $ quote $ defn unlink! (file-path) (fs/unlinkSync file-path) &unit
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn String (-> Unit) (:features :js-ffi)
        'uptime $ %{} 'CodeEntry (:doc "|Read and validate Node process metadata.")
          :code $ quote $ defn uptime ()
            contract/expect-number |process.uptime $ js/process.uptime
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn (-> Number) (:features :js-ffi)
        'write-text! $ %{} 'CodeEntry
          :doc "|Synchronous node:fs.writeFileSync adapter. Text uses UTF-8; filesystem failures raise the original host exception. No recursive deletion."
          :code $ quote $ defn write-text! (file-path text) (fs/writeFileSync file-path text |utf8) &unit
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn String String (-> Unit) (:features :js-ffi)
        'write-text-async! $ %{} 'CodeEntry
          :doc "|Await node:fs/promises.writeFile exactly once and return Unit or normalized JsError."
          :code $ quote $ defn write-text-async! (file-path text)
            fn-type $ Fn String String
              -> $ Result Unit shared/JsError
              :features :js-ffi
              :async
            match
              try-js $ do
                calcit.js/js-await $ fs-promises/writeFile file-path text |utf8
                , &unit
              (:ok _) (Result :ok &unit)
              (:err message)
                Result :err $ shared/normalize-error message
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn String String
            -> $ Result Unit shared/JsError
            :features :js-ffi
      :ns $ %{} 'NsEntry
        :doc "|Typed Node.js JavaScript FFI. Node-only modules remain isolated while runtime identity and cross-runtime host contracts come from js-ffi.shared."
        :code $ quote $ ns js-ffi.node
          :require (|node:fs :as fs) (|node:path :as path) (js-ffi.contract :as contract) (js-ffi.shared :as shared) (|node:fs/promises :as fs-promises) (|node:http :as http)
    'js-ffi.node-test $ %{} 'FileEntry
      :defs $ {}
        'main! $ %{} 'CodeEntry
          :doc "|Run the typed Node smoke probe and verify its Runtime enum."
          :code $ quote $ defn main! ()
            let
                result $ node/probe
              assert-type result node/NodeProbe
              shared/console-log! |js-ffi-node-smoke
              if
                contract/valid-runtime? (shared/Runtime :node) (:runtime result)
                shared/console-log! |js-ffi-node-smoke-passed
                do (shared/console-error! |js-ffi-node-smoke-failed) (node/exit! 1)
              , &unit
          :examples $ [] $ quote (main!)
          :schema $ quote $ Fn (-> Unit) (:features :io)
        'path-label $ %{} 'CodeEntry
          :doc "|测试用 Calcit 包装器：通过普通调用组合模块内 inline path-basename 与文件实现 path-join。"
          :code $ quote $ defn path-label (directory filename)
            node/path-basename $ node/path-join directory filename
          :schema $ quote $ Fn String String (-> String)
        'reload! $ %{} 'CodeEntry (:doc "|No-op Node reload hook returning Unit.")
          :code $ quote $ defn reload! () &unit
          :examples $ [] $ quote (reload!)
          :schema $ quote $ Fn (-> Unit)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns js-ffi.node-test $ :require (js-ffi.node :as node) (js-ffi.contract :as contract) (js-ffi.shared :as shared)
    'js-ffi.shared $ %{} 'FileEntry
      :defs $ {}
        'AbortControllerHost $ %{} 'CodeEntry
          :doc "|External AbortController capability with a typed signal and parameterless abort wrapper contract."
          :code $ quote $ deftrait AbortControllerHost (:signal 'js-ffi.shared/AbortSignalHost)
            .abort! $ Fn js-ffi.shared/AbortControllerHost $ -> Unit
          :examples $ [] $ quote AbortControllerHost
          :ffi $ {} (:backend :js) (:kind :external-object)
            :names $ {} $ :abort! |abort
          :schema $ quote Trait
          :tags $ #{} :ffi :js-host
        'AbortSignalHost $ %{} 'CodeEntry
          :doc "|External AbortSignal capability. Reason stays an opaque nullable host object because JavaScript permits arbitrary values."
          :code $ quote $ deftrait AbortSignalHost (:aborted 'Bool)
            :reason $ JsNullish JsObject
            .throw-if-aborted! $ Fn js-ffi.shared/AbortSignalHost $ -> Unit
          :examples $ [] $ quote AbortSignalHost
          :ffi $ {} (:backend :js) (:kind :external-object)
            :names $ {} $ :throw-if-aborted! |throwIfAborted
          :schema $ quote Trait
          :tags $ #{} :ffi :js-host
        'ConsoleHost $ %{} 'CodeEntry
          :doc "|External console capability shared by browser and Node. Methods intentionally accept one String to avoid modeling host varargs."
          :code $ quote $ deftrait ConsoleHost
            .log! $ Fn js-ffi.shared/ConsoleHost String $ -> Unit
            .info! $ Fn js-ffi.shared/ConsoleHost String $ -> Unit
            .warn! $ Fn js-ffi.shared/ConsoleHost String $ -> Unit
            .error! $ Fn js-ffi.shared/ConsoleHost String $ -> Unit
            .clear! $ Fn js-ffi.shared/ConsoleHost $ -> Unit
          :examples $ [] $ quote ConsoleHost
          :ffi $ {} (:backend :js) (:kind :external-object)
            :names $ {} (:clear! |clear) (:error! |error) (:info! |info) (:log! |log) (:warn! |warn)
          :schema $ quote Trait
          :tags $ #{} :ffi :js-host
        'DateHost $ %{} 'CodeEntry
          :doc "|External JavaScript Date capability exposing only stable read methods needed for normalization."
          :code $ quote $ deftrait DateHost
            .get-time $ Fn js-ffi.shared/DateHost $ -> Number
            .to-iso-string $ Fn js-ffi.shared/DateHost $ -> String
            .to-locale-string $ Fn js-ffi.shared/DateHost $ -> String
          :examples $ [] $ quote DateHost
          :ffi $ {} (:backend :js) (:kind :external-object)
            :names $ {} (:get-time |getTime) (:to-iso-string |toISOString) (:to-locale-string |toLocaleString)
          :schema $ quote Trait
          :tags $ #{} :ffi :js-host
        'DateSnapshot $ %{} 'CodeEntry
          :doc "|Immutable normalized view of a host Date with epoch milliseconds and ISO text."
          :code $ quote $ defstruct DateSnapshot (:timestamp Number) (:iso String)
          :examples $ [] $ quote (&%{} DateSnapshot :timestamp 0 :iso |1970-01-01T00:00:00.000Z)
          :schema $ quote StructDef
        'HeadersHost $ %{} 'CodeEntry
          :doc "|External Headers capability with typed String keys and values; iteration is deliberately normalized elsewhere."
          :code $ quote $ deftrait HeadersHost
            .get $ Fn js-ffi.shared/HeadersHost String $ -> (JsNullish String)
            .has? $ Fn js-ffi.shared/HeadersHost String $ -> Bool
            .set! $ Fn js-ffi.shared/HeadersHost String String $ -> Unit
            .append! $ Fn js-ffi.shared/HeadersHost String String $ -> Unit
            .delete! $ Fn js-ffi.shared/HeadersHost String $ -> Unit
          :examples $ [] $ quote HeadersHost
          :ffi $ {} (:backend :js) (:kind :external-object)
            :names $ {} (:append! |append) (:delete! |delete) (:get |get) (:has? |has) (:set! |set)
          :schema $ quote Trait
          :tags $ #{} :ffi :js-host
        'HttpMethod $ %{} 'CodeEntry
          :doc "|Closed HTTP method set used by typed request options; custom methods remain an explicit adapter concern."
          :code $ quote $ defenum HttpMethod (:get) (:post) (:put) (:patch) (:delete) (:head) (:options)
          :examples $ []
            quote $ %:: HttpMethod :get
            quote $ %:: HttpMethod :post
          :schema $ quote EnumDef
        'JsError $ %{} 'CodeEntry
          :doc "|Normalized JavaScript exception data. Stack is optional because hosts may omit it."
          :code $ quote $ defstruct JsError (:kind js-ffi.shared/JsErrorKind) (:name String) (:message String)
            :stack $ Option String
          :examples $ [] $ quote
            &%{} JsError :kind (%:: JsErrorKind :type-error) :name |TypeError :message |invalid
          :schema $ quote StructDef
        'JsErrorKind $ %{} 'CodeEntry
          :doc "|Stable error categories shared by browser and Node adapters; unknown host names retain their String payload."
          :code $ quote $ defenum JsErrorKind (:type-error) (:range-error) (:permission) (:quota) (:network) (:abort) (:unknown String)
          :examples $ []
            quote $ %:: JsErrorKind :network
            quote $ %:: JsErrorKind :unknown |DataCloneError
          :schema $ quote EnumDef
        'JsReflectHost $ %{} 'CodeEntry
          :doc "|External JavaScript Reflect capability shared by browser and Node targets for typed dynamic property access, assignment, deletion, and function application."
          :code $ quote $ deftrait JsReflectHost
            .get $ Fn js-ffi.shared/JsReflectHost T K
              -> $ JsNullish JsObject
              :generics T K
            .set $ Fn js-ffi.shared/JsReflectHost T K V (-> Bool) (:generics T K V)
            .delete-property $ Fn js-ffi.shared/JsReflectHost T String (-> Bool) (:generics T)
            .apply $ Fn js-ffi.shared/JsReflectHost JsObject T JsObject
              -> $ JsNullish JsObject
              :generics T
          :ffi $ {} (:backend :js) (:kind :external-object)
            :names $ {} $ :delete-property |deleteProperty
          :schema $ quote Trait
          :tags $ #{} :ffi :js-host
          :tests $ [] $ %{} 'TestEntry (:name |typed-reflect-host-contract)
            :code $ quote $ let
                _contract $ fn (obj fn-obj args)
                  fn-type $ Fn JsObject JsObject JsObject (-> Bool) (:features :js-ffi)
                  let
                      r $ js-cast js/Reflect JsReflectHost
                      _v $ r .get obj |k
                      _ok $ r .set obj |k |v
                      _res $ r .apply fn-obj obj args
                    r .delete-property obj |k
              assert= true true
        'JsRegExpHost $ %{} 'CodeEntry
          :doc "|External JavaScript RegExp capability exposing source, flags, global, writable lastIndex, .test, and .exec."
          :code $ quote $ deftrait JsRegExpHost (:source 'String) (:flags 'String) (:global 'Bool) (:last-index 'Number)
            .test $ Fn js-ffi.shared/JsRegExpHost String $ -> Bool
            .exec $ Fn js-ffi.shared/JsRegExpHost String $ -> (JsNullish js-ffi.shared/JsRegExpMatchHost)
          :ffi $ {} (:backend :js) (:kind :external-object)
            :names $ {} $ :last-index |lastIndex
            :writable $ #{} :last-index
          :schema $ quote Trait
          :tags $ #{} :ffi :js-host
          :tests $ [] $ %{} 'TestEntry (:name |typed-regexp-host-contract)
            :code $ quote $ let
                _contract $ fn (re input)
                  fn-type $ Fn JsRegExpHost String
                    -> $ Option String
                    :features :js-ffi
                  if (re .test input)
                    do
                      calcit.js/set! (.-lastIndex re) 0
                      match
                        js-nullish->option $ re .exec input
                        (:some m)
                          js-nullish->option $ m .at 0
                        (:none) None
                    , None
              assert= true true
        'JsRegExpMatchHost $ %{} 'CodeEntry
          :doc "|External JavaScript RegExp match array capability exposing index, length, and .at."
          :code $ quote $ deftrait JsRegExpMatchHost (:index 'Number) (:length 'Number)
            .at $ Fn js-ffi.shared/JsRegExpMatchHost Number $ -> (JsNullish String)
          :ffi $ {} (:backend :js) (:kind :external-object)
          :schema $ quote Trait
          :tags $ #{} :ffi :js-host
          :tests $ [] $ %{} 'TestEntry (:name |typed-regexp-match-host-contract)
            :code $ quote $ let
                _contract $ fn (m)
                  fn-type $ Fn JsRegExpMatchHost
                    -> $ Option String
                    :features :js-ffi
                  let
                      _idx $ m :index
                      _len $ m :length
                    js-nullish->option $ m .at 0
              assert= true true
        'JsWeakMapHost $ %{} 'CodeEntry
          :doc "|External JavaScript WeakMap capability exposing .get, .set, .has, and .delete."
          :code $ quote $ deftrait JsWeakMapHost
            .get $ Fn js-ffi.shared/JsWeakMapHost JsObject $ -> (JsNullish JsObject)
            .set $ Fn js-ffi.shared/JsWeakMapHost JsObject T (-> js-ffi.shared/JsWeakMapHost) (:generics T)
            .has $ Fn js-ffi.shared/JsWeakMapHost JsObject $ -> Bool
            .delete $ Fn js-ffi.shared/JsWeakMapHost JsObject $ -> Bool
          :ffi $ {} (:backend :js) (:kind :external-object)
          :schema $ quote Trait
          :tags $ #{} :ffi :js-host
          :tests $ [] $ %{} 'TestEntry (:name |typed-weakmap-host-contract)
            :code $ quote $ let
                _contract $ fn (wm key val)
                  fn-type $ Fn JsWeakMapHost JsObject String (-> Bool) (:features :js-ffi)
                  wm .set key val
                  let
                      _v $ wm .get key
                      _has $ wm .has key
                    wm .delete key
              assert= true true
        'PromiseHost $ %{} 'CodeEntry
          :doc "|External Promise capability. Fulfillment and rejection callbacks receive opaque, potentially nullish host values and must decode them before concrete use."
          :code $ quote $ deftrait PromiseHost
            .then! $ Fn js-ffi.shared/PromiseHost
              Fn (JsNullish JsObject) (-> Unit) (:features :io :state)
              -> js-ffi.shared/PromiseHost
            .catch! $ Fn js-ffi.shared/PromiseHost
              Fn (JsNullish JsObject) (-> Unit) (:features :io :state)
              -> js-ffi.shared/PromiseHost
          :ffi $ {} (:backend :js) (:kind :external-object)
            :names $ {} (:catch! |catch) (:then! |then)
          :schema $ quote Trait
          :tags $ #{} :ffi :js-host
        'RegExpHost $ %{} 'CodeEntry
          :doc "|External JavaScript RegExp capability shared by browser and Node targets. Exposes source, flags, global, .test?, and .to-string without dynamic coercion."
          :code $ quote $ deftrait RegExpHost (:source 'String) (:flags 'String) (:global 'Bool)
            .test? $ Fn js-ffi.shared/RegExpHost String $ -> Bool
            .to-string $ Fn js-ffi.shared/RegExpHost $ -> String
          :examples $ [] $ quote (RegExpHost)
          :ffi $ {} (:backend :js) (:kind :external-object)
            :names $ {} (:test? |test) (:to-string |toString)
          :schema $ quote Trait
          :tags $ #{} :ffi :js-host
        'RegexMatch $ %{} 'CodeEntry
          :doc "|Normalized JavaScript RegExp match delivered to regex-replace-with callbacks. Optional unmatched capture groups become Option.none."
          :code $ quote $ defstruct RegexMatch (:text String)
            :groups $ List $ Option String
            :offset Number
            :input String
          :examples $ [] $ quote
            RegexMatch :text "|ba→" :groups
              [] (Some |a) (Some "|→")
              , :offset 0 :input "|ba→"
          :schema $ quote StructDef
          :tests $ [] $ %{} 'TestEntry (:name |constructs-normalized-match)
            :code $ quote $ let
                sample $ RegexMatch :text "|ba→" :groups
                  [] (Some |a) None $ Some "|→"
                  , :offset 2 :input "|xba→"
              assert= "|ba→" $ :text sample
              assert= 3 $ count $ :groups sample
              assert= 2 $ :offset sample
              assert= "|xba→" $ :input sample
        'RequestOptions $ %{} 'CodeEntry
          :doc "|Calcit-owned request configuration converted to a JavaScript object only inside an adapter."
          :code $ quote $ defstruct RequestOptions (:method js-ffi.shared/HttpMethod)
            :headers $ Map String String
            :body $ Option String
          :examples $ [] $ quote
            &%{} RequestOptions :method (%:: HttpMethod :get) :headers $ {}
          :schema $ quote StructDef
        'ResponseHost $ %{} 'CodeEntry
          :doc "|External Response capability with metadata and an opaque Promise-like text-body reader consumed by response-text."
          :code $ quote $ deftrait ResponseHost (:status 'Number) (:status-text 'String) (:ok? 'Bool) (:url 'String) (:redirected? 'Bool) (:headers 'js-ffi.shared/HeadersHost) (:body-used? 'Bool)
            .text $ Fn js-ffi.shared/ResponseHost $ -> JsObject
          :examples $ [] $ quote ResponseHost
          :ffi $ {} (:backend :js) (:kind :external-object)
            :names $ {} (:body-used? |bodyUsed) (:ok? |ok) (:redirected? |redirected) (:status-text |statusText)
          :schema $ quote Trait
          :tags $ #{} :ffi :js-host
        'ResponseSnapshot $ %{} 'CodeEntry
          :doc "|Normalized response metadata after a host Response has been inspected and its headers copied."
          :code $ quote $ defstruct ResponseSnapshot (:status Number) (:status-text String) (:ok? Bool) (:url String) (:redirected? Bool)
            :headers $ Map String String
          :examples $ [] $ quote
            &%{} ResponseSnapshot :status 200 :status-text |OK :ok? true :url |https://example.test :redirected? false :headers $ {}
          :schema $ quote StructDef
        'Runtime $ %{} 'CodeEntry
          :doc "|Runtime identity normalized as a Calcit enum instead of an open String."
          :code $ quote $ defenum Runtime (:browser) (:node) (:unknown String)
          :examples $ []
            quote $ %:: Runtime :browser
            quote $ %:: Runtime :unknown |worker
          :schema $ quote EnumDef
        'UrlHost $ %{} 'CodeEntry
          :doc "|External URL-like capability shared by URL and browser Location objects. Fields are read-only in this contract."
          :code $ quote $ deftrait UrlHost (:href 'String) (:protocol 'String) (:host 'String) (:hostname 'String) (:port 'String) (:pathname 'String) (:search 'String) (:hash 'String)
            .to-string $ Fn js-ffi.shared/UrlHost $ -> String
          :examples $ [] $ quote UrlHost
          :ffi $ {} (:backend :js) (:kind :external-object)
            :names $ {} $ :to-string |toString
          :schema $ quote Trait
          :tags $ #{} :ffi :js-host
        'UrlSearchParamsHost $ %{} 'CodeEntry
          :doc "|External URLSearchParams capability. Nullable lookup remains JsNullish<String> until an adapter converts it to Option."
          :code $ quote $ deftrait UrlSearchParamsHost (:size 'Number)
            .get $ Fn js-ffi.shared/UrlSearchParamsHost String $ -> (JsNullish String)
            .has? $ Fn js-ffi.shared/UrlSearchParamsHost String $ -> Bool
            .set! $ Fn js-ffi.shared/UrlSearchParamsHost String String $ -> Unit
            .delete! $ Fn js-ffi.shared/UrlSearchParamsHost String $ -> Unit
            .for-each! $ Fn js-ffi.shared/UrlSearchParamsHost
              Fn String String js-ffi.shared/UrlSearchParamsHost $ -> Unit
              -> Unit
            .to-string $ Fn js-ffi.shared/UrlSearchParamsHost $ -> String
          :examples $ [] $ quote UrlSearchParamsHost
          :ffi $ {} (:backend :js) (:kind :external-object)
            :names $ {} (:delete! |delete) (:for-each! |forEach) (:get |get) (:has? |has) (:set! |set) (:to-string |toString)
          :schema $ quote Trait
          :tags $ #{} :ffi :js-host
        'UrlSnapshot $ %{} 'CodeEntry
          :doc "|Immutable URL fields copied out of a host URL or Location object."
          :code $ quote $ defstruct UrlSnapshot (:href String) (:protocol String) (:host String) (:hostname String) (:port String) (:pathname String) (:search String) (:hash String)
          :examples $ [] $ quote
            &%{} UrlSnapshot :href |https://example.test/a :protocol |https: :host |example.test :hostname |example.test :port | :pathname |/a :search | :hash |
          :schema $ quote StructDef
        'abort! $ %{} 'CodeEntry (:doc "|Abort the controller. Repeated aborts are safe.")
          :code $ quote $ defn abort! (controller) (controller .abort!) &unit
          :ffi $ {} $ :backend :js
          :schema $ quote $ Fn AbortControllerHost (-> Unit) (:features :js-ffi)
        'abort-controller-create $ %{} 'CodeEntry
          :doc "|Construct a native AbortController and retain its typed host identity. Invalid constructor inputs raise host exceptions."
          :code $ quote $ defn abort-controller-create ()
            js-cast (calcit.js/new js/AbortController) AbortControllerHost
          :ffi $ {} $ :backend :js
          :schema $ quote $ Fn (-> AbortControllerHost) (:features :js-ffi)
        'abort-signal $ %{} 'CodeEntry
          :doc "|Return the controller signal, preserving identity."
          :code $ quote $ defn abort-signal (controller)
            let
                result $ controller :signal
              , result
          :ffi $ {} $ :backend :js
          :schema $ quote $ Fn AbortControllerHost (-> AbortSignalHost) (:features :js-ffi)
        'aborted? $ %{} 'CodeEntry (:doc "|Read whether a signal has been aborted.")
          :code $ quote $ defn aborted? (signal)
            let
                result $ signal :aborted
              , result
          :ffi $ {} $ :backend :js
          :schema $ quote $ Fn AbortSignalHost (-> Bool) (:features :js-ffi)
        'base64-decode $ %{} 'CodeEntry
          :doc "|Decode standard Base64 into a UTF-8 String using atob and a fatal TextDecoder; invalid Base64 or invalid UTF-8 raises the host exception."
          :code $ quote $ defn base64-decode (text)
            let
                binary $ contract/expect-string |atob $ js/atob text
                bytes $ js/Uint8Array.from binary $ fn (char _index)
                  fn-type $ Fn JsObject Number
                    -> $ JsNullish JsObject
                    :features :js-ffi
                  js/Reflect.apply js/String.prototype.charCodeAt char $ js/Array.of 0
                decoder $ calcit.js/new js/TextDecoder |utf-8 $ js-object (:fatal true)
              contract/expect-string |TextDecoder.decode $ js/Reflect.apply (js/Reflect.get decoder |decode) decoder $ js/Array.of bytes
          :examples $ [] $ quote (base64-decode |aGVsbG8=)
          :ffi $ {} $ :backend :js
          :schema $ quote $ Fn String (-> String) (:features :js-ffi)
        'base64-encode $ %{} 'CodeEntry
          :doc "|Encode a String as standard padded Base64 over its UTF-8 bytes using TextEncoder."
          :code $ quote $ defn base64-encode (text)
            let
                encoder $ calcit.js/new js/TextEncoder
                bytes $ js/Reflect.apply (js/Reflect.get encoder |encode) encoder $ js/Array.of text
                chars $ js/Array.from bytes $ fn (byte _index)
                  fn-type $ Fn Number Number
                    -> $ JsNullish JsObject
                    :features :js-ffi
                  js/String.fromCharCode byte
                binary $ js/Reflect.apply (js/Reflect.get chars |join) chars $ js/Array.of |
              contract/expect-string |btoa $ js/btoa binary
          :examples $ [] $ quote (base64-encode |hello)
          :ffi $ {} $ :backend :js
          :schema $ quote $ Fn String (-> String) (:features :js-ffi)
        'console-clear! $ %{} 'CodeEntry
          :doc "|Clear the shared console through ConsoleHost.clear."
          :code $ quote $ defn console-clear! ()
            let
                host-console $ console-host
              host-console .clear!
              , &unit
          :schema $ quote $ Fn (-> Unit) (:features :js-ffi)
        'console-error! $ %{} 'CodeEntry
          :doc "|Write one error String to the host console and return Unit in browser or Node."
          :code $ quote $ defn console-error! (message)
            let
                host-console $ console-host
              host-console .error! message
              , &unit
          :examples $ [] $ quote (console-error! |failed)
          :schema $ quote $ Fn String (-> Unit) (:features :js-ffi)
        'console-host $ %{} 'CodeEntry
          :doc "|Return the shared ConsoleHost capability for method-style calls such as (.log! message)."
          :code $ quote $ defn console-host () (js-cast js/console ConsoleHost)
          :schema $ quote $ Fn (-> ConsoleHost) (:features :js-ffi)
        'console-info! $ %{} 'CodeEntry
          :doc "|Write one informational String to the host console and return Unit in browser or Node."
          :code $ quote $ defn console-info! (message)
            let
                host-console $ console-host
              host-console .info! message
            , &unit
          :schema $ quote $ Fn String (-> Unit) (:features :js-ffi)
        'console-log! $ %{} 'CodeEntry
          :doc "|Write one String to the host console and normalize the host undefined return to Unit."
          :code $ quote $ defn console-log! (message)
            let
                host-console $ console-host
              host-console .log! message
              , &unit
          :examples $ [] $ quote (console-log! |ready)
          :schema $ quote $ Fn String (-> Unit) (:features :js-ffi)
        'console-warn! $ %{} 'CodeEntry
          :doc "|Write one warning String to the host console and return Unit in browser or Node."
          :code $ quote $ defn console-warn! (message)
            let
                host-console $ console-host
              host-console .warn! message
              , &unit
          :examples $ [] $ quote (console-warn! |deprecated)
          :schema $ quote $ Fn String (-> Unit) (:features :js-ffi)
        'date-from-ms $ %{} 'CodeEntry
          :doc "|Construct a typed host Date from a finite, in-range Unix timestamp in milliseconds. Invalid timestamps raise a stable FFI contract error."
          :code $ quote $ defn date-from-ms (timestamp)
            if
              and (>= timestamp -8640000000000000) (<= timestamp 8640000000000000)
              let
                  date $ js-cast (calcit.js/new js/Date timestamp) DateHost
                  validated-timestamp $ date .get-time
                if (= validated-timestamp validated-timestamp) date $ raise $ str "|JS FFI contract violation: date-from-ms expected a valid Date timestamp, got " timestamp
              raise $ str "|JS FFI contract violation: date-from-ms expected a finite in-range timestamp, got " timestamp
          :examples $ [] $ quote (date-from-ms 0)
          :ffi $ {} $ :backend :js
          :schema $ quote $ Fn Number (-> DateHost) (:features :js-ffi)
        'date-local-string $ %{} 'CodeEntry
          :doc "|Format a typed host Date using the runtime locale and default formatting options."
          :code $ quote $ defn date-local-string (date) (date .to-locale-string)
          :examples $ [] $ quote
            date-local-string $ date-from-ms 0
          :ffi $ {} $ :backend :js
          :schema $ quote $ Fn DateHost (-> String) (:features :js-ffi)
        'date-now-snapshot $ %{} 'CodeEntry
          :doc "|Create a host Date and immediately normalize it to DateSnapshot in browser or Node."
          :code $ quote $ defn date-now-snapshot ()
            date-snapshot $ js-cast (calcit.js/new js/Date) DateHost
          :examples $ [] $ quote (date-now-snapshot)
          :schema $ quote $ Fn (-> DateSnapshot) (:features :js-ffi)
        'date-snapshot $ %{} 'CodeEntry
          :doc "|Copy a typed host Date into Calcit-owned DateSnapshot data."
          :code $ quote $ defn date-snapshot (date)
            &%{} DateSnapshot :timestamp (date .get-time) :iso $ date .to-iso-string
          :examples $ [] $ quote (date-now-snapshot)
          :schema $ quote $ Fn DateHost (-> DateSnapshot) (:features :js-ffi)
        'decode-uri-component $ %{} 'CodeEntry
          :doc "|Read the native result through a checked primitive boundary. Invalid input may raise a host exception."
          :code $ quote $ defn decode-uri-component (text)
            contract/expect-string |decode-uri-component $ js/decodeURIComponent text
          :ffi $ {} $ :backend :js
          :schema $ quote $ Fn String (-> String) (:features :js-ffi)
        'encode-uri-component $ %{} 'CodeEntry
          :doc "|Read the native result through a checked primitive boundary. Invalid input may raise a host exception."
          :code $ quote $ defn encode-uri-component (text)
            contract/expect-string |encode-uri-component $ js/encodeURIComponent text
          :ffi $ {} $ :backend :js
          :schema $ quote $ Fn String (-> String) (:features :js-ffi)
        'fetch-request $ %{} 'CodeEntry
          :doc "|Await one fetch built from a typed HttpMethod, HeadersHost and optional String body; normalize throws and rejections as Result.err<JsError>."
          :code $ quote $ defn fetch-request (url method headers body)
            fn-type $ Fn String HttpMethod HeadersHost (Option String)
              -> $ Result ResponseHost JsError
              :features :js-ffi
              :async
            let
                method-label $ http-method-label method
              match
                try-js $ response-host $ js-ffi.contract/expect-object |fetch.response
                  calcit.js/js-await $ match body
                    (:some b)
                      js/fetch url $ js-object (:method method-label) (:headers headers) (:body b)
                    (:none)
                      js/fetch url $ js-object (:method method-label) (:headers headers)
                (:ok resp) (Result :ok resp)
                (:err message)
                  Result :err $ normalize-error message
          :schema $ quote $ Fn String HttpMethod HeadersHost (Option String)
            -> $ Result ResponseHost JsError
            :features :js-ffi
        'fetch-response $ %{} 'CodeEntry
          :doc "|Await fetch exactly once and normalize synchronous throws or Promise rejections as Result.err."
          :code $ quote $ defn fetch-response (url)
            fn-type $ Fn String
              -> $ Result ResponseHost JsError
              :features :js-ffi
              :async
            match
              try-js $ response-host $ js-ffi.contract/expect-object |fetch.response
                calcit.js/js-await $ js/fetch url
              (:ok resp) (Result :ok resp)
              (:err message)
                Result :err $ normalize-error message
          :ffi $ {} $ :backend :js
          :schema $ quote $ Fn String
            -> $ Result ResponseHost JsError
            :features :js-ffi
        'headers-append! $ %{} 'CodeEntry
          :doc "|Append a header value using native Headers normalization."
          :code $ quote $ defn headers-append! (value key text) (value .append! key text) &unit
          :ffi $ {} $ :backend :js
          :schema $ quote $ Fn HeadersHost String String (-> Unit) (:features :js-ffi)
        'headers-create $ %{} 'CodeEntry
          :doc "|Construct a native Headers and retain its typed host identity. Invalid constructor inputs raise host exceptions."
          :code $ quote $ defn headers-create ()
            js-cast (calcit.js/new js/Headers) HeadersHost
          :ffi $ {} $ :backend :js
          :schema $ quote $ Fn (-> HeadersHost) (:features :js-ffi)
        'headers-delete! $ %{} 'CodeEntry (:doc "|Remove a key and return Unit.")
          :code $ quote $ defn headers-delete! (value key) (value .delete! key) &unit
          :ffi $ {} $ :backend :js
          :schema $ quote $ Fn HeadersHost String (-> Unit) (:features :js-ffi)
        'headers-get $ %{} 'CodeEntry
          :doc "|Lookup a key; missing values become Option.none."
          :code $ quote $ defn headers-get (value key)
            js-nullish->option $ value .get key
          :ffi $ {} $ :backend :js
          :schema $ quote $ Fn HeadersHost String
            -> $ Option String
            :features :js-ffi
        'headers-has? $ %{} 'CodeEntry (:doc "|Check whether a key exists.")
          :code $ quote $ defn headers-has? (value key) (value .has? key)
          :ffi $ {} $ :backend :js
          :schema $ quote $ Fn HeadersHost String (-> Bool) (:features :js-ffi)
        'headers-set! $ %{} 'CodeEntry (:doc "|Replace the values for a key.")
          :code $ quote $ defn headers-set! (value key text) (value .set! key text) &unit
          :ffi $ {} $ :backend :js
          :schema $ quote $ Fn HeadersHost String String (-> Unit) (:features :js-ffi)
        'http-method-label $ %{} 'CodeEntry
          :doc "|Convert HttpMethod to the uppercase token expected by JavaScript request APIs."
          :code $ quote $ defn http-method-label (method)
            match method
              (:get) |GET
              (:post) |POST
              (:put) |PUT
              (:patch) |PATCH
              (:delete) |DELETE
              (:head) |HEAD
              (:options) |OPTIONS
          :examples $ [] $ quote
            http-method-label $ HttpMethod :post
          :schema $ quote $ Fn HttpMethod (-> String)
        'normalize-error $ %{} 'CodeEntry
          :doc "|Normalize a synchronous throw or Promise rejection into JsError."
          :code $ quote $ defn normalize-error (error)
            let
                name $ match
                  try-js $ let
                      raw-name $ contract/object-field |Error error |name
                    if (js-nullish? raw-name) |Error $ contract/expect-string |Error.name raw-name
                  (:ok value) value
                  (:err _) |Error
                message $ match
                  try-js $ let
                      raw-message $ contract/object-field |Error error |message
                    if (js-nullish? raw-message)
                      contract/expect-string |Error $ js/String error
                      contract/expect-string |Error.message raw-message
                  (:ok value) value
                  (:err _)
                    contract/expect-string |Error $ js/String error
                kind $ match name
                  |TypeError $ JsErrorKind :type-error
                  |RangeError $ JsErrorKind :range-error
                  |NotAllowedError $ JsErrorKind :permission
                  |SecurityError $ JsErrorKind :permission
                  |QuotaExceededError $ JsErrorKind :quota
                  |NetworkError $ JsErrorKind :network
                  |AbortError $ JsErrorKind :abort
                  _ $ JsErrorKind :unknown name
              JsError :kind kind :name name :message message :stack None
          :schema $ quote $ Fn T (-> JsError) (:generics T) (:features :js-ffi)
        'now-ms $ %{} 'CodeEntry
          :doc "|Read the native result through a checked primitive boundary. Invalid input may raise a host exception."
          :code $ quote $ defn now-ms ()
            contract/expect-number |now-ms $ js/Date.now
          :ffi $ {} $ :backend :js
          :schema $ quote $ Fn (-> Number) (:features :js-ffi)
        'performance-now $ %{} 'CodeEntry
          :doc "|Read the native result through a checked primitive boundary. Invalid input may raise a host exception."
          :code $ quote $ defn performance-now ()
            contract/expect-number |performance-now $ js/performance.now
          :ffi $ {} $ :backend :js
          :schema $ quote $ Fn (-> Number) (:features :js-ffi)
        'promise-create $ %{} 'CodeEntry
          :doc "|Create a PromiseHost from an executor with typed resolve and reject callbacks. The host handle does not retain awaited payload evidence; decode observer inputs at the host boundary."
          :code $ quote $ defn promise-create (executor)
            js-cast (calcit.js/new js/Promise executor) PromiseHost
          :schema $ quote $ Fn
            Fn
              Fn T $ -> Unit
              Fn E $ -> Unit
              -> Unit
            -> PromiseHost
            :generics T E
            :features :js-ffi
          :tests $ [] $ %{} 'TestEntry (:name |precise-executor-contract)
            :code $ quote $ let
                _contract $ fn ()
                  fn-type $ Fn (-> PromiseHost) (:features :js-ffi)
                  promise-create $ fn (resolve reject)
                    fn-type $ Fn
                      Fn String $ -> Unit
                      Fn String $ -> Unit
                      -> Unit
                    resolve |checked
                    , &unit
              assert= true true
        'promise-observe! $ %{} 'CodeEntry
          :doc "|Resolve a value through the host Promise queue. Callbacks receive opaque, potentially nullish host values; decode before concrete use. A thrown fulfillment callback is delivered to the rejection callback."
          :code $ quote $ defn promise-observe! (value ready! failed!)
            let
                host $ js-cast (js/Promise.resolve value) 'js-ffi.shared/PromiseHost
                handled $ host .then! ready!
              handled .catch! failed!
              , &unit
          :schema $ quote $ Fn T
            Fn (JsNullish JsObject) (-> Unit) (:features :io :state)
            Fn (JsNullish JsObject) (-> Unit) (:features :io :state)
            -> Unit
            :generics T
            :features :io :js-ffi :state
          :tests $ [] $ %{} 'TestEntry (:name |decoded-callback-contract)
            :code $ quote $ let
                _contract $ fn (host)
                  fn-type $ Fn PromiseHost (-> Unit) (:features :js-ffi :io :state)
                  promise-observe! host
                    fn (raw)
                      fn-type $ Fn (JsNullish JsObject) (-> Unit) (:features :js-ffi)
                      assert= |checked $ contract/expect-string |Promise.payload raw
                      , &unit
                    fn (raw-error)
                      fn-type $ Fn (JsNullish JsObject) (-> Unit) (:features :js-ffi)
                      normalize-error raw-error
                      , &unit
              assert= true true
        'promise? $ %{} 'CodeEntry (:doc "|检测任意类型的值是否符合 Promise 合约；泛型参数保留调用方的静态类型。")
          :code $ quote $ defn promise? (value)
            if (js-nullish? value) false $ match
              js-value:as-object $ js-value:from value
              (:some obj)
                let
                    resolved $ js/Promise.resolve value
                  and
                    = |function $ js/typeof $
                      reflect-host
                      , .get obj |then
                    identical? value resolved
              (:none) false
          :schema $ quote $ Fn T (-> Bool) (:generics T) (:features :js-ffi)
        'queue-microtask! $ %{} 'CodeEntry
          :doc "|Queue a Unit callback in the JavaScript microtask queue."
          :code $ quote $ defn queue-microtask! (callback) (js/queueMicrotask callback) &unit
          :schema $ quote $ Fn
            Fn (-> Unit) (:features :io :js-ffi :state)
            -> Unit
            :features :js-ffi
        'random-uuid $ %{} 'CodeEntry
          :doc "|Return a random RFC 4122 version 4 UUID String from crypto.randomUUID (browsers and Node 19+); a missing crypto host raises the host exception."
          :code $ quote $ defn random-uuid ()
            contract/expect-string |crypto.randomUUID $ js/crypto.randomUUID
          :examples $ [] $ quote (random-uuid)
          :ffi $ {} $ :backend :js
          :schema $ quote $ Fn (-> String) (:features :js-ffi)
        'reflect-host $ %{} 'CodeEntry
          :doc "|Return the typed JsReflectHost capability for global Reflect."
          :code $ quote $ defn reflect-host () (js-cast js/Reflect JsReflectHost)
          :ffi $ {} $ :backend :js
          :schema $ quote $ Fn (-> JsReflectHost) (:features :js-ffi)
        'regex-create $ %{} 'CodeEntry
          :doc "|Construct a native JavaScript RegExp and validate its RegExpHost capability with js-cast. Invalid patterns or flags throw host SyntaxError."
          :code $ quote $ defn regex-create (pattern flags)
            match flags
              (:some f)
                js-cast (calcit.js/new js/RegExp pattern f) 'RegExpHost
              (:none)
                js-cast (calcit.js/new js/RegExp pattern) 'RegExpHost
          :ffi $ {} $ :backend :js
          :schema $ quote $ Fn String (Option String) (-> RegExpHost) (:features :js-ffi)
          :tests $ [] $ %{} 'TestEntry (:name |typed-regexp-contract)
            :code $ quote $ let
                _contract $ fn ()
                  fn-type $ Fn (-> String) (:features :js-ffi)
                  let
                      r1 $ regex-create |a+ None
                      r2 $ regex-create |[a-z]+ $ Some |g
                    if (.-global r2) (.-source r1) (.to-string r2)
              assert= true true
        'regex-match-first $ %{} 'CodeEntry
          :doc "|Return the first native String.match result, or None for no match. Native RegExp flags and lastIndex behavior are preserved."
          :code $ quote $ defn regex-match-first (input regex)
            let
                method $ js/Reflect.get js/String.prototype |match
                result $ js/Reflect.apply method input $ js/Array.of regex
              if (js-nullish? result) None $ Some $ contract/expect-string |String.prototype.match[0]
                (reflect-host) .get (contract/expect-object |String.prototype.match result) 0
          :ffi $ {} $ :backend :js
          :schema $ quote $ Fn String RegExpHost
            -> $ Option String
            :features :js-ffi
        'regex-replace-with $ %{} 'CodeEntry
          :doc "|Replace matches in input using String.prototype.replace via Reflect.apply and a typed RegexMatch callback. Unmatched capture groups are normalized to Option.none, trailing named-group objects are handled, and callback results are checked with expect-string."
          :code $ quote $ defn regex-replace-with (input regex replacer)
            let
                regex-obj $ contract/expect-object |RegExp regex
                exec-fn $ js/Reflect.get js/RegExp.prototype |exec
                slice-fn $ js/Reflect.get js/String.prototype |slice
                is-global? $ contract/expect-bool |RegExp.global $ js/Reflect.get regex-obj |global
                extract-match $ fn (m)
                  fn-type $ Fn JsObject (-> RegexMatch) (:features :js-ffi)
                  let
                      text $ contract/expect-string |RegExp.match $
                        reflect-host
                        , .get m 0
                      offset $ contract/expect-number |RegExp.offset $ js/Reflect.get m |index
                      total $ contract/expect-number |RegExp.length $ js/Reflect.get m |length
                      groups $ map (range 1 total)
                        fn (idx)
                          let
                              item $
                                reflect-host
                                , .get m idx
                            if (js-nullish? item) None $ Some $ contract/expect-string |RegExp.group item
                    RegexMatch :text text :groups groups :offset offset :input input
              if is-global?
                do (js/Reflect.set regex-obj |lastIndex 0)
                  loop
                      acc |
                      cursor 0
                    let
                        m $ js/Reflect.apply exec-fn regex $ js/Array.of input
                      if (js-nullish? m)
                        let
                            tail $ contract/expect-string |String.prototype.slice $ js/Reflect.apply slice-fn input (js/Array.of cursor)
                          str acc tail
                        let
                            rm $ extract-match $ contract/expect-object |RegExp.exec m
                            replacement $ contract/expect-string |RegExp.replacer $ replacer rm
                            offset $ :offset rm
                            text-len $ contract/expect-number |String.length $ js/Reflect.get
                              js/Object $ :text rm
                              , |length
                            prefix $ contract/expect-string |String.prototype.slice $ js/Reflect.apply slice-fn input (js/Array.of cursor offset)
                            next-cursor $ + offset text-len
                          if (= 0 text-len)
                            do
                              js/Reflect.set regex-obj |lastIndex $ + offset 1
                              , &unit
                            , &unit
                          recur (str acc prefix replacement) next-cursor
                let
                    m $ js/Reflect.apply exec-fn regex $ js/Array.of input
                  if (js-nullish? m) input $ let
                      rm $ extract-match $ contract/expect-object |RegExp.exec m
                      replacement $ contract/expect-string |RegExp.replacer $ replacer rm
                      offset $ :offset rm
                      text-len $ contract/expect-number |String.length $ js/Reflect.get
                        js/Object $ :text rm
                        , |length
                      prefix $ contract/expect-string |String.prototype.slice $ js/Reflect.apply slice-fn input (js/Array.of 0 offset)
                      suffix $ contract/expect-string |String.prototype.slice $ js/Reflect.apply slice-fn input
                        js/Array.of $ + offset text-len
                    str prefix replacement suffix
          :ffi $ {} $ :backend :js
          :schema $ quote $ Fn String RegExpHost
            Fn RegexMatch $ -> String
            -> String
            :features :js-ffi
          :tests $ [] $ %{} 'TestEntry (:name |typed-replace-callback-contract)
            :code $ quote $ let
                _contract $ fn ()
                  fn-type $ Fn (-> String) (:features :js-ffi)
                  let
                      re $ regex-create "|([aoeiuü])(ng?)?([→↗↺↘])$" $ Some |g
                    regex-replace-with "|shang→" re $ fn (m)
                      let
                          gs $ :groups m
                        match (nth gs 1)
                          (:some opt)
                            match opt
                              (:some nasal)
                                str (:text m) |: nasal
                              (:none) (:text m)
                          (:none) (:text m)
              assert= true true
        'regex-test? $ %{} 'CodeEntry
          :doc "|Test whether input matches a typed RegExpHost via RegExp.prototype.test. Stateful /g or /y flags follow JavaScript lastIndex semantics."
          :code $ quote $ defn regex-test? (regex input) (regex .test? input)
          :ffi $ {} $ :backend :js
          :schema $ quote $ Fn RegExpHost String (-> Bool) (:features :js-ffi)
          :tests $ [] $ %{} 'TestEntry (:name |typed-test-contract)
            :code $ quote $ let
                _contract $ fn ()
                  fn-type $ Fn (-> Bool) (:features :js-ffi)
                  regex-test? (regex-create |^[a-z]+$ None) |hello
              assert= true true
        'response-host $ %{} 'CodeEntry
          :doc "|Validate a host Response object and expose its typed capability."
          :code $ quote $ defn response-host (value)
            let
                object $ contract/expect-object |Response value
                headers $ contract/expect-object |Response.headers $ contract/object-field |Response object |headers
              contract/expect-number |Response.status $ contract/object-field |Response object |status
              contract/expect-string |Response.statusText $ contract/object-field |Response object |statusText
              contract/expect-bool |Response.ok $ contract/object-field |Response object |ok
              contract/expect-string |Response.url $ contract/object-field |Response object |url
              contract/expect-bool |Response.redirected $ contract/object-field |Response object |redirected
              contract/expect-bool |Response.bodyUsed $ contract/object-field |Response object |bodyUsed
              contract/expect-function |Response.text $ contract/object-field |Response object |text
              contract/expect-function |Response.headers.get $ contract/object-field |Response.headers headers |get
              contract/expect-function |Response.headers.has $ contract/object-field |Response.headers headers |has
              contract/expect-function |Response.headers.set $ contract/object-field |Response.headers headers |set
              contract/expect-function |Response.headers.append $ contract/object-field |Response.headers headers |append
              contract/expect-function |Response.headers.delete $ contract/object-field |Response.headers headers |delete
              js-cast object ResponseHost
          :ffi $ {} $ :backend :js
          :schema $ quote $ Fn (JsNullish JsObject) (-> ResponseHost) (:features :js-ffi)
        'response-json $ %{} 'CodeEntry
          :doc "|Await one response text, parse JSON, and expose the resulting object as Result<JsObject, JsError>."
          :code $ quote $ defn response-json (response)
            fn-type $ Fn ResponseHost
              -> $ Result JsObject JsError
              :features :js-ffi
              :async
            match
              try-js $ let
                  text $ calcit.js/js-await $ response .text
                contract/expect-object |response.json $ js/JSON.parse $ contract/expect-string |response.text text
              (:ok value) (Result :ok value)
              (:err message)
                Result :err $ normalize-error message
          :schema $ quote $ Fn ResponseHost
            -> $ Result JsObject JsError
            :features :js-ffi
        'response-text $ %{} 'CodeEntry
          :doc "|Await Response.text exactly once and normalize synchronous throws or Promise rejections as Result.err."
          :code $ quote $ defn response-text (response)
            fn-type $ Fn ResponseHost
              -> $ Result String JsError
              :features :js-ffi
              :async
            match
              try-js $ contract/expect-string |Response.text $ calcit.js/js-await (response .text)
              (:ok text) (Result :ok text)
              (:err message)
                Result :err $ normalize-error message
          :ffi $ {} $ :backend :js
          :schema $ quote $ Fn ResponseHost
            -> $ Result String JsError
            :features :js-ffi
        'runtime-label $ %{} 'CodeEntry
          :doc "|Convert Runtime to the stable host label used in logs and compatibility checks."
          :code $ quote $ defn runtime-label (runtime)
            match runtime
              (:browser) |browser
              (:node) |node
              (:unknown label) label
          :examples $ [] $ quote
            runtime-label $ Runtime :browser
          :schema $ quote $ Fn Runtime (-> String)
        'search-params->map $ %{} 'CodeEntry
          :doc "|Collect URLSearchParams entries into a Map<String, String>; duplicate keys keep the last value."
          :code $ quote $ defn search-params->map (value)
            let
                result $ ref $ assert-type ({}) (Map String String)
              value .for-each! $ fn (item key _parent) (swap! result assoc key item) &unit
              deref result
          :schema $ quote $ Fn UrlSearchParamsHost
            -> $ Map String String
            :features :js-ffi
        'search-params->pairs $ %{} 'CodeEntry
          :doc "|Collect URLSearchParams entries as a list of [key value] pairs, preserving duplicates and order."
          :code $ quote $ defn search-params->pairs (value)
            let
                result $ ref $ assert-type ([])
                  List $ List String
              value .for-each! $ fn (item key _parent)
                swap! result append $ [] key item
                , &unit
              deref result
          :schema $ quote $ Fn UrlSearchParamsHost
            -> $ List $ List String
            :features :js-ffi
        'search-params-create $ %{} 'CodeEntry
          :doc "|Construct a native URLSearchParams and retain its typed host identity. Invalid constructor inputs raise host exceptions."
          :code $ quote $ defn search-params-create (query)
            js-cast (calcit.js/new js/URLSearchParams query) 'UrlSearchParamsHost
          :ffi $ {} $ :backend :js
          :schema $ quote $ Fn String (-> UrlSearchParamsHost) (:features :js-ffi)
          :tests $ [] $ %{} 'TestEntry (:name |typed-method-consumer)
            :code $ quote $ let
                _contract $ fn ()
                  fn-type $ Fn (-> String) (:features :js-ffi)
                  let
                      params $ search-params-create |page=1
                    params .set! |q |checked
                    params .to-string
              assert= true true
        'search-params-delete! $ %{} 'CodeEntry (:doc "|Remove a key and return Unit.")
          :code $ quote $ defn search-params-delete! (value key) (value .delete! key) &unit
          :ffi $ {} $ :backend :js
          :schema $ quote $ Fn UrlSearchParamsHost String (-> Unit) (:features :js-ffi)
        'search-params-get $ %{} 'CodeEntry
          :doc "|Lookup a key; missing values become Option.none."
          :code $ quote $ defn search-params-get (value key)
            js-nullish->option $ value .get key
          :ffi $ {} $ :backend :js
          :schema $ quote $ Fn UrlSearchParamsHost String
            -> $ Option String
            :features :js-ffi
        'search-params-has? $ %{} 'CodeEntry (:doc "|Check whether a key exists.")
          :code $ quote $ defn search-params-has? (value key) (value .has? key)
          :ffi $ {} $ :backend :js
          :schema $ quote $ Fn UrlSearchParamsHost String (-> Bool) (:features :js-ffi)
        'search-params-set! $ %{} 'CodeEntry (:doc "|Replace the values for a key.")
          :code $ quote $ defn search-params-set! (value key text) (value .set! key text) &unit
          :ffi $ {} $ :backend :js
          :schema $ quote $ Fn UrlSearchParamsHost String String (-> Unit) (:features :js-ffi)
        'search-params-size $ %{} 'CodeEntry (:doc "|Count query entries, including duplicate keys.")
          :code $ quote $ defn search-params-size (value)
            let
                result $ value :size
              , result
          :ffi $ {} $ :backend :js
          :schema $ quote $ Fn UrlSearchParamsHost (-> Number) (:features :js-ffi)
        'search-params-string $ %{} 'CodeEntry
          :doc "|Serialize query parameters with standard percent encoding."
          :code $ quote $ defn search-params-string (value) (value .to-string)
          :ffi $ {} $ :backend :js
          :schema $ quote $ Fn UrlSearchParamsHost (-> String) (:features :js-ffi)
        'url-create $ %{} 'CodeEntry
          :doc "|Construct a native URL with an explicit base and retain its typed host identity. For 1-argument or optional-base URL construction, use url-parse."
          :code $ quote $ defn url-create (input base)
            js-cast (calcit.js/new js/URL input base) UrlHost
          :ffi $ {} $ :backend :js
          :schema $ quote $ Fn String String (-> UrlHost) (:features :js-ffi)
        'url-parse $ %{} 'CodeEntry
          :doc "|Construct a native URL with an optional base (Option String). When base is None or omitted, calls native 1-argument new URL(input); when base is Some, calls native 2-argument new URL(input, base). Preserves native host identity and TypeError exceptions."
          :code $ quote $ defn url-parse (input base)
            match base
              (:some base-url)
                js-cast (calcit.js/new js/URL input base-url) UrlHost
              (:none)
                js-cast (calcit.js/new js/URL input) UrlHost
          :ffi $ {} $ :backend :js
          :schema $ quote $ Fn String (Option String) (-> UrlHost) (:features :js-ffi)
        'url-snapshot $ %{} 'CodeEntry
          :doc "|Copy a URL-like host object into immutable UrlSnapshot data without retaining host identity."
          :code $ quote $ defn url-snapshot (url)
            &%{} UrlSnapshot :href (url :href) :protocol (url :protocol) :host (url :host) :hostname (url :hostname) :port (url :port) :pathname (url :pathname) :search (url :search) :hash $ url :hash
          :examples $ [] $ quote UrlSnapshot
          :schema $ quote $ Fn UrlHost (-> UrlSnapshot) (:features :js-ffi)
      :ns $ %{} 'NsEntry
        :doc "|Shared JavaScript FFI data types, normalized snapshots, and explicit external-object capabilities that work in browser and Node targets."
        :code $ quote $ ns js-ffi.shared
          :require $ js-ffi.contract :as contract
    'js-ffi.typed-arrays $ %{} 'FileEntry
      :defs $ {}
        'ArrayBufferHost $ %{} 'CodeEntry
          :doc "|Same-realm ArrayBuffer host handle for zero-copy GPU and canvas byte buffers."
          :code $ quote $ deftrait ArrayBufferHost (:byte-length 'Number)
            .slice $ Fn js-ffi.typed-arrays/ArrayBufferHost Number Number $ -> js-ffi.typed-arrays/ArrayBufferHost
          :ffi $ {} (:backend :js) (:kind :external-object)
            :names $ {} (:byte-length |byteLength) (:slice |slice)
          :schema $ quote Trait
          :tags $ #{} :ffi :js-host
        'BufferSource $ %{} 'CodeEntry
          :doc "|Zero-copy JS BufferSource input union covering ArrayBufferHost, TypedArray hosts (Float32ArrayHost, Uint8ArrayHost, Uint16ArrayHost, Uint32ArrayHost, Int32ArrayHost), and DataViewHost."
          :code $ quote $ defunion BufferSource ArrayBufferHost Float32ArrayHost Uint8ArrayHost Uint16ArrayHost Uint32ArrayHost Int32ArrayHost DataViewHost
          :ffi $ {} (:backend :js) (:kind :external-union)
          :schema $ quote UnionDef
          :tags $ #{} :ffi :js-host
          :tests $ [] $ %{} 'TestEntry (:name |accepts-all-buffer-source-hosts)
            :code $ quote $ let
                accept $ fn (src)
                  fn-type $ Fn BufferSource (-> Unit) (:features :js-ffi)
                  , &unit
                _contract $ fn (ab f32 u8 u16 u32 i32 dv)
                  fn-type $ Fn ArrayBufferHost Float32ArrayHost Uint8ArrayHost Uint16ArrayHost Uint32ArrayHost Int32ArrayHost DataViewHost (-> Unit) (:features :js-ffi)
                  accept ab
                  accept f32
                  accept u8
                  accept u16
                  accept u32
                  accept i32
                  accept dv
              assert= true true
        'DataViewHost $ %{} 'CodeEntry
          :doc "|Same-realm DataView host handle for heterogeneous little/big-endian uniform and vertex packing."
          :code $ quote $ deftrait DataViewHost (:byte-length 'Number) (:byte-offset 'Number) (:buffer 'js-ffi.typed-arrays/ArrayBufferHost)
            .get-float32 $ Fn js-ffi.typed-arrays/DataViewHost Number Bool $ -> Number
            .set-float32! $ Fn js-ffi.typed-arrays/DataViewHost Number Number Bool $ -> Unit
            .get-uint32 $ Fn js-ffi.typed-arrays/DataViewHost Number Bool $ -> Number
            .set-uint32! $ Fn js-ffi.typed-arrays/DataViewHost Number Number Bool $ -> Unit
            .get-int32 $ Fn js-ffi.typed-arrays/DataViewHost Number Bool $ -> Number
            .set-int32! $ Fn js-ffi.typed-arrays/DataViewHost Number Number Bool $ -> Unit
            .get-uint16 $ Fn js-ffi.typed-arrays/DataViewHost Number Bool $ -> Number
            .set-uint16! $ Fn js-ffi.typed-arrays/DataViewHost Number Number Bool $ -> Unit
            .get-uint8 $ Fn js-ffi.typed-arrays/DataViewHost Number $ -> Number
            .set-uint8! $ Fn js-ffi.typed-arrays/DataViewHost Number Number $ -> Unit
          :ffi $ {} (:backend :js) (:kind :external-object)
            :names $ {} (:buffer |buffer) (:byte-length |byteLength) (:byte-offset |byteOffset) (:get-float32 |getFloat32) (:get-int32 |getInt32) (:get-uint16 |getUint16) (:get-uint32 |getUint32) (:get-uint8 |getUint8) (:set-float32! |setFloat32) (:set-int32! |setInt32) (:set-uint16! |setUint16) (:set-uint32! |setUint32) (:set-uint8! |setUint8)
          :schema $ quote Trait
          :tags $ #{} :ffi :js-host
        'Float32ArrayHost $ %{} 'CodeEntry (:doc "|同 realm Float32Array 宿主句柄，调用方不得把共享内存当稳定快照。")
          :code $ quote $ deftrait Float32ArrayHost (:length 'Number) (:byteLength 'Number) (:byte-length 'Number) (:byte-offset 'Number) (:buffer 'js-ffi.typed-arrays/ArrayBufferHost)
            .subarray $ Fn js-ffi.typed-arrays/Float32ArrayHost Number Number $ -> js-ffi.typed-arrays/Float32ArrayHost
            .slice $ Fn js-ffi.typed-arrays/Float32ArrayHost Number Number $ -> js-ffi.typed-arrays/Float32ArrayHost
            .fill! $ Fn js-ffi.typed-arrays/Float32ArrayHost Number $ -> js-ffi.typed-arrays/Float32ArrayHost
          :ffi $ {} (:backend :js) (:kind :external-object)
            :names $ {} (:buffer |buffer) (:byte-length |byteLength) (:byte-offset |byteOffset) (:fill! |fill) (:slice |slice) (:subarray |subarray)
          :schema $ quote Trait
        'Float32SnapshotHost $ %{} 'CodeEntry (:doc "|不可变不透明快照；由 snapshot-float32 构造，不能直接访问底层数组。")
          :code $ quote $ deftrait Float32SnapshotHost
          :ffi $ {} (:backend :js) (:kind :external-object)
          :schema $ quote Trait
        'Int32ArrayHost $ %{} 'CodeEntry
          :doc "|Same-realm Int32Array host handle for zero-copy signed 32-bit integer buffers."
          :code $ quote $ deftrait Int32ArrayHost (:length 'Number) (:byte-length 'Number) (:byte-offset 'Number) (:buffer 'js-ffi.typed-arrays/ArrayBufferHost)
            .subarray $ Fn js-ffi.typed-arrays/Int32ArrayHost Number Number $ -> js-ffi.typed-arrays/Int32ArrayHost
            .slice $ Fn js-ffi.typed-arrays/Int32ArrayHost Number Number $ -> js-ffi.typed-arrays/Int32ArrayHost
            .fill! $ Fn js-ffi.typed-arrays/Int32ArrayHost Number $ -> js-ffi.typed-arrays/Int32ArrayHost
          :ffi $ {} (:backend :js) (:kind :external-object)
            :names $ {} (:buffer |buffer) (:byte-length |byteLength) (:byte-offset |byteOffset) (:fill! |fill) (:slice |slice) (:subarray |subarray)
          :schema $ quote Trait
          :tags $ #{} :ffi :js-host
        'Uint16ArrayHost $ %{} 'CodeEntry
          :doc "|Same-realm Uint16Array host handle for zero-copy 16-bit index and mesh buffers."
          :code $ quote $ deftrait Uint16ArrayHost (:length 'Number) (:byte-length 'Number) (:byte-offset 'Number) (:buffer 'js-ffi.typed-arrays/ArrayBufferHost)
            .subarray $ Fn js-ffi.typed-arrays/Uint16ArrayHost Number Number $ -> js-ffi.typed-arrays/Uint16ArrayHost
            .slice $ Fn js-ffi.typed-arrays/Uint16ArrayHost Number Number $ -> js-ffi.typed-arrays/Uint16ArrayHost
            .fill! $ Fn js-ffi.typed-arrays/Uint16ArrayHost Number $ -> js-ffi.typed-arrays/Uint16ArrayHost
          :ffi $ {} (:backend :js) (:kind :external-object)
            :names $ {} (:buffer |buffer) (:byte-length |byteLength) (:byte-offset |byteOffset) (:fill! |fill) (:slice |slice) (:subarray |subarray)
          :schema $ quote Trait
          :tags $ #{} :ffi :js-host
        'Uint32ArrayHost $ %{} 'CodeEntry
          :doc "|Same-realm Uint32Array host handle for zero-copy 32-bit index and unsigned integer buffers."
          :code $ quote $ deftrait Uint32ArrayHost (:length 'Number) (:byte-length 'Number) (:byte-offset 'Number) (:buffer 'js-ffi.typed-arrays/ArrayBufferHost)
            .subarray $ Fn js-ffi.typed-arrays/Uint32ArrayHost Number Number $ -> js-ffi.typed-arrays/Uint32ArrayHost
            .slice $ Fn js-ffi.typed-arrays/Uint32ArrayHost Number Number $ -> js-ffi.typed-arrays/Uint32ArrayHost
            .fill! $ Fn js-ffi.typed-arrays/Uint32ArrayHost Number $ -> js-ffi.typed-arrays/Uint32ArrayHost
          :ffi $ {} (:backend :js) (:kind :external-object)
            :names $ {} (:buffer |buffer) (:byte-length |byteLength) (:byte-offset |byteOffset) (:fill! |fill) (:slice |slice) (:subarray |subarray)
          :schema $ quote Trait
          :tags $ #{} :ffi :js-host
        'Uint8ArrayHost $ %{} 'CodeEntry
          :doc "|Same-realm Uint8Array host handle for zero-copy byte and pixel buffers."
          :code $ quote $ deftrait Uint8ArrayHost (:length 'Number) (:byte-length 'Number) (:byte-offset 'Number) (:buffer 'js-ffi.typed-arrays/ArrayBufferHost)
            .subarray $ Fn js-ffi.typed-arrays/Uint8ArrayHost Number Number $ -> js-ffi.typed-arrays/Uint8ArrayHost
            .slice $ Fn js-ffi.typed-arrays/Uint8ArrayHost Number Number $ -> js-ffi.typed-arrays/Uint8ArrayHost
            .fill! $ Fn js-ffi.typed-arrays/Uint8ArrayHost Number $ -> js-ffi.typed-arrays/Uint8ArrayHost
          :ffi $ {} (:backend :js) (:kind :external-object)
            :names $ {} (:buffer |buffer) (:byte-length |byteLength) (:byte-offset |byteOffset) (:fill! |fill) (:slice |slice) (:subarray |subarray)
          :schema $ quote Trait
          :tags $ #{} :ffi :js-host
        'alloc-array-buffer $ %{} 'CodeEntry
          :doc "|Allocate a zero-initialized same-realm ArrayBuffer with a checked nonnegative safe-integer byte length."
          :code $ quote $ defn alloc-array-buffer (byte-length)
            fn-type $ Fn Number (-> ArrayBufferHost) (:features :js-ffi)
            let
                f $ js-cast allocArrayBuffer $ Fn Number (-> js-ffi.typed-arrays/ArrayBufferHost)
              f byte-length
          :ffi $ {} $ :backend :js
          :schema $ quote $ Fn Number (-> ArrayBufferHost) (:features :js-ffi)
        'alloc-float32 $ %{} 'CodeEntry
          :doc "|Allocate a zero-initialized same-realm Float32ArrayHost with a checked nonnegative safe-integer element length."
          :code $ quote $ defn alloc-float32 (length)
            fn-type $ Fn Number (-> Float32ArrayHost) (:features :js-ffi)
            let
                f $ js-cast allocFloat32 $ Fn Number (-> js-ffi.typed-arrays/Float32ArrayHost)
              f length
          :ffi $ {} $ :backend :js
          :schema $ quote $ Fn Number (-> Float32ArrayHost) (:features :js-ffi)
        'alloc-int32 $ %{} 'CodeEntry
          :doc "|Allocate a zero-initialized same-realm Int32ArrayHost with a checked nonnegative safe-integer element length."
          :code $ quote $ defn alloc-int32 (length)
            fn-type $ Fn Number (-> Int32ArrayHost) (:features :js-ffi)
            let
                f $ js-cast allocInt32 $ Fn Number (-> js-ffi.typed-arrays/Int32ArrayHost)
              f length
          :ffi $ {} $ :backend :js
          :schema $ quote $ Fn Number (-> Int32ArrayHost) (:features :js-ffi)
        'alloc-uint16 $ %{} 'CodeEntry
          :doc "|Allocate a zero-initialized same-realm Uint16ArrayHost with a checked nonnegative safe-integer element length."
          :code $ quote $ defn alloc-uint16 (length)
            fn-type $ Fn Number (-> Uint16ArrayHost) (:features :js-ffi)
            let
                f $ js-cast allocUint16 $ Fn Number (-> js-ffi.typed-arrays/Uint16ArrayHost)
              f length
          :ffi $ {} $ :backend :js
          :schema $ quote $ Fn Number (-> Uint16ArrayHost) (:features :js-ffi)
        'alloc-uint32 $ %{} 'CodeEntry
          :doc "|Allocate a zero-initialized same-realm Uint32ArrayHost with a checked nonnegative safe-integer element length."
          :code $ quote $ defn alloc-uint32 (length)
            fn-type $ Fn Number (-> Uint32ArrayHost) (:features :js-ffi)
            let
                f $ js-cast allocUint32 $ Fn Number (-> js-ffi.typed-arrays/Uint32ArrayHost)
              f length
          :ffi $ {} $ :backend :js
          :schema $ quote $ Fn Number (-> Uint32ArrayHost) (:features :js-ffi)
        'alloc-uint8 $ %{} 'CodeEntry
          :doc "|Allocate a zero-initialized same-realm Uint8ArrayHost with a checked nonnegative safe-integer element length."
          :code $ quote $ defn alloc-uint8 (length)
            fn-type $ Fn Number (-> Uint8ArrayHost) (:features :js-ffi)
            let
                f $ js-cast allocUint8 $ Fn Number (-> js-ffi.typed-arrays/Uint8ArrayHost)
              f length
          :ffi $ {} $ :backend :js
          :schema $ quote $ Fn Number (-> Uint8ArrayHost) (:features :js-ffi)
        'array-buffer-byte-length $ %{} 'CodeEntry
          :doc "|Read the byte length of a validated same-realm ArrayBufferHost."
          :code $ quote $ defn array-buffer-byte-length (buffer)
            fn-type $ Fn ArrayBufferHost (-> Number) (:features :js-ffi)
            let
                f $ js-cast arrayBufferByteLength $ Fn js-ffi.typed-arrays/ArrayBufferHost (-> Number)
              f buffer
          :ffi $ {} $ :backend :js
          :schema $ quote $ Fn ArrayBufferHost (-> Number) (:features :js-ffi)
        'data-view $ %{} 'CodeEntry
          :doc "|Create a zero-copy DataViewHost over a bounds-checked byte range of an ArrayBufferHost."
          :code $ quote $ defn data-view (buffer byte-offset byte-length)
            fn-type $ Fn ArrayBufferHost Number Number (-> DataViewHost) (:features :js-ffi)
            let
                f $ js-cast createDataView $ Fn js-ffi.typed-arrays/ArrayBufferHost Number Number (-> js-ffi.typed-arrays/DataViewHost)
              f buffer byte-offset byte-length
          :ffi $ {} $ :backend :js
          :schema $ quote $ Fn ArrayBufferHost Number Number (-> DataViewHost) (:features :js-ffi)
        'float32-array-at $ %{} 'CodeEntry
          :doc "|Bounds-checked zero-copy element read on a mutable Float32ArrayHost."
          :code $ quote $ defn float32-array-at (arr index)
            fn-type $ Fn Float32ArrayHost Number (-> Number) (:features :js-ffi)
            let
                f $ js-cast float32ArrayAt $ Fn js-ffi.typed-arrays/Float32ArrayHost Number (-> Number)
              f arr index
          :ffi $ {} $ :backend :js
          :schema $ quote $ Fn Float32ArrayHost Number (-> Number) (:features :js-ffi)
        'float32-array-set-at! $ %{} 'CodeEntry
          :doc "|Bounds-checked and value-checked in-place element write on a mutable Float32ArrayHost."
          :code $ quote $ defn float32-array-set-at! (arr index value)
            fn-type $ Fn Float32ArrayHost Number Number (-> Unit) (:features :js-ffi)
            let
                f $ js-cast float32ArraySetAt $ Fn js-ffi.typed-arrays/Float32ArrayHost Number Number (-> Unit)
              f arr index value
              , &unit
          :ffi $ {} $ :backend :js
          :schema $ quote $ Fn Float32ArrayHost Number Number (-> Unit) (:features :js-ffi)
        'float32-array-subarray $ %{} 'CodeEntry
          :doc "|Create a bounds-checked zero-copy subarray view [start, end) sharing the same backing ArrayBuffer."
          :code $ quote $ defn float32-array-subarray (arr start end)
            fn-type $ Fn Float32ArrayHost Number Number (-> Float32ArrayHost) (:features :js-ffi)
            let
                f $ js-cast float32ArraySubarray $ Fn js-ffi.typed-arrays/Float32ArrayHost Number Number (-> js-ffi.typed-arrays/Float32ArrayHost)
              f arr start end
          :ffi $ {} $ :backend :js
          :schema $ quote $ Fn Float32ArrayHost Number Number (-> Float32ArrayHost) (:features :js-ffi)
        'float32-at $ %{} 'CodeEntry (:doc "|读取一个有界索引；索引必须为范围内非负安全整数。")
          :code $ quote $ defn float32-at (snapshot index)
            fn-type $ Fn Float32SnapshotHost Number (-> Number) (:features :js-ffi)
            let
                read-at $ js-cast float32At $ Fn js-ffi.typed-arrays/Float32SnapshotHost Number (-> Number)
              read-at snapshot index
          :ffi $ {} $ :backend :js
          :schema $ quote $ Fn Float32SnapshotHost Number (-> Number) (:features :js-ffi)
        'float32-byte-length $ %{} 'CodeEntry (:doc "|读取快照字节数；每个 Float32 元素为四字节。")
          :code $ quote $ defn float32-byte-length (snapshot)
            fn-type $ Fn Float32SnapshotHost (-> Number) (:features :js-ffi)
            let
                read-byte-length $ js-cast float32ByteLength $ Fn js-ffi.typed-arrays/Float32SnapshotHost (-> Number)
              read-byte-length snapshot
          :ffi $ {} $ :backend :js
          :schema $ quote $ Fn Float32SnapshotHost (-> Number) (:features :js-ffi)
        'float32-copy-range $ %{} 'CodeEntry
          :doc "|按元素范围复制快照为新的可变 Float32Array；调用方可缓存用于 Canvas/GPU 上传。"
          :code $ quote $ defn float32-copy-range (snapshot start amount)
            fn-type $ Fn Float32SnapshotHost Number Number (-> Float32ArrayHost) (:features :js-ffi)
            let
                copy-range $ js-cast float32CopyRange $ Fn js-ffi.typed-arrays/Float32SnapshotHost Number Number (-> js-ffi.typed-arrays/Float32ArrayHost)
              copy-range snapshot start amount
          :ffi $ {} $ :backend :js
          :schema $ quote $ Fn Float32SnapshotHost Number Number (-> Float32ArrayHost) (:features :js-ffi)
        'float32-length $ %{} 'CodeEntry (:doc "|读取快照的 Float32 元素数，不暴露原数组。")
          :code $ quote $ defn float32-length (snapshot)
            fn-type $ Fn Float32SnapshotHost (-> Number) (:features :js-ffi)
            let
                read-length $ js-cast float32Length $ Fn js-ffi.typed-arrays/Float32SnapshotHost (-> Number)
              read-length snapshot
          :ffi $ {} $ :backend :js
          :schema $ quote $ Fn Float32SnapshotHost (-> Number) (:features :js-ffi)
        'float32-view $ %{} 'CodeEntry
          :doc "|Create a zero-copy Float32ArrayHost view over an ArrayBufferHost with 4-byte alignment and bounds checks."
          :code $ quote $ defn float32-view (buffer byte-offset length)
            fn-type $ Fn ArrayBufferHost Number Number (-> Float32ArrayHost) (:features :js-ffi)
            let
                f $ js-cast float32View $ Fn js-ffi.typed-arrays/ArrayBufferHost Number Number (-> js-ffi.typed-arrays/Float32ArrayHost)
              f buffer byte-offset length
          :ffi $ {} $ :backend :js
          :schema $ quote $ Fn ArrayBufferHost Number Number (-> Float32ArrayHost) (:features :js-ffi)
        'int32-at $ %{} 'CodeEntry
          :doc "|Bounds-checked zero-copy element read on a mutable Int32ArrayHost."
          :code $ quote $ defn int32-at (arr index)
            fn-type $ Fn Int32ArrayHost Number (-> Number) (:features :js-ffi)
            let
                f $ js-cast int32At $ Fn js-ffi.typed-arrays/Int32ArrayHost Number (-> Number)
              f arr index
          :ffi $ {} $ :backend :js
          :schema $ quote $ Fn Int32ArrayHost Number (-> Number) (:features :js-ffi)
        'int32-set-at! $ %{} 'CodeEntry
          :doc "|Bounds-checked and value-checked in-place element write on a mutable Int32ArrayHost."
          :code $ quote $ defn int32-set-at! (arr index value)
            fn-type $ Fn Int32ArrayHost Number Number (-> Unit) (:features :js-ffi)
            let
                f $ js-cast int32SetAt $ Fn js-ffi.typed-arrays/Int32ArrayHost Number Number (-> Unit)
              f arr index value
              , &unit
          :ffi $ {} $ :backend :js
          :schema $ quote $ Fn Int32ArrayHost Number Number (-> Unit) (:features :js-ffi)
        'int32-subarray $ %{} 'CodeEntry
          :doc "|Create a bounds-checked zero-copy subarray view [start, end) sharing the same backing ArrayBuffer."
          :code $ quote $ defn int32-subarray (arr start end)
            fn-type $ Fn Int32ArrayHost Number Number (-> Int32ArrayHost) (:features :js-ffi)
            let
                f $ js-cast int32Subarray $ Fn js-ffi.typed-arrays/Int32ArrayHost Number Number (-> js-ffi.typed-arrays/Int32ArrayHost)
              f arr start end
          :ffi $ {} $ :backend :js
          :schema $ quote $ Fn Int32ArrayHost Number Number (-> Int32ArrayHost) (:features :js-ffi)
        'int32-view $ %{} 'CodeEntry
          :doc "|Create a zero-copy Int32ArrayHost view over an ArrayBufferHost with 4-byte alignment and bounds checks."
          :code $ quote $ defn int32-view (buffer byte-offset length)
            fn-type $ Fn ArrayBufferHost Number Number (-> Int32ArrayHost) (:features :js-ffi)
            let
                f $ js-cast int32View $ Fn js-ffi.typed-arrays/ArrayBufferHost Number Number (-> js-ffi.typed-arrays/Int32ArrayHost)
              f buffer byte-offset length
          :ffi $ {} $ :backend :js
          :schema $ quote $ Fn ArrayBufferHost Number Number (-> Int32ArrayHost) (:features :js-ffi)
        'snapshot-float32 $ %{} 'CodeEntry
          :doc "|校验并复制 Float32Array 为不可变快照；拒绝非有限值和 SharedArrayBuffer。"
          :code $ quote $ defn snapshot-float32 (source)
            fn-type $ Fn Float32ArrayHost (-> Float32SnapshotHost) (:features :js-ffi)
            let
                snapshot $ js-cast snapshotFloat32 $ Fn js-ffi.typed-arrays/Float32ArrayHost (-> js-ffi.typed-arrays/Float32SnapshotHost)
              snapshot source
          :ffi $ {} $ :backend :js
          :schema $ quote $ Fn Float32ArrayHost (-> Float32SnapshotHost) (:features :js-ffi)
        'uint16-at $ %{} 'CodeEntry
          :doc "|Bounds-checked zero-copy element read on a mutable Uint16ArrayHost."
          :code $ quote $ defn uint16-at (arr index)
            fn-type $ Fn Uint16ArrayHost Number (-> Number) (:features :js-ffi)
            let
                f $ js-cast uint16At $ Fn js-ffi.typed-arrays/Uint16ArrayHost Number (-> Number)
              f arr index
          :ffi $ {} $ :backend :js
          :schema $ quote $ Fn Uint16ArrayHost Number (-> Number) (:features :js-ffi)
        'uint16-set-at! $ %{} 'CodeEntry
          :doc "|Bounds-checked and value-checked in-place element write on a mutable Uint16ArrayHost."
          :code $ quote $ defn uint16-set-at! (arr index value)
            fn-type $ Fn Uint16ArrayHost Number Number (-> Unit) (:features :js-ffi)
            let
                f $ js-cast uint16SetAt $ Fn js-ffi.typed-arrays/Uint16ArrayHost Number Number (-> Unit)
              f arr index value
              , &unit
          :ffi $ {} $ :backend :js
          :schema $ quote $ Fn Uint16ArrayHost Number Number (-> Unit) (:features :js-ffi)
        'uint16-subarray $ %{} 'CodeEntry
          :doc "|Create a bounds-checked zero-copy subarray view [start, end) sharing the same backing ArrayBuffer."
          :code $ quote $ defn uint16-subarray (arr start end)
            fn-type $ Fn Uint16ArrayHost Number Number (-> Uint16ArrayHost) (:features :js-ffi)
            let
                f $ js-cast uint16Subarray $ Fn js-ffi.typed-arrays/Uint16ArrayHost Number Number (-> js-ffi.typed-arrays/Uint16ArrayHost)
              f arr start end
          :ffi $ {} $ :backend :js
          :schema $ quote $ Fn Uint16ArrayHost Number Number (-> Uint16ArrayHost) (:features :js-ffi)
        'uint16-view $ %{} 'CodeEntry
          :doc "|Create a zero-copy Uint16ArrayHost view over an ArrayBufferHost with 2-byte alignment and bounds checks."
          :code $ quote $ defn uint16-view (buffer byte-offset length)
            fn-type $ Fn ArrayBufferHost Number Number (-> Uint16ArrayHost) (:features :js-ffi)
            let
                f $ js-cast uint16View $ Fn js-ffi.typed-arrays/ArrayBufferHost Number Number (-> js-ffi.typed-arrays/Uint16ArrayHost)
              f buffer byte-offset length
          :ffi $ {} $ :backend :js
          :schema $ quote $ Fn ArrayBufferHost Number Number (-> Uint16ArrayHost) (:features :js-ffi)
        'uint32-at $ %{} 'CodeEntry
          :doc "|Bounds-checked zero-copy element read on a mutable Uint32ArrayHost."
          :code $ quote $ defn uint32-at (arr index)
            fn-type $ Fn Uint32ArrayHost Number (-> Number) (:features :js-ffi)
            let
                f $ js-cast uint32At $ Fn js-ffi.typed-arrays/Uint32ArrayHost Number (-> Number)
              f arr index
          :ffi $ {} $ :backend :js
          :schema $ quote $ Fn Uint32ArrayHost Number (-> Number) (:features :js-ffi)
        'uint32-set-at! $ %{} 'CodeEntry
          :doc "|Bounds-checked and value-checked in-place element write on a mutable Uint32ArrayHost."
          :code $ quote $ defn uint32-set-at! (arr index value)
            fn-type $ Fn Uint32ArrayHost Number Number (-> Unit) (:features :js-ffi)
            let
                f $ js-cast uint32SetAt $ Fn js-ffi.typed-arrays/Uint32ArrayHost Number Number (-> Unit)
              f arr index value
              , &unit
          :ffi $ {} $ :backend :js
          :schema $ quote $ Fn Uint32ArrayHost Number Number (-> Unit) (:features :js-ffi)
        'uint32-subarray $ %{} 'CodeEntry
          :doc "|Create a bounds-checked zero-copy subarray view [start, end) sharing the same backing ArrayBuffer."
          :code $ quote $ defn uint32-subarray (arr start end)
            fn-type $ Fn Uint32ArrayHost Number Number (-> Uint32ArrayHost) (:features :js-ffi)
            let
                f $ js-cast uint32Subarray $ Fn js-ffi.typed-arrays/Uint32ArrayHost Number Number (-> js-ffi.typed-arrays/Uint32ArrayHost)
              f arr start end
          :ffi $ {} $ :backend :js
          :schema $ quote $ Fn Uint32ArrayHost Number Number (-> Uint32ArrayHost) (:features :js-ffi)
        'uint32-view $ %{} 'CodeEntry
          :doc "|Create a zero-copy Uint32ArrayHost view over an ArrayBufferHost with 4-byte alignment and bounds checks."
          :code $ quote $ defn uint32-view (buffer byte-offset length)
            fn-type $ Fn ArrayBufferHost Number Number (-> Uint32ArrayHost) (:features :js-ffi)
            let
                f $ js-cast uint32View $ Fn js-ffi.typed-arrays/ArrayBufferHost Number Number (-> js-ffi.typed-arrays/Uint32ArrayHost)
              f buffer byte-offset length
          :ffi $ {} $ :backend :js
          :schema $ quote $ Fn ArrayBufferHost Number Number (-> Uint32ArrayHost) (:features :js-ffi)
        'uint8-at $ %{} 'CodeEntry
          :doc "|Bounds-checked zero-copy element read on a mutable Uint8ArrayHost."
          :code $ quote $ defn uint8-at (arr index)
            fn-type $ Fn Uint8ArrayHost Number (-> Number) (:features :js-ffi)
            let
                f $ js-cast uint8At $ Fn js-ffi.typed-arrays/Uint8ArrayHost Number (-> Number)
              f arr index
          :ffi $ {} $ :backend :js
          :schema $ quote $ Fn Uint8ArrayHost Number (-> Number) (:features :js-ffi)
        'uint8-set-at! $ %{} 'CodeEntry
          :doc "|Bounds-checked and value-checked in-place element write on a mutable Uint8ArrayHost."
          :code $ quote $ defn uint8-set-at! (arr index value)
            fn-type $ Fn Uint8ArrayHost Number Number (-> Unit) (:features :js-ffi)
            let
                f $ js-cast uint8SetAt $ Fn js-ffi.typed-arrays/Uint8ArrayHost Number Number (-> Unit)
              f arr index value
              , &unit
          :ffi $ {} $ :backend :js
          :schema $ quote $ Fn Uint8ArrayHost Number Number (-> Unit) (:features :js-ffi)
        'uint8-subarray $ %{} 'CodeEntry
          :doc "|Create a bounds-checked zero-copy subarray view [start, end) sharing the same backing ArrayBuffer."
          :code $ quote $ defn uint8-subarray (arr start end)
            fn-type $ Fn Uint8ArrayHost Number Number (-> Uint8ArrayHost) (:features :js-ffi)
            let
                f $ js-cast uint8Subarray $ Fn js-ffi.typed-arrays/Uint8ArrayHost Number Number (-> js-ffi.typed-arrays/Uint8ArrayHost)
              f arr start end
          :ffi $ {} $ :backend :js
          :schema $ quote $ Fn Uint8ArrayHost Number Number (-> Uint8ArrayHost) (:features :js-ffi)
        'uint8-view $ %{} 'CodeEntry
          :doc "|Create a zero-copy Uint8ArrayHost view over an ArrayBufferHost with 1-byte alignment and bounds checks."
          :code $ quote $ defn uint8-view (buffer byte-offset length)
            fn-type $ Fn ArrayBufferHost Number Number (-> Uint8ArrayHost) (:features :js-ffi)
            let
                f $ js-cast uint8View $ Fn js-ffi.typed-arrays/ArrayBufferHost Number Number (-> js-ffi.typed-arrays/Uint8ArrayHost)
              f buffer byte-offset length
          :ffi $ {} $ :backend :js
          :schema $ quote $ Fn ArrayBufferHost Number Number (-> Uint8ArrayHost) (:features :js-ffi)
      :ns $ %{} 'NsEntry
        :doc "|跨 Node 与浏览器的 Float32 宿主快照边界；公开入口是 Calcit，JS 文件只保留底层复制和校验。"
        :code $ quote $ ns js-ffi.typed-arrays
          :require $ |@calcit/js-ffi/typed-arrays.mjs :refer $ snapshotFloat32 float32Length float32ByteLength float32At float32CopyRange allocArrayBuffer arrayBufferByteLength createDataView allocFloat32 float32View float32ArrayAt float32ArraySetAt float32ArraySubarray allocUint8 uint8View uint8At uint8SetAt uint8Subarray allocUint16 uint16View uint16At uint16SetAt uint16Subarray allocUint32 uint32View uint32At uint32SetAt uint32Subarray allocInt32 int32View int32At int32SetAt int32Subarray
    'js-ffi.webgpu $ %{} 'FileEntry
      :defs $ {}
        'AdapterHost $ %{} 'CodeEntry
          :doc "|Small browser WebGPU host capability; use the checked public adapters to acquire it."
          :code $ quote $ deftrait AdapterHost
            .request-device $ Fn js-ffi.webgpu/AdapterHost JsObject $ -> (JsPromise js-ffi.webgpu/DeviceHost)
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
            :names $ {} $ :request-device |requestDevice
          :schema $ quote Trait
        'BitFlags $ %{} 'CodeEntry
          :doc "|Shared nominal bitflag operations (.or, .and, .has?, .bits) for strongly-typed WebGPU usage and stage masks."
          :code $ quote $ deftrait BitFlags
            .or $ Fn Self Self $ -> Self
            .and $ Fn Self Self $ -> Self
            .has? $ Fn Self Self $ -> Bool
            .bits $ Fn Self $ -> Number
          :schema $ quote Trait
        'BufferHost $ %{} 'CodeEntry
          :doc "|Small browser WebGPU host capability; use the checked public adapters to acquire it."
          :code $ quote $ deftrait BufferHost
            :size $ JsNullish JsObject
            :usage $ JsNullish JsObject
            .destroy $ Fn js-ffi.webgpu/BufferHost $ -> Unit
            .unmap $ Fn js-ffi.webgpu/BufferHost $ -> Unit
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
            :names $ {}
          :schema $ quote Trait
        'BufferUsage $ %{} 'CodeEntry
          :doc "|Strongly-typed nominal WebGPU GPUBufferUsage bitmask. Combine constants with .or/.and/.has? and extract raw bits with .bits for create-buffer."
          :code $ quote $ defstruct BufferUsage (:bits Number) (:impls BitFlags JsDictScalar)
          :schema $ quote StructDef
          :tests $ [] $ %{} 'TestEntry (:name |bitflag-operations)
            :code $ quote $ let
                combined $ .or buffer-usage-vertex buffer-usage-copy-dst
                all-three $ .or combined buffer-usage-uniform
              assert= 40 $ .bits combined
              assert= 104 $ .bits all-three
              assert= true $ .has? combined buffer-usage-vertex
              assert= true $ .has? combined buffer-usage-copy-dst
              assert= false $ .has? combined buffer-usage-index
              assert= true $ .has? all-three combined
              assert= 32 $ .bits $ .and all-three buffer-usage-vertex
              assert= 1 $ .bits buffer-usage-map-read
              assert= 2 $ .bits buffer-usage-map-write
              assert= 4 $ .bits buffer-usage-copy-src
              assert= 16 $ .bits buffer-usage-index
              assert= 128 $ .bits buffer-usage-storage
        'BufferUsageBitFlags $ %{} 'CodeEntry (:doc "|BitFlags trait implementation for BufferUsage.")
          :code $ quote $ defimpl BufferUsage BitFlags
            .or $ fn (self other)
              fn-type $ Fn BufferUsage BufferUsage $ -> BufferUsage
              BufferUsage :bits $ bit-or (:bits self) (:bits other)
            .and $ fn (self other)
              fn-type $ Fn BufferUsage BufferUsage $ -> BufferUsage
              BufferUsage :bits $ bit-and (:bits self) (:bits other)
            .has? $ fn (self flag)
              fn-type $ Fn BufferUsage BufferUsage $ -> Bool
              =
                bit-and (:bits self) (:bits flag)
                :bits flag
            .bits $ fn (self)
              fn-type $ Fn BufferUsage $ -> Number
              :bits self
          :schema $ quote Impl
        'BufferUsageJsDictScalar $ %{} 'CodeEntry
          :doc "|JsDictScalar trait implementation for BufferUsage, encoding its raw GPUBufferUsage bitmask into JS dictionary fields via to-js-dict."
          :code $ quote $ defimpl BufferUsage JsDictScalar
            .to-js-scalar $ fn (self)
              fn-type $ Fn BufferUsage $ -> JsDictScalarValue
              :bits self
          :schema $ quote Impl
          :tests $ [] $ %{} 'TestEntry (:name |js-dict-scalar-bits)
            :code $ quote $ let
                combined $ .or buffer-usage-vertex buffer-usage-copy-dst
              assert= 40 $ .to-js-scalar combined
        'DeviceHost $ %{} 'CodeEntry
          :doc "|Small browser WebGPU host capability; use the checked public adapters to acquire it."
          :code $ quote $ deftrait DeviceHost
            :lost $ JsPromise JsObject
            :queue $ JsNullish JsObject
            .destroy $ Fn js-ffi.webgpu/DeviceHost $ -> Unit
            .create-buffer $ Fn js-ffi.webgpu/DeviceHost JsObject $ -> (JsNullish JsObject)
            .create-texture $ Fn js-ffi.webgpu/DeviceHost JsObject $ -> (JsNullish JsObject)
            .push-error-scope $ Fn js-ffi.webgpu/DeviceHost String $ -> Unit
            .pop-error-scope $ Fn js-ffi.webgpu/DeviceHost $ ->
              JsPromise $ JsNullish JsObject
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
            :names $ {} (:create-buffer |createBuffer) (:create-texture |createTexture) (:pop-error-scope |popErrorScope) (:push-error-scope |pushErrorScope)
          :schema $ quote Trait
        'DeviceLost $ %{} 'CodeEntry
          :doc "|Copied device-loss reason and message. Unknown future reason strings are preserved."
          :code $ quote $ defstruct DeviceLost (:reason String) (:message String)
          :schema $ quote StructDef
        'GpuHost $ %{} 'CodeEntry
          :doc "|Small browser WebGPU host capability; use the checked public adapters to acquire it."
          :code $ quote $ deftrait GpuHost
            .request-adapter $ Fn js-ffi.webgpu/GpuHost JsObject $ ->
              JsPromise $ JsNullish js-ffi.webgpu/AdapterHost
            .preferred-format $ Fn js-ffi.webgpu/GpuHost $ -> (JsNullish JsObject)
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
            :names $ {} (:preferred-format |getPreferredCanvasFormat) (:request-adapter |requestAdapter)
          :schema $ quote Trait
        'ShaderStage $ %{} 'CodeEntry
          :doc "|Strongly-typed nominal WebGPU GPUShaderStage visibility bitmask. Combine constants with .or/.and/.has? and extract raw bits with .bits."
          :code $ quote $ defstruct ShaderStage (:bits Number) (:impls BitFlags JsDictScalar)
          :schema $ quote StructDef
          :tests $ [] $ %{} 'TestEntry (:name |bitflag-operations)
            :code $ quote $ let
                vf $ .or shader-stage-vertex shader-stage-fragment
                all $ .or vf shader-stage-compute
              assert= 3 $ .bits vf
              assert= 7 $ .bits all
              assert= true $ .has? vf shader-stage-vertex
              assert= true $ .has? vf shader-stage-fragment
              assert= false $ .has? vf shader-stage-compute
              assert= 2 $ .bits $ .and all shader-stage-fragment
              assert= 4 $ .bits shader-stage-compute
        'ShaderStageBitFlags $ %{} 'CodeEntry (:doc "|BitFlags trait implementation for ShaderStage.")
          :code $ quote $ defimpl ShaderStage BitFlags
            .or $ fn (self other)
              fn-type $ Fn ShaderStage ShaderStage $ -> ShaderStage
              ShaderStage :bits $ bit-or (:bits self) (:bits other)
            .and $ fn (self other)
              fn-type $ Fn ShaderStage ShaderStage $ -> ShaderStage
              ShaderStage :bits $ bit-and (:bits self) (:bits other)
            .has? $ fn (self flag)
              fn-type $ Fn ShaderStage ShaderStage $ -> Bool
              =
                bit-and (:bits self) (:bits flag)
                :bits flag
            .bits $ fn (self)
              fn-type $ Fn ShaderStage $ -> Number
              :bits self
          :schema $ quote Impl
        'ShaderStageJsDictScalar $ %{} 'CodeEntry
          :doc "|JsDictScalar trait implementation for ShaderStage, encoding its raw GPUShaderStage bitmask into JS dictionary fields via to-js-dict."
          :code $ quote $ defimpl ShaderStage JsDictScalar
            .to-js-scalar $ fn (self)
              fn-type $ Fn ShaderStage $ -> JsDictScalarValue
              :bits self
          :schema $ quote Impl
          :tests $ [] $ %{} 'TestEntry (:name |js-dict-scalar-bits)
            :code $ quote $ let
                combined $ .or shader-stage-vertex shader-stage-fragment
              assert= 3 $ .to-js-scalar combined
        'TextureDescriptor $ %{} 'CodeEntry
          :doc "|Typed WebGPU texture creation descriptor. Required width, height, format, and usage are validated before calling device.createTexture; omitted optional fields use WebGPU defaults (depthOrArrayLayers defaults to 1)."
          :code $ quote $ defstruct TextureDescriptor (:width Number) (:height Number) (:format String) (:usage Number)
            :depth-or-array-layers $ Option Number
            :mip-level-count $ Option Number
            :sample-count $ Option Number
            :dimension $ Option String
          :schema $ quote StructDef
        'TextureHost $ %{} 'CodeEntry
          :doc "|Small browser WebGPU texture host capability exposing readonly metadata and destroy(); use create-texture to acquire it."
          :code $ quote $ deftrait TextureHost (:width 'Number) (:height 'Number) (:depth-or-array-layers 'Number) (:mip-level-count 'Number) (:sample-count 'Number) (:dimension 'String) (:format 'String) (:usage 'Number)
            .destroy $ Fn js-ffi.webgpu/TextureHost $ -> Unit
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
            :names $ {} (:depth-or-array-layers |depthOrArrayLayers) (:destroy |destroy) (:dimension |dimension) (:format |format) (:height |height) (:mip-level-count |mipLevelCount) (:sample-count |sampleCount) (:usage |usage) (:width |width)
          :schema $ quote Trait
        'TextureUsage $ %{} 'CodeEntry
          :doc "|Strongly-typed nominal WebGPU GPUTextureUsage bitmask. Combine constants with .or/.and/.has? and extract raw bits with .bits for TextureDescriptor."
          :code $ quote $ defstruct TextureUsage (:bits Number) (:impls BitFlags JsDictScalar)
          :schema $ quote StructDef
          :tests $ [] $ %{} 'TestEntry (:name |bitflag-operations)
            :code $ quote $ let
                sampled $ .or texture-usage-copy-dst texture-usage-texture-binding
                rt $ .or sampled texture-usage-render-attachment
              assert= 6 $ .bits sampled
              assert= 22 $ .bits rt
              assert= true $ .has? rt texture-usage-copy-dst
              assert= true $ .has? rt texture-usage-texture-binding
              assert= true $ .has? rt texture-usage-render-attachment
              assert= false $ .has? rt texture-usage-storage-binding
              assert= 4 $ .bits $ .and rt texture-usage-texture-binding
              assert= 1 $ .bits texture-usage-copy-src
              assert= 8 $ .bits texture-usage-storage-binding
        'TextureUsageBitFlags $ %{} 'CodeEntry (:doc "|BitFlags trait implementation for TextureUsage.")
          :code $ quote $ defimpl TextureUsage BitFlags
            .or $ fn (self other)
              fn-type $ Fn TextureUsage TextureUsage $ -> TextureUsage
              TextureUsage :bits $ bit-or (:bits self) (:bits other)
            .and $ fn (self other)
              fn-type $ Fn TextureUsage TextureUsage $ -> TextureUsage
              TextureUsage :bits $ bit-and (:bits self) (:bits other)
            .has? $ fn (self flag)
              fn-type $ Fn TextureUsage TextureUsage $ -> Bool
              =
                bit-and (:bits self) (:bits flag)
                :bits flag
            .bits $ fn (self)
              fn-type $ Fn TextureUsage $ -> Number
              :bits self
          :schema $ quote Impl
        'TextureUsageJsDictScalar $ %{} 'CodeEntry
          :doc "|JsDictScalar trait implementation for TextureUsage, encoding its raw GPUTextureUsage bitmask into JS dictionary fields via to-js-dict."
          :code $ quote $ defimpl TextureUsage JsDictScalar
            .to-js-scalar $ fn (self)
              fn-type $ Fn TextureUsage $ -> JsDictScalarValue
              :bits self
          :schema $ quote Impl
          :tests $ [] $ %{} 'TestEntry (:name |js-dict-scalar-bits)
            :code $ quote $ let
                combined $ .or texture-usage-copy-dst texture-usage-texture-binding
              assert= 6 $ .to-js-scalar combined
        'buffer-size $ %{} 'CodeEntry
          :doc "|Read buffer byte size through a checked host field."
          :code $ quote $ defn buffer-size (buffer) (contract/expect-number |GPUBuffer.size buffer.:size)
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn BufferHost (-> Number) (:features :js-ffi)
        'buffer-usage-copy-dst $ %{} 'CodeEntry
          :doc "|GPUBufferUsage.COPY_DST (0x0008): buffer can be used as a copy destination or queue.writeBuffer target."
          :code $ quote $ def buffer-usage-copy-dst (BufferUsage :bits 8)
          :schema $ quote BufferUsage
        'buffer-usage-copy-src $ %{} 'CodeEntry
          :doc "|GPUBufferUsage.COPY_SRC (0x0004): buffer can be used as a copy source."
          :code $ quote $ def buffer-usage-copy-src (BufferUsage :bits 4)
          :schema $ quote BufferUsage
        'buffer-usage-index $ %{} 'CodeEntry
          :doc "|GPUBufferUsage.INDEX (0x0010): buffer can be bound as an index buffer."
          :code $ quote $ def buffer-usage-index (BufferUsage :bits 16)
          :schema $ quote BufferUsage
        'buffer-usage-map-read $ %{} 'CodeEntry
          :doc "|GPUBufferUsage.MAP_READ (0x0001): buffer can be mapped for reading."
          :code $ quote $ def buffer-usage-map-read (BufferUsage :bits 1)
          :schema $ quote BufferUsage
        'buffer-usage-map-write $ %{} 'CodeEntry
          :doc "|GPUBufferUsage.MAP_WRITE (0x0002): buffer can be mapped for writing."
          :code $ quote $ def buffer-usage-map-write (BufferUsage :bits 2)
          :schema $ quote BufferUsage
        'buffer-usage-storage $ %{} 'CodeEntry
          :doc "|GPUBufferUsage.STORAGE (0x0080): buffer can be bound as a storage buffer."
          :code $ quote $ def buffer-usage-storage (BufferUsage :bits 128)
          :schema $ quote BufferUsage
        'buffer-usage-uniform $ %{} 'CodeEntry
          :doc "|GPUBufferUsage.UNIFORM (0x0040): buffer can be bound as a uniform buffer."
          :code $ quote $ def buffer-usage-uniform (BufferUsage :bits 64)
          :schema $ quote BufferUsage
        'buffer-usage-vertex $ %{} 'CodeEntry
          :doc "|GPUBufferUsage.VERTEX (0x0020): buffer can be bound as a vertex buffer."
          :code $ quote $ def buffer-usage-vertex (BufferUsage :bits 32)
          :schema $ quote BufferUsage
        'copy-external-image-to-texture! $ %{} 'CodeEntry
          :doc "|Upload an ImageHost into a TextureHost through device.queue.copyExternalImageToTexture. Copy width and height must be positive safe integers; WebGPU validation and upload failures propagate natively."
          :code $ quote $ defn copy-external-image-to-texture! (device image texture width height)
            when
              not $ internal/positive-safe-integer? width
              raise |WebGPU.texture.copy-width-must-be-a-positive-safe-integer
            when
              not $ internal/positive-safe-integer? height
              raise |WebGPU.texture.copy-height-must-be-a-positive-safe-integer
            let
                queue $ internal/queue-host device.:queue
              queue .copy-external-image-to-texture (calcit.js/&js-object :source image) (calcit.js/&js-object :texture texture) (calcit.js/&js-object :width width :height height :depthOrArrayLayers 1)
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn DeviceHost browser/ImageHost TextureHost Number Number (-> Unit) (:features :js-ffi)
        'create-buffer $ %{} 'CodeEntry
          :doc "|Create an unmapped buffer. size is bytes; usage is the WebGPU GPUBufferUsage bitmask. Device limits and usage combinations are validated by WebGPU; surround calls with an error scope."
          :code $ quote $ defn create-buffer (device size usage)
            when
              or
                not $ contract/expect-bool |Number.isSafeInteger $ js/Number.isSafeInteger size
                < size 0
              raise |WebGPU.buffer.size-must-be-a-nonnegative-safe-integer
            when
              or
                not $ contract/expect-bool |Number.isSafeInteger $ js/Number.isSafeInteger usage
                <= usage 0
                > usage 1023
              raise |WebGPU.buffer.usage-must-be-a-nonzero-known-bitmask
            internal/buffer-host $ device .create-buffer $ calcit.js/&js-object :size size :usage usage :mappedAtCreation false
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn DeviceHost Number Number (-> BufferHost) (:features :js-ffi)
        'create-texture $ %{} 'CodeEntry
          :doc "|Create a WebGPU texture from a validated TextureDescriptor. Device limits and format/usage combinations are validated by WebGPU; surround calls with an error scope."
          :code $ quote $ defn create-texture (device descriptor)
            let
                width $ :width descriptor
                height $ :height descriptor
                format $ :format descriptor
                usage $ :usage descriptor
                depth $ match (:depth-or-array-layers descriptor)
                  (:some d)
                    do
                      when
                        not $ internal/positive-safe-integer? d
                        raise |WebGPU.texture.depth-or-array-layers-must-be-a-positive-safe-integer
                      , d
                  (:none) 1
                mip-level-count $ match (:mip-level-count descriptor)
                  (:some mip)
                    do
                      when
                        not $ internal/positive-safe-integer? mip
                        raise |WebGPU.texture.mip-level-count-must-be-a-positive-safe-integer
                      Some mip
                  (:none) None
                sample-count $ match (:sample-count descriptor)
                  (:some samples)
                    do
                      when
                        not $ internal/positive-safe-integer? samples
                        raise |WebGPU.texture.sample-count-must-be-a-positive-safe-integer
                      Some samples
                  (:none) None
                dimension $ match (:dimension descriptor)
                  (:some dim)
                    do
                      when
                        not $ or (= dim |1d) (= dim |2d) (= dim |3d)
                        raise |WebGPU.texture.dimension-must-be-1d-2d-or-3d
                      Some dim
                  (:none) None
              when
                not $ internal/positive-safe-integer? width
                raise |WebGPU.texture.width-must-be-a-positive-safe-integer
              when
                not $ internal/positive-safe-integer? height
                raise |WebGPU.texture.height-must-be-a-positive-safe-integer
              when
                = (count format) 0
                raise |WebGPU.texture.format-must-be-a-nonempty-string
              when
                or
                  not $ internal/positive-safe-integer? usage
                  > usage 63
                raise |WebGPU.texture.usage-must-be-a-nonzero-known-bitmask
              let
                  size $ internal/TextureExtent3D :width width :height height :depth-or-array-layers depth
                  js-desc $ to-js-dict $ internal/TextureDescriptorPayload :size size :format format :usage usage :mip-level-count mip-level-count :sample-count sample-count :dimension dimension
                internal/texture-host $ device .create-texture js-desc
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn DeviceHost TextureDescriptor (-> TextureHost) (:features :js-ffi)
        'destroy-buffer! $ %{} 'CodeEntry
          :doc "|Release buffer resources; mapped views are detached by WebGPU."
          :code $ quote $ defn destroy-buffer! (buffer) (buffer .destroy)
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn BufferHost (-> Unit) (:features :js-ffi)
        'destroy-device! $ %{} 'CodeEntry
          :doc "|Destroy a device explicitly. Multiple calls are allowed by WebGPU; later GPU work is invalid."
          :code $ quote $ defn destroy-device! (device) (device .destroy)
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn DeviceHost (-> Unit) (:features :js-ffi)
        'destroy-texture! $ %{} 'CodeEntry
          :doc "|Destroy a texture explicitly. Multiple calls are allowed by WebGPU; later GPU work using the texture is invalid."
          :code $ quote $ defn destroy-texture! (texture) (texture .destroy)
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn TextureHost (-> Unit) (:features :js-ffi)
        'gpu $ %{} 'CodeEntry
          :doc "|Return Option<GpuHost>. Absence (including non-browser/insecure hosts) is none; malformed non-null capabilities raise a contract violation."
          :code $ quote $ defn gpu ()
            if (calcit.js/exists? js/navigator)
              let
                  value $ contract/object-field |navigator js/navigator |gpu
                if (js-nullish? value) None $ Some $ internal/gpu-host value
              , None
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn
            -> $ Option GpuHost
            :features :js-ffi
        'pop-error-scope! $ %{} 'CodeEntry
          :doc "|Pop a scope: none means no captured error; some contains the error message. A rejected pop (such as empty scope stack) goes to failed!."
          :code $ quote $ defn pop-error-scope! (device ready! failed!)
            internal/observe! (device .pop-error-scope)
              fn (value)
                if (js-nullish? value) (ready! None)
                  ready! $ Some $ contract/expect-string |GPUError.message (contract/object-field |GPUError value |message)
              , failed!
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn DeviceHost
            Fn (Option String) (-> Unit)
            Fn String $ -> Unit
            -> Unit
            :features :js-ffi
        'preferred-canvas-format $ %{} 'CodeEntry
          :doc "|Return the browser-preferred canvas format; does not configure a canvas."
          :code $ quote $ defn preferred-canvas-format (gpu)
            contract/expect-string |GPU.getPreferredCanvasFormat $ gpu .preferred-format
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn GpuHost (-> String) (:features :js-ffi)
        'push-validation-scope! $ %{} 'CodeEntry
          :doc "|Push a validation error scope. Pair with pop-error-scope!; scopes belong to the device and are stack ordered."
          :code $ quote $ defn push-validation-scope! (device) (device .push-error-scope |validation)
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn DeviceHost (-> Unit) (:features :js-ffi)
        'queue-on-submitted-work-done! $ %{} 'CodeEntry
          :doc "|Await device.queue.onSubmittedWorkDone once for fence-safe resource release, returning Result<Unit, JsError> and normalizing synchronous throws or rejections into JsError."
          :code $ quote $ defn queue-on-submitted-work-done! (device)
            fn-type $ Fn DeviceHost
              -> $ Result Unit shared/JsError
              :features :js-ffi
              :async
            match
              try-js $ let
                  queue $ internal/queue-host device.:queue
                  promise $ queue .on-submitted-work-done
                internal/promise-host promise
                calcit.js/js-await promise
                , &unit
              (:ok _) (Result :ok &unit)
              (:err message)
                Result :err $ shared/normalize-error message
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn DeviceHost
            -> $ Result Unit shared/JsError
            :features :js-ffi
        'request-adapter! $ %{} 'CodeEntry
          :doc "|Request a default adapter. Callback receives none if unavailable. Promise rejection/decoder failure goes to failed! as String. No Promise is exposed as an adapter."
          :code $ quote $ defn request-adapter! (gpu ready! failed!)
            internal/observe!
              gpu .request-adapter $ calcit.js/&js-object
              fn (value)
                if (js-nullish? value) (ready! None)
                  ready! $ Some $ internal/adapter-host value
              , failed!
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn GpuHost
            Fn (Option AdapterHost) (-> Unit)
            Fn String $ -> Unit
            -> Unit
            :features :js-ffi
        'request-device! $ %{} 'CodeEntry
          :doc "|Request a default device once per adapter. No extra features or limits are requested. Register device loss separately; successful allocation does not imply an indefinitely usable device."
          :code $ quote $ defn request-device! (adapter ready! failed!)
            internal/observe!
              adapter .request-device $ calcit.js/&js-object
              fn (value)
                ready! $ internal/device-host value
              , failed!
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn AdapterHost
            Fn DeviceHost $ -> Unit
            Fn String $ -> Unit
            -> Unit
            :features :js-ffi
        'shader-stage-compute $ %{} 'CodeEntry
          :doc "|GPUShaderStage.COMPUTE (0x4): resource is visible to the compute shader stage."
          :code $ quote $ def shader-stage-compute (ShaderStage :bits 4)
          :schema $ quote ShaderStage
        'shader-stage-fragment $ %{} 'CodeEntry
          :doc "|GPUShaderStage.FRAGMENT (0x2): resource is visible to the fragment shader stage."
          :code $ quote $ def shader-stage-fragment (ShaderStage :bits 2)
          :schema $ quote ShaderStage
        'shader-stage-vertex $ %{} 'CodeEntry
          :doc "|GPUShaderStage.VERTEX (0x1): resource is visible to the vertex shader stage."
          :code $ quote $ def shader-stage-vertex (ShaderStage :bits 1)
          :schema $ quote ShaderStage
        'texture-usage-copy-dst $ %{} 'CodeEntry
          :doc "|GPUTextureUsage.COPY_DST (0x02): texture can be used as a copy destination or upload target."
          :code $ quote $ def texture-usage-copy-dst (TextureUsage :bits 2)
          :schema $ quote TextureUsage
        'texture-usage-copy-src $ %{} 'CodeEntry
          :doc "|GPUTextureUsage.COPY_SRC (0x01): texture can be used as a copy source."
          :code $ quote $ def texture-usage-copy-src (TextureUsage :bits 1)
          :schema $ quote TextureUsage
        'texture-usage-render-attachment $ %{} 'CodeEntry
          :doc "|GPUTextureUsage.RENDER_ATTACHMENT (0x10): texture can be used as a render pass color or depth/stencil attachment."
          :code $ quote $ def texture-usage-render-attachment (TextureUsage :bits 16)
          :schema $ quote TextureUsage
        'texture-usage-storage-binding $ %{} 'CodeEntry
          :doc "|GPUTextureUsage.STORAGE_BINDING (0x08): texture can be bound as a storage texture."
          :code $ quote $ def texture-usage-storage-binding (TextureUsage :bits 8)
          :schema $ quote TextureUsage
        'texture-usage-texture-binding $ %{} 'CodeEntry
          :doc "|GPUTextureUsage.TEXTURE_BINDING (0x04): texture can be bound as a sampled texture."
          :code $ quote $ def texture-usage-texture-binding (TextureUsage :bits 4)
          :schema $ quote TextureUsage
        'watch-device-lost! $ %{} 'CodeEntry
          :doc "|Observe device.lost without retrying or reusing the adapter. Listener lives until the promise settles; no cancellation is provided."
          :code $ quote $ defn watch-device-lost! (device ready! failed!)
            internal/observe! device.:lost
              fn (value)
                ready! $ DeviceLost :reason
                  contract/expect-string |GPUDeviceLostInfo.reason $ contract/object-field |GPUDeviceLostInfo value |reason
                  , :message $ contract/expect-string |GPUDeviceLostInfo.message (contract/object-field |GPUDeviceLostInfo value |message)
              , failed!
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn DeviceHost
            Fn DeviceLost $ -> Unit
            Fn String $ -> Unit
            -> Unit
            :features :js-ffi
      :ns $ %{} 'NsEntry $ :code
        quote $ ns js-ffi.webgpu $ :require (js-ffi.webgpu-internal :as internal) (js-ffi.contract :as contract) (js-ffi.browser :as browser) (js-ffi.shared :as shared)
    'js-ffi.webgpu-capabilities $ %{} 'FileEntry
      :defs $ {}
        'DeviceProbe $ %{} 'CodeEntry (:doc "|能力探测的封闭分支；只有 ready 携带需显式释放的设备句柄。")
          :code $ quote $ defenum DeviceProbe (:ready js-ffi.webgpu-capabilities/ReadyDeviceHost) (:unavailable js-ffi.webgpu-capabilities/ProbeUnavailable) (:failed js-ffi.webgpu-capabilities/ProbeFailure)
          :schema $ quote EnumDef
        'NavigatorHost $ %{} 'CodeEntry (:doc "|浏览器 navigator 或测试宿主；gpu 访问异常由探测函数归入失败阶段。")
          :code $ quote $ deftrait NavigatorHost
            :gpu $ JsNullish JsObject
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
          :schema $ quote Trait
        'ProbeFailure $ %{} 'CodeEntry (:doc "|探测失败阶段和归一化错误消息。")
          :code $ quote $ defstruct ProbeFailure (:stage String) (:message String)
          :schema $ quote StructDef
        'ProbeUnavailable $ %{} 'CodeEntry (:doc "|宿主或 adapter 不可用的阶段。")
          :code $ quote $ defstruct ProbeUnavailable (:stage String)
          :schema $ quote StructDef
        'ReadyDeviceHost $ %{} 'CodeEntry
          :doc "|持有 adapter/device 的 ready 句柄；release 幂等，lost 为诊断 Promise；设备生命周期不属于 Scene IR。"
          :code $ quote $ deftrait ReadyDeviceHost (:adapter 'js-ffi.webgpu/AdapterHost) (:device 'js-ffi.webgpu/DeviceHost) (:format 'String) (:state 'String) (:lost 'js-ffi.shared/PromiseHost)
            .release $ Fn js-ffi.webgpu-capabilities/ReadyDeviceHost $ -> Bool
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
          :schema $ quote Trait
        'probe-device! $ %{} 'CodeEntry
          :doc "|异步探测宿主 GPU，返回封闭的 ready/unavailable/failed 分支；ready 的设备由调用方释放。"
          :code $ quote $ defn probe-device! (navigator-host)
            fn-type $ Fn (JsNullish NavigatorHost) (-> DeviceProbe) (:features :js-ffi) (:async)
            let
                probe $ js-cast probeWebGpuDevice $ Fn (JsNullish js-ffi.webgpu-capabilities/NavigatorHost) (-> JsObject) (:async)
                result $ calcit.js/js-await $ probe navigator-host
                kind $ contract/expect-string |WebGPU.probe.kind $ contract/object-field |WebGPU.probe result |kind
              if (= kind |ready)
                DeviceProbe :ready $ js-cast result ReadyDeviceHost
                if (= kind |unavailable)
                  let
                      stage $ contract/expect-string |WebGPU.probe.stage $ contract/object-field |WebGPU.probe result |stage
                    DeviceProbe :unavailable $ ProbeUnavailable :stage stage
                  if (= kind |failed)
                    let
                        stage $ contract/expect-string |WebGPU.probe.stage $ contract/object-field |WebGPU.probe result |stage
                        message $ contract/expect-string |WebGPU.probe.message $ contract/object-field |WebGPU.probe result |message
                      DeviceProbe :failed $ ProbeFailure :stage stage :message message
                    raise $ str "|Unexpected WebGPU probe kind: " kind
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn (JsNullish NavigatorHost) (-> DeviceProbe) (:features :js-ffi) (:async)
      :ns $ %{} 'NsEntry (:doc "|WebGPU 能力探测、失败阶段与显式设备所有权的 Calcit 公共契约。")
        :code $ quote $ ns js-ffi.webgpu-capabilities
          :require
            |@calcit/js-ffi/webgpu-capabilities.mjs :refer $ probeWebGpuDevice
            js-ffi.contract :as contract
    'js-ffi.webgpu-internal $ %{} 'FileEntry
      :defs $ {}
        'PromiseHost $ %{} 'CodeEntry
          :code $ quote $ deftrait PromiseHost
            .then $ Fn js-ffi.webgpu-internal/PromiseHost
              Fn (JsNullish JsObject) (-> Unit)
              Fn (JsNullish JsObject) (-> Unit)
              -> JsObject
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
          :schema $ quote Trait
        'QueueHost $ %{} 'CodeEntry
          :code $ quote $ deftrait QueueHost
            .copy-external-image-to-texture $ Fn js-ffi.webgpu-internal/QueueHost JsObject JsObject JsObject $ -> Unit
            .on-submitted-work-done $ Fn js-ffi.webgpu-internal/QueueHost $ -> (JsPromise Unit)
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
            :names $ {} (:copy-external-image-to-texture |copyExternalImageToTexture) (:on-submitted-work-done |onSubmittedWorkDone)
          :schema $ quote Trait
        'TextureDescriptorPayload $ %{} 'CodeEntry
          :code $ quote $ defstruct TextureDescriptorPayload (:size TextureExtent3D) (:format String) (:usage Number)
            :mip-level-count $ Option Number
            :sample-count $ Option Number
            :dimension $ Option String
          :schema $ quote StructDef
        'TextureExtent3D $ %{} 'CodeEntry
          :code $ quote $ defstruct TextureExtent3D (:width Number) (:height Number) (:depth-or-array-layers Number)
          :schema $ quote StructDef
        'adapter-host $ %{} 'CodeEntry
          :code $ quote $ defn adapter-host (value)
            let
                object $ contract/expect-object |WebGPU.adapter-host value
              contract/expect-function |WebGPU.adapter-host.requestDevice $ contract/object-field |WebGPU.adapter-host object |requestDevice
              js-cast object 'js-ffi.webgpu/AdapterHost
          :schema $ quote $ Fn (JsNullish JsObject) (-> js-ffi.webgpu/AdapterHost) (:features :js-ffi)
        'buffer-host $ %{} 'CodeEntry
          :code $ quote $ defn buffer-host (value)
            let
                object $ contract/expect-object |WebGPU.buffer-host value
              contract/expect-function |WebGPU.buffer-host.destroy $ contract/object-field |WebGPU.buffer-host object |destroy
              contract/expect-function |WebGPU.buffer-host.unmap $ contract/object-field |WebGPU.buffer-host object |unmap
              unsafe-coerce object 'js-ffi.webgpu/BufferHost
          :schema $ quote $ Fn (JsNullish JsObject) (-> js-ffi.webgpu/BufferHost) (:features :js-ffi)
        'device-host $ %{} 'CodeEntry
          :code $ quote $ defn device-host (value)
            let
                object $ contract/expect-object |WebGPU.device-host value
              contract/expect-function |WebGPU.device-host.destroy $ contract/object-field |WebGPU.device-host object |destroy
              contract/expect-function |WebGPU.device-host.createBuffer $ contract/object-field |WebGPU.device-host object |createBuffer
              contract/expect-function |WebGPU.device-host.createTexture $ contract/object-field |WebGPU.device-host object |createTexture
              contract/expect-function |WebGPU.device-host.pushErrorScope $ contract/object-field |WebGPU.device-host object |pushErrorScope
              contract/expect-function |WebGPU.device-host.popErrorScope $ contract/object-field |WebGPU.device-host object |popErrorScope
              js-cast object 'js-ffi.webgpu/DeviceHost
          :schema $ quote $ Fn (JsNullish JsObject) (-> js-ffi.webgpu/DeviceHost) (:features :js-ffi)
        'error-message $ %{} 'CodeEntry
          :code $ quote $ defn error-message (value)
            match
              try-js $ contract/expect-string |WebGPU.error $ js/String value
              (:ok text) text
              (:err _) |WebGPU.error-unprintable
          :schema $ quote $ Fn T (-> String) (:generics T) (:features :js-ffi)
        'gpu-host $ %{} 'CodeEntry
          :code $ quote $ defn gpu-host (value)
            let
                object $ contract/expect-object |WebGPU.gpu-host value
              contract/expect-function |WebGPU.gpu-host.requestAdapter $ contract/object-field |WebGPU.gpu-host object |requestAdapter
              contract/expect-function |WebGPU.gpu-host.getPreferredCanvasFormat $ contract/object-field |WebGPU.gpu-host object |getPreferredCanvasFormat
              js-cast object 'js-ffi.webgpu/GpuHost
          :schema $ quote $ Fn (JsNullish JsObject) (-> js-ffi.webgpu/GpuHost) (:features :js-ffi)
        'observe! $ %{} 'CodeEntry
          :code $ quote $ defn observe! (promise ready! failed!)
            let
                host $ promise-host promise
              host .then
                fn (value)
                  match
                    try-js $ ready! value
                    (:ok _) &unit
                    (:err message)
                      failed! $ error-message message
                fn (error)
                  failed! $ error-message error
              , &unit
          :schema $ quote $ Fn T
            Fn (JsNullish JsObject) (-> Unit)
            Fn String $ -> Unit
            -> Unit
            :generics T
            :features :js-ffi
        'positive-safe-integer? $ %{} 'CodeEntry
          :code $ quote $ defn positive-safe-integer? (value)
            and
              contract/expect-bool |Number.isSafeInteger $ js/Number.isSafeInteger value
              >= value 1
          :schema $ quote $ Fn Number (-> Bool) (:features :js-ffi)
        'promise-host $ %{} 'CodeEntry
          :code $ quote $ defn promise-host (value)
            let
                object $ contract/expect-object |WebGPU.promise-host value
              contract/expect-function |WebGPU.promise-host.then $ contract/object-field |WebGPU.promise-host object |then
              js-cast object 'js-ffi.webgpu-internal/PromiseHost
          :schema $ quote $ Fn T (-> PromiseHost) (:generics T) (:features :js-ffi)
        'queue-host $ %{} 'CodeEntry
          :code $ quote $ defn queue-host (value)
            let
                object $ contract/expect-object |WebGPU.queue-host value
              contract/expect-function |WebGPU.queue-host.copyExternalImageToTexture $ contract/object-field |WebGPU.queue-host object |copyExternalImageToTexture
              contract/expect-function |WebGPU.queue-host.onSubmittedWorkDone $ contract/object-field |WebGPU.queue-host object |onSubmittedWorkDone
              js-cast object 'js-ffi.webgpu-internal/QueueHost
          :schema $ quote $ Fn (JsNullish JsObject) (-> QueueHost) (:features :js-ffi)
        'texture-host $ %{} 'CodeEntry
          :code $ quote $ defn texture-host (value)
            let
                object $ contract/expect-object |WebGPU.texture-host value
              contract/expect-function |WebGPU.texture-host.destroy $ contract/object-field |WebGPU.texture-host object |destroy
              contract/expect-number |WebGPU.texture-host.width $ contract/object-field |WebGPU.texture-host object |width
              contract/expect-number |WebGPU.texture-host.height $ contract/object-field |WebGPU.texture-host object |height
              contract/expect-number |WebGPU.texture-host.depthOrArrayLayers $ contract/object-field |WebGPU.texture-host object |depthOrArrayLayers
              contract/expect-number |WebGPU.texture-host.mipLevelCount $ contract/object-field |WebGPU.texture-host object |mipLevelCount
              contract/expect-number |WebGPU.texture-host.sampleCount $ contract/object-field |WebGPU.texture-host object |sampleCount
              contract/expect-string |WebGPU.texture-host.dimension $ contract/object-field |WebGPU.texture-host object |dimension
              contract/expect-string |WebGPU.texture-host.format $ contract/object-field |WebGPU.texture-host object |format
              contract/expect-number |WebGPU.texture-host.usage $ contract/object-field |WebGPU.texture-host object |usage
              js-cast object 'js-ffi.webgpu/TextureHost
          :schema $ quote $ Fn (JsNullish JsObject) (-> js-ffi.webgpu/TextureHost) (:features :js-ffi)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns js-ffi.webgpu-internal $ :require (js-ffi.contract :as contract)
