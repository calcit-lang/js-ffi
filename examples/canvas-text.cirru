quote $ defn canvas-text (context text)
  hint-fn $ Fn js-ffi.canvas-batches/CanvasContextHost String (-> Number) (:features :js-ffi)
  context .save!
  calcit.js/js-set context :font "|20px monospace"
  calcit.js/js-set context :text-align |left
  calcit.js/js-set context :text-baseline |alphabetic
  calcit.js/js-set context :direction |ltr
  let
      metrics $ context .measure-text text
      width $ metrics :width
    context .fill-text! text 8 28
    context .restore!
    , width
