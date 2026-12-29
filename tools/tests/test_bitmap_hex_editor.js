#!/usr/bin/env node
'use strict';
const fs = require('fs');
const vm = require('vm');
const assert = require('assert');

const html = fs.readFileSync(require('path').join(__dirname, '..', 'bitmap_hex_editor.html'), 'utf8');
const start = html.indexOf('function encode()');
const end = html.indexOf('function ihex(', start);
assert(start >= 0 && end > start, 'encode() function must exist in the editor');
const encodeSource = html.slice(start, end);

const settings = {
  mode: 'mono', layout: 'row', bitorder: 'msb', threshold: '128',
  endian: 'be', channels: 'rgb'
};
let width = 8, height = 1, pixels = [];
const sandbox = {
  c: { get width() { return width; }, get height() { return height; } },
  $: id => ({ value: settings[id] }),
  getPixels: () => pixels
};
vm.createContext(sandbox);
vm.runInContext(encodeSource + '\nthis.runEncode = encode;', sandbox);
function px(y, r = y, g = y, b = y) { return { y, r, g, b }; }
function run(opts, w, h, data) {
  Object.assign(settings, opts);
  width = w; height = h; pixels = data;
  return Array.from(sandbox.runEncode());
}
const white = () => px(255), black = () => px(0);

assert.deepStrictEqual(run({mode:'mono',layout:'row',bitorder:'msb'},8,1,
  [white(),black(),white(),black(),black(),black(),black(),white()]), [0xa1]);
assert.deepStrictEqual(run({mode:'mono',layout:'row',bitorder:'lsb'},8,1,
  [white(),black(),white(),black(),black(),black(),black(),white()]), [0x85]);

// 8x8: lit pixels at (x=0,y=0), (0,7), and (1,1).
const grid = Array.from({length:64}, (_,i) => black());
grid[0] = white(); grid[7*8] = white(); grid[1*8+1] = white();
assert.deepStrictEqual(run({mode:'mono',layout:'page8',bitorder:'msb'},8,8,grid),
  [0x81,0x40,0,0,0,0,0,0]);
assert.deepStrictEqual(run({mode:'mono',layout:'page8',bitorder:'lsb'},8,8,grid),
  [0x81,0x02,0,0,0,0,0,0]);

// Partial final page: only y=8 exists and is lit.
const partial = Array.from({length:9}, () => black()); partial[8] = white();
assert.deepStrictEqual(run({mode:'mono',layout:'page8',bitorder:'msb'},1,9,partial),
  [0x00,0x80]);

// Gray4 packs first pixel into high nibble for MSB and low nibble for LSB.
assert.deepStrictEqual(run({mode:'gray4',layout:'row',bitorder:'msb'},2,1,[px(255),px(0)]),[0xf0]);
assert.deepStrictEqual(run({mode:'gray4',layout:'row',bitorder:'lsb'},2,1,[px(255),px(0)]),[0x0f]);

// RGB565 red: 0xF800; verify byte order and BGR channel swap.
assert.deepStrictEqual(run({mode:'rgb565',layout:'row',endian:'be',channels:'rgb'},1,1,[px(0,255,0,0)]),[0xf8,0x00]);
assert.deepStrictEqual(run({mode:'rgb565',layout:'row',endian:'le',channels:'rgb'},1,1,[px(0,255,0,0)]),[0x00,0xf8]);
assert.deepStrictEqual(run({mode:'rgb565',layout:'row',endian:'be',channels:'bgr'},1,1,[px(0,255,0,0)]),[0x00,0x1f]);

console.log('Bitmap encoder tests passed.');
