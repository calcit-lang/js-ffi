import * as gpu from '../js-out/js-ffi.webgpu.mjs';
import * as internal from '../js-out/js-ffi.webgpu-internal.mjs';
import { buffer_lifecycle } from '../js-out/js-ffi.webgpu-example.mjs';
import { option_$o_none_$q_ as isNone, option_$o_unwrap as unwrap } from '../js-out/calcit.core.mjs';
import { $noneVal, $some } from '../js-out/$runtime.mjs';

const Some = $some;
const None = $noneVal();
const isOk = value => value?.tag === 'ok';
const isErr = value => value?.tag === 'err';

// Deterministic boundary tests, not a substitute for a real GPU smoke test.
export async function testWebGpu(a) {
  const descriptorBefore = Object.getOwnPropertyDescriptor(navigator, 'gpu');
  try {
    Object.defineProperty(navigator, 'gpu', {configurable: true, value: undefined});
    a.equal(isNone(gpu.gpu()), true);
    Object.defineProperty(navigator, 'gpu', {configurable: true, value: {}});
    a.throws(() => gpu.gpu(), /WebGPU/);
  } finally {
    if (descriptorBefore) Object.defineProperty(navigator, 'gpu', descriptorBefore);
    else delete navigator.gpu;
  }
  const result = invoke => new Promise((resolve, reject) => invoke(value => { resolve(value); }, message => { reject(new Error(message)); }));
  const failure = invoke => new Promise((resolve, reject) => invoke(() => { reject(new Error('Unexpected success')); }, message => { resolve(message); }));
  for (const decode of [internal.gpu_host, internal.adapter_host, internal.device_host, internal.buffer_host, internal.texture_host, internal.queue_host, internal.promise_host]) {
    a.throws(() => decode(null), /WebGPU/);
    a.throws(() => decode({}), /WebGPU/);
  }
  let destroyedDevice = 0, destroyedBuffer = 0, destroyedTexture = 0, descriptor, textureDescriptor, pushed, copiedArgs, workDoneCalls = 0;
  const buffer = { size: 16, usage: 8, destroy() { a.equal(this, buffer); destroyedBuffer++; }, unmap() {} };
  const texture = {
    width: 16,
    height: 8,
    depthOrArrayLayers: 1,
    mipLevelCount: 1,
    sampleCount: 1,
    dimension: '2d',
    format: 'rgba8unorm',
    usage: 6,
    destroy() { a.equal(this, texture); destroyedTexture++; },
  };
  const queue = {
    copyExternalImageToTexture(source, destination, copySize) {
      a.equal(this, queue);
      copiedArgs = { source, destination, copySize };
    },
    onSubmittedWorkDone() {
      a.equal(this, queue);
      workDoneCalls++;
      return Promise.resolve();
    },
  };
  const device = {
    lost: Promise.resolve({reason: 'destroyed', message: 'explicit cleanup'}),
    queue,
    destroy() { a.equal(this, device); destroyedDevice++; },
    createBuffer(value) {
      a.equal(this, device);
      if (destroyedDevice) throw new Error('Test device is destroyed');
      descriptor = value;
      return buffer;
    },
    createTexture(value) {
      a.equal(this, device);
      if (destroyedDevice) throw new Error('Test device is destroyed');
      textureDescriptor = value;
      return texture;
    },
    pushErrorScope(filter) { a.equal(this, device); pushed = filter; },
    popErrorScope() { a.equal(this, device); return Promise.resolve(null); },
  };
  const adapter = { requestDevice(options) { a.equal(this, adapter); a.equal(Object.keys(options).length, 0); return Promise.resolve(device); } };
  const host = {
    requestAdapter(options) { a.equal(this, host); a.equal(Object.keys(options).length, 0); return Promise.resolve(adapter); },
    getPreferredCanvasFormat() { a.equal(this, host); return 'bgra8unorm'; },
  };
  a.equal(internal.gpu_host(host), host);
  for (const [decode, object, members] of [
    [internal.gpu_host, host, ['requestAdapter', 'getPreferredCanvasFormat']],
    [internal.adapter_host, adapter, ['requestDevice']],
    [internal.device_host, device, ['destroy', 'createBuffer', 'createTexture', 'pushErrorScope', 'popErrorScope']],
    [internal.buffer_host, buffer, ['destroy', 'unmap']],
    [internal.texture_host, texture, ['destroy', 'width', 'height', 'depthOrArrayLayers', 'mipLevelCount', 'sampleCount', 'dimension', 'format', 'usage']],
    [internal.queue_host, queue, ['copyExternalImageToTexture', 'onSubmittedWorkDone']],
    [internal.promise_host, {then() {}}, ['then']],
  ]) {
    for (const member of members) a.throws(() => decode({...object, [member]: typeof object[member] === 'number' ? 'bad' : 42}), /WebGPU/);
  }
  a.throws(() => gpu.request_device_$x_({requestDevice: () => { throw new Error('sync failure'); }}, () => {}, () => {}), /sync failure/);
  a.throws(() => gpu.request_device_$x_({requestDevice: () => ({})}, () => {}, () => {}), /WebGPU/);
  let synchronous = true;
  await new Promise((resolve, reject) => {
    a.equal(gpu.request_adapter_$x_(host, () => { a.equal(synchronous, false); resolve(); }, reject), undefined);
    synchronous = false;
  });
  a.equal(gpu.preferred_canvas_format(host), 'bgra8unorm');
  a.equal(unwrap(await result((ok, fail) => gpu.request_adapter_$x_(host, ok, fail))), adapter);
  a.equal(await result((ok, fail) => gpu.request_device_$x_(adapter, ok, fail)), device);
  a.equal(isNone(await result((ok, fail) => gpu.request_adapter_$x_({...host, requestAdapter: () => Promise.resolve(null)}, ok, fail))), true);
  a.equal((await failure((ok, fail) => gpu.request_device_$x_({requestDevice: () => Promise.reject(new Error('denied'))}, ok, fail))).includes('denied'), true);
  for (const reason of [Object.create(null), {toString() { throw new Error('conversion failed'); }}]) {
    let calls = 0;
    a.equal(await failure((ok, fail) => gpu.request_device_$x_({requestDevice: () => Promise.reject(reason)}, ok, message => { calls++; fail(message); })), 'WebGPU.error-unprintable');
    a.equal(calls, 1);
  }
  a.equal((await failure((ok, fail) => gpu.request_device_$x_({requestDevice: () => Promise.resolve({})}, ok, fail))).includes('WebGPU'), true);
  a.equal(gpu.create_buffer(device, 16, 8), buffer);
  a.equal(descriptor.size, 16);
  a.equal(descriptor.usage, 8);
  a.equal(descriptor.mappedAtCreation, false);
  for (const size of [-1, 0.5, NaN, Infinity, Number.MAX_SAFE_INTEGER + 1]) a.throws(() => gpu.create_buffer(device, size, 8), /size/);
  for (const usage of [0, -1, 0.5, NaN, Infinity, 1024]) a.throws(() => gpu.create_buffer(device, 16, usage), /usage/);
  a.equal(gpu.buffer_size(buffer), 16);
  a.throws(() => gpu.buffer_size({...buffer, size: '16'}), /GPUBuffer.size/);
  a.equal(gpu.push_validation_scope_$x_(device), undefined);
  a.equal(pushed, 'validation');
  a.equal(isNone(await result((ok, fail) => gpu.pop_error_scope_$x_(device, ok, fail))), true);
  a.equal(unwrap(await result((ok, fail) => gpu.pop_error_scope_$x_({...device, popErrorScope: () => Promise.resolve({message: 'bad buffer'})}, ok, fail))), 'bad buffer');
  a.equal((await failure((ok, fail) => gpu.pop_error_scope_$x_({...device, popErrorScope: () => Promise.reject(new Error('empty stack'))}, ok, fail))).includes('empty stack'), true);
  const lost = await result((ok, fail) => gpu.watch_device_lost_$x_(device, ok, fail));
  a.equal(lost.reason, 'destroyed');
  a.equal(lost.message, 'explicit cleanup');
  a.equal((await failure((ok, fail) => gpu.watch_device_lost_$x_({...device, lost: Promise.resolve({reason: 42})}, ok, fail))).includes('GPUDeviceLostInfo'), true);
  a.equal(gpu.destroy_buffer_$x_(buffer), undefined);
  a.equal(destroyedBuffer, 1);

  // Texture creation, external image upload, queue fence, and idempotent destroy.
  const baseTexDesc = {
    width: 16,
    height: 8,
    format: 'rgba8unorm',
    usage: 6,
    'depth-or-array-layers': None,
    'mip-level-count': None,
    'sample-count': None,
    dimension: None,
  };
  const createdTexture = gpu.create_texture(device, baseTexDesc);
  a.equal(createdTexture, texture);
  a.equal(textureDescriptor.size.width, 16);
  a.equal(textureDescriptor.size.height, 8);
  a.equal(textureDescriptor.size.depthOrArrayLayers, 1);
  a.equal(textureDescriptor.format, 'rgba8unorm');
  a.equal(textureDescriptor.usage, 6);
  a.equal('mipLevelCount' in textureDescriptor, false);
  a.equal('sampleCount' in textureDescriptor, false);
  a.equal('dimension' in textureDescriptor, false);
  a.equal(createdTexture.width, 16);
  a.equal(createdTexture.height, 8);
  a.equal(createdTexture.format, 'rgba8unorm');

  const fullTexDesc = {
    width: 32,
    height: 16,
    format: 'rgba8unorm',
    usage: 6,
    'depth-or-array-layers': Some(2),
    'mip-level-count': Some(3),
    'sample-count': Some(1),
    dimension: Some('2d'),
  };
  a.equal(gpu.create_texture(device, fullTexDesc), texture);
  a.equal(textureDescriptor.size.depthOrArrayLayers, 2);
  a.equal(textureDescriptor.mipLevelCount, 3);
  a.equal(textureDescriptor.sampleCount, 1);
  a.equal(textureDescriptor.dimension, '2d');

  for (const bad of [0, -1, 0.5, NaN, Infinity]) {
    a.throws(() => gpu.create_texture(device, { ...baseTexDesc, width: bad }), /width/);
    a.throws(() => gpu.create_texture(device, { ...baseTexDesc, height: bad }), /height/);
    a.throws(() => gpu.create_texture(device, { ...baseTexDesc, 'depth-or-array-layers': Some(bad) }), /depth-or-array-layers/);
    a.throws(() => gpu.create_texture(device, { ...baseTexDesc, 'mip-level-count': Some(bad) }), /mip-level-count/);
    a.throws(() => gpu.create_texture(device, { ...baseTexDesc, 'sample-count': Some(bad) }), /sample-count/);
  }
  a.throws(() => gpu.create_texture(device, { ...baseTexDesc, format: '' }), /format/);
  for (const usage of [0, -1, 0.5, NaN, Infinity, 64]) {
    a.throws(() => gpu.create_texture(device, { ...baseTexDesc, usage }), /usage/);
  }
  a.throws(() => gpu.create_texture(device, { ...baseTexDesc, dimension: Some('4d') }), /dimension/);

  const fakeImage = { naturalWidth: 16, naturalHeight: 8, src: 'data:image/png;base64,AA==', decode: () => Promise.resolve() };
  a.equal(gpu.copy_external_image_to_texture_$x_(device, fakeImage, createdTexture, 16, 8), undefined);
  a.equal(copiedArgs.source.source, fakeImage);
  a.equal(copiedArgs.destination.texture, createdTexture);
  a.equal(copiedArgs.copySize.width, 16);
  a.equal(copiedArgs.copySize.height, 8);
  a.equal(copiedArgs.copySize.depthOrArrayLayers, 1);

  for (const bad of [0, -2, 1.5, NaN, Infinity]) {
    a.throws(() => gpu.copy_external_image_to_texture_$x_(device, fakeImage, createdTexture, bad, 8), /copy-width/);
    a.throws(() => gpu.copy_external_image_to_texture_$x_(device, fakeImage, createdTexture, 16, bad), /copy-height/);
  }
  a.throws(() => gpu.copy_external_image_to_texture_$x_({ ...device, queue: { ...queue, copyExternalImageToTexture() { throw new Error('upload failed'); } } }, fakeImage, createdTexture, 16, 8), /upload failed/);
  a.throws(() => gpu.copy_external_image_to_texture_$x_({ ...device, queue: null }, fakeImage, createdTexture, 16, 8), /WebGPU\.queue-host/);

  const workDoneOk = await gpu.queue_on_submitted_work_done_$x_(device);
  a.equal(isOk(workDoneOk), true);
  a.equal(workDoneCalls, 1);
  const workDoneRejected = await gpu.queue_on_submitted_work_done_$x_({ ...device, queue: { ...queue, onSubmittedWorkDone: () => Promise.reject(new Error('queue lost')) } });
  a.equal(isErr(workDoneRejected), true);
  a.equal(workDoneRejected.fields[0].message.includes('queue lost'), true);
  const workDoneBadPromise = await gpu.queue_on_submitted_work_done_$x_({ ...device, queue: { ...queue, onSubmittedWorkDone: () => ({}) } });
  a.equal(isErr(workDoneBadPromise), true);

  a.equal(gpu.destroy_texture_$x_(createdTexture), undefined);
  a.equal(gpu.destroy_texture_$x_(createdTexture), undefined);
  a.equal(destroyedTexture, 2);

  a.equal(buffer_lifecycle(device), 16);
  a.equal(destroyedBuffer, 2);
  for (const badSize of ['invalid', () => { throw new Error('size getter failed'); }]) {
    let released = 0;
    const broken = {get size() { return typeof badSize === 'function' ? badSize() : badSize; }, destroy() { released++; }, unmap() {}};
    a.throws(() => buffer_lifecycle({...device, createBuffer: () => broken}), /failed-to-read-size/);
    a.equal(released, 1);
  }
  a.equal(gpu.destroy_device_$x_(device), undefined);
  a.equal(destroyedDevice, 1);
  a.throws(() => buffer_lifecycle(device), /device is destroyed/);

  // Nominal WebGPU bitflag structs and constants
  a.equal(gpu.buffer_usage_map_read.bits, 1);
  a.equal(gpu.buffer_usage_map_write.bits, 2);
  a.equal(gpu.buffer_usage_copy_src.bits, 4);
  a.equal(gpu.buffer_usage_copy_dst.bits, 8);
  a.equal(gpu.buffer_usage_index.bits, 16);
  a.equal(gpu.buffer_usage_vertex.bits, 32);
  a.equal(gpu.buffer_usage_uniform.bits, 64);
  a.equal(gpu.buffer_usage_storage.bits, 128);
  a.equal(gpu.texture_usage_copy_src.bits, 1);
  a.equal(gpu.texture_usage_copy_dst.bits, 2);
  a.equal(gpu.texture_usage_texture_binding.bits, 4);
  a.equal(gpu.texture_usage_storage_binding.bits, 8);
  a.equal(gpu.texture_usage_render_attachment.bits, 16);
  a.equal(gpu.shader_stage_vertex.bits, 1);
  a.equal(gpu.shader_stage_fragment.bits, 2);
  a.equal(gpu.shader_stage_compute.bits, 4);

  const combinedBuf = gpu.BufferUsageBitFlags$impl$or(gpu.buffer_usage_vertex, gpu.buffer_usage_copy_dst);
  a.equal(gpu.BufferUsageBitFlags$impl$bits(combinedBuf), 40);
  a.equal(gpu.BufferUsageBitFlags$impl$has$q(combinedBuf, gpu.buffer_usage_vertex), true);
  a.equal(gpu.BufferUsageBitFlags$impl$has$q(combinedBuf, gpu.buffer_usage_copy_dst), true);
  a.equal(gpu.BufferUsageBitFlags$impl$has$q(combinedBuf, gpu.buffer_usage_index), false);
  a.equal(gpu.BufferUsageBitFlags$impl$bits(gpu.BufferUsageBitFlags$impl$and(combinedBuf, gpu.buffer_usage_vertex)), 32);

  const combinedTex = gpu.TextureUsageBitFlags$impl$or(
    gpu.TextureUsageBitFlags$impl$or(gpu.texture_usage_copy_dst, gpu.texture_usage_texture_binding),
    gpu.texture_usage_render_attachment,
  );
  a.equal(gpu.TextureUsageBitFlags$impl$bits(combinedTex), 22);
  a.equal(gpu.TextureUsageBitFlags$impl$has$q(combinedTex, gpu.texture_usage_render_attachment), true);
  a.equal(gpu.TextureUsageBitFlags$impl$has$q(combinedTex, gpu.texture_usage_storage_binding), false);
  a.equal(gpu.TextureUsageBitFlags$impl$bits(gpu.TextureUsageBitFlags$impl$and(combinedTex, gpu.texture_usage_texture_binding)), 4);

  const combinedStage = gpu.ShaderStageBitFlags$impl$or(gpu.shader_stage_vertex, gpu.shader_stage_fragment);
  a.equal(gpu.ShaderStageBitFlags$impl$bits(combinedStage), 3);
  a.equal(gpu.ShaderStageBitFlags$impl$has$q(combinedStage, gpu.shader_stage_vertex), true);
  a.equal(gpu.ShaderStageBitFlags$impl$has$q(combinedStage, gpu.shader_stage_compute), false);
  a.equal(gpu.ShaderStageBitFlags$impl$bits(gpu.ShaderStageBitFlags$impl$and(combinedStage, gpu.shader_stage_fragment)), 2);
}

