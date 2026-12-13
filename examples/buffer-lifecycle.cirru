quote $ defn buffer-lifecycle (device)
  let
      buffer $ webgpu/create-buffer device 16 8
      size $ match
        try-js $ webgpu/buffer-size buffer
        (:ok value) value
        (:err _)
          do
            webgpu/destroy-buffer! buffer
            raise |WebGPU.buffer-lifecycle.failed-to-read-size
    webgpu/destroy-buffer! buffer
    , size
