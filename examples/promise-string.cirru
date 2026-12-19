quote $ defn promise-string (text)
  shared/promise-create $ fn (resolve reject)
    fn-type $ Fn (Fn String (-> Unit)) (Fn String (-> Unit)) (-> Unit)
    resolve text
    , &unit