export async function smokeWebGpu(a) {
  const available = gpu.gpu();
  if (isNone(available)) return 'SKIP: navigator.gpu unavailable';
  const request = invoke => new Promise((resolve, reject) => invoke(value => { resolve(value); }, message => { reject(new Error(message)); }));
  const adapter = await request((ok, fail) => gpu.request_adapter_$x_(unwrap(available), ok, fail));
  if (isNone(adapter)) return 'SKIP: no WebGPU adapter';
  const device = await request((ok, fail) => gpu.request_device_$x_(unwrap(adapter), ok, fail));
  try {
    gpu.push_validation_scope_$x_(device);
    const buffer = gpu.create_buffer(device, 16, GPUBufferUsage.COPY_DST);
    try { a.equal(gpu.buffer_size(buffer), 16); }
    finally { gpu.destroy_buffer_$x_(buffer); }
    const texture = gpu.create_texture(device, {
      width: 2,
      height: 2,
      format: 'rgba8unorm',
      usage: GPUTextureUsage.COPY_DST | GPUTextureUsage.TEXTURE_BINDING | GPUTextureUsage.RENDER_ATTACHMENT,
      'depth-or-array-layers': None,
      'mip-level-count': None,
      'sample-count': None,
      dimension: None,
    });
    try {
      a.equal(texture.width, 2);
      a.equal(texture.height, 2);
      a.equal(texture.format, 'rgba8unorm');
      const img = new Image();
      img.src = 'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAIAAAACCAYAAABytg0kAAAAEklEQVR42mP8z8BQz0AEYBxVSF+FABJADveWkH6oAAAAAElFTkSuQmCC';
      await img.decode();
      gpu.copy_external_image_to_texture_$x_(device, img, texture, 2, 2);
      a.equal(isOk(await gpu.queue_on_submitted_work_done_$x_(device)), true);
    } finally {
      gpu.destroy_texture_$x_(texture);
      gpu.destroy_texture_$x_(texture);
    }
    a.equal(isNone(await request((ok, fail) => gpu.pop_error_scope_$x_(device, ok, fail))), true);
  } finally { gpu.destroy_device_$x_(device); }
  return 'PASS: native WebGPU device/buffer/texture/error scope';
}
