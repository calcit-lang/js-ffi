quote $ defn listen (event-name callback)
  browser/add-event-listener! event-name callback
  fn ()
    fn-type $ Fn (-> Unit)
    browser/remove-event-listener! event-name callback
