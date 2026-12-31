// Fast checks for contributors without a Connect IQ installation or signing key.
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const {PNG} = require('pngjs');
const decode = require('jsqr');
const read = file => fs.readFileSync(file,'utf8');
const url = 'https://newyear.giamat13.com/';
const manifest = read('manifest.xml');
const devices = [...manifest.matchAll(/<iq:product id="([^"]+)"/g)].map(m=>m[1]);
assert.equal(new Set(devices).size,devices.length,'duplicate product');
assert.ok(devices.length>0);
assert.ok(read('source/newyearView.mc').includes('openWebPage("'+url+'"'));
const jungle=read('monkey.jungle');
const families=fs.readdirSync('art',{withFileTypes:true}).filter(d=>d.isDirectory());
for(const {name} of families){
  assert.ok(jungle.split('\n').some(line=>line.trim().endsWith(';art/'+name)),name);
  const folder=path.join('art',name);
  const [,w,h]=name.match(/-(\d+)x(\d+)/).map(Number);
  const xml=read(path.join(folder,'images.xml'));
  const resources=['Sky','FinalSky','Celebration','Phone'];
  for(const prefix of ['Year','Tick','Big']){
    for(let i=0;i<=9;i++) resources.push(prefix+i);
  }
  for(const id of resources){
    const filename=path.join(folder,id+'.png');
    assert.ok(xml.includes('id="'+id+'" filename="'+id+'.png"'),filename);
    const img=PNG.sync.read(fs.readFileSync(filename));
    if(!/\d$/.test(id)){
      assert.equal(img.width,w,filename);
      assert.equal(img.height,h,filename);
    } else {
      assert.ok(img.width<w && img.height<h,filename);
    }
    if(id==='Phone') assert.equal(decode(img.data,w,h)?.data,url,filename);
  }
}
console.log('Verified '+families.length+' artwork families and QR codes for '+devices.length+' manifest targets.');
