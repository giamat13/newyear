// Generate the compatibility table from the same SDK profiles used for packaging.
// Optionally verify an extracted package manifest against every included part number.
const fs = require('node:fs');
const path = require('node:path');
const assert = require('node:assert/strict');
const dir = process.argv[2] || path.join(process.env.APPDATA,'Garmin','ConnectIQ','Devices');
const read = name=>fs.readFileSync(name,'utf8');
const ids=Array.from(read('manifest.xml').matchAll(/<iq:product id="([^"]+)"/g), m=>m[1]);
const lines=['# Watch targets','',
  'These are Connect IQ build targets. A single target can cover several models or regional variants. Use the ID in the build command in the [README](../README.md).','',
  '| Watch family | Device ID | Screen | Display |',
  '| --- | --- | --- | --- |'];
const parts = new Set();
for(const id of ids){
  const d=JSON.parse(read(path.join(dir,id,'compiler.json')));
  assert.equal(d.deviceId,id);
  assert.ok(d.appTypes.some(a=>a.type==='watchApp'),id);
  for (const part of d.partNumbers) parts.add(part.number);
  const name=d.displayName.replace(/[®™]/g,'').replaceAll('|','/');
  const size=d.deviceFamily.split('-').pop().replace('x',' × ');
  const type=d.bitsPerPixel===1?'Monochrome':d.displayType.toUpperCase();
  lines.push('| '+name+' | `'+id+'` | '+size+' | '+type+' |');
}
if (process.argv[3]){
  const exported = new Set(Array.from(read(process.argv[3]).matchAll(/partNumber="([^"]+)"/g),m=>m[1]));
  assert.deepEqual(exported,parts);
  console.log('Matched all '+parts.size+' package variants to '+ids.length+' watch profiles.');
}
fs.writeFileSync('docs/DEVICES.md',lines.join('\n')+'\n');
