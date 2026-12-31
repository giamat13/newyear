// Capture the approved browser artwork. No JavaScript or web view runs on the watch.
const fs = require('node:fs');
const path = require('node:path');
const {pathToFileURL} = require('node:url');
const {chromium} = require('playwright-core');
const decode = require('jsqr');
const assert = require('node:assert/strict');
const root = path.resolve(__dirname, '..');

async function generate() {
  const browser = await chromium.launch(process.env.CHROME_PATH ?
    {executablePath: process.env.CHROME_PATH} : {channel: 'chrome'});
  try {
    const page = await browser.newPage();
    await page.goto(pathToFileURL(path.join(root, 'preview/index.html')).href);
    await page.evaluate(() => Promise.all([village.decode(), qr.decode()]));
    const neonPage = await browser.newPage();
    await neonPage.goto(pathToFileURL(path.join(root, 'preview/2026.html')).href);
    await neonPage.evaluate(async () => {
      await qr.decode();
      // These effects are animated by the watch instead of baked into the image.
      particles = () => {};
    });
    const families = await page.evaluate(() => profiles.map(p => {
      const shape = {round:'round',rect:'rectangle',mono:'semioctagon',semi:'semiround'}[p.shape];
      return shape + '-' + p.w + 'x' + p.h;
    }));

    const jungle = ['project.manifest = manifest.xml', 'base.sourcePath = source;tests', ''];
    for (const [i,family] of families.entries()) {
      // 218×218 and 205×148 each have two different display palettes.
      const override = families.indexOf(family) !== i;
      const folder = family + (override ? '-16' : '');
      const targets = !override ? [family] : family === 'round-218x218' ?
        ['fenix3','fenix3_hr','d2bravo','d2bravo_titanium'] : ['fr920xt'];
      for(const id of targets) {
        jungle.push(id + '.resourcePath = $(' + (override ? 'base' : id) + '.resourcePath);art/' + folder);
      }
      const result = await page.evaluate(exportScreens, {index:i, neon:false});
      const neon = await neonPage.evaluate(exportScreens, {index:i, neon:true});
      assert.equal(decode(Buffer.from(result.rgba,'base64'),result.w,result.h)?.data,
                   'https://newyear.giamat13.com/',folder);
      assert.equal(decode(Buffer.from(neon.rgba,'base64'),neon.w,neon.h)?.data,
                   'https://2026.newyear.giamat13.com/',folder);
      assert.deepEqual([neon.w,neon.h],[result.w,result.h]);
      for(const [id,data] of Object.entries(neon.images)) result.images['Neon'+id]=data;
      const directory = path.join(root,'art',folder);
      fs.mkdirSync(directory,{recursive:true});
      const xml=['<drawables>'];
      for(const [name,png] of Object.entries(result.images)){
        fs.writeFileSync(path.join(directory,name+'.png'),Buffer.from(png,'base64'));
        const palette = result.lcd && !name.endsWith('Phone') ? ' automaticPalette="true"' : '';
        xml.push('    <bitmap id="'+name+'" filename="'+name+'.png" dithering="none"'+palette+' />');
      }
      fs.writeFileSync(path.join(directory,'images.xml'),xml.join('\n')+'\n</drawables>\n');
      console.log(folder);
    }
    fs.writeFileSync(path.join(root,'monkey.jungle'),jungle.join('\n')+'\n');
  } finally { await browser.close(); }
}

// Runs in Chromium with the same canvas functions as preview/index.html.
function exportScreens({index,neon}) {
  const p=profiles[index], {w,h}=p, mono=p.shape==='mono';
  const canvas=document.createElement('canvas'), c=canvas.getContext('2d');
  const images={};
  const png=el=>el.toDataURL().split(',')[1];
  render(canvas,p,moment(),true);
  images.Phone=png(canvas);
  const pixels=c.getImageData(0,0,w,h).data;
  let bytes='';
  for(let i=0;i<pixels.length;i+=16384) bytes+=String.fromCharCode(...pixels.subarray(i,i+16384));

  // Keep the clock and year out of the backgrounds. Emit their glyphs separately.
  const original=c.fillText.bind(c);
  c.fillText=(str,...args)=>{
    if(/^\d+$/.test(str)) return;
    // The watch draws the rotating greeting over the normal celebration too.
    if(!neon && hellos.includes(str)) return;
    if(neon && greetings.includes(str)) {
      // Store only the small transparent greeting strips, including RTL shaping.
      for(const [i,text] of greetings.entries()) {
        const tile=document.createElement('canvas');
        tile.width=Math.ceil(args[2])+2;
        tile.height=Math.ceil(Math.min(w,h)*.14);
        const ctx=tile.getContext('2d');
        ctx.font=c.font;
        ctx.textAlign='center';
        ctx.direction=i===0?'rtl':'ltr';
        ctx.fillStyle='white';
        const m=ctx.measureText(text);
        ctx.fillText(text,tile.width/2,(tile.height+m.actualBoundingBoxAscent-m.actualBoundingBoxDescent)/2,args[2]);
        images['Greeting'+i]=png(tile);
      }
    } else original(str,...args);
  };
  for(const [phase,name] of [['live','Sky'],['final','FinalSky'],['party','Celebration']]){
    render(canvas,p,{phase,seconds:5,year:2000,units:[0,0,0,0]});
    images[name]=png(canvas);
  }
  function digits(prefix,size,width,height,weight,metallic){
    const tile=document.createElement('canvas');
    tile.width=Math.ceil(width);tile.height=Math.ceil(height);
    const ctx=tile.getContext('2d'), x=tile.width/2,y=tile.height/2;
    const font=neon?(prefix==='Tick'?'"Courier New"':'"Segoe UI"'):'Arial';
    ctx.font=weight+' '+size+'px '+font+', sans-serif';
    ctx.textAlign='center';
    const grad=ctx.createLinearGradient(0,y-size*.37,0,y+size*.37);
    if(neon){
      grad.addColorStop(0,'#ffe72b');grad.addColorStop(1,'#ff8c00');
    }else{
      grad.addColorStop(0,'#fff2be');grad.addColorStop(.52,'#ffda85');grad.addColorStop(1,'#ffac49');
    }
    ctx.fillStyle=!metallic||mono?'white':!neon&&p.type.includes('MIP')?'#ffda55':grad;
    for(let i=0;i<10;i++){
      ctx.clearRect(0,0,tile.width,tile.height);
      const metrics=ctx.measureText(String(i));
      ctx.fillText(String(i),x,y+(metrics.actualBoundingBoxAscent-metrics.actualBoundingBoxDescent)/2,width);
      images[prefix+i]=png(tile);
    }
  }
  if(neon){
    const u=Math.min(w,h), year=u*(mono?.225:.26), last=u*(mono?.46:.64);
    const small=u*(mono?.1:.084);
    digits('Year',year,year*.622,year*.81,900,true);
    digits('Tick',small,small*.6,small*.84,700,false);
    digits('Big',last,Math.min(w*(mono?.243:.395),last*.622),last*.8,900,false);
  } else {
    const year=Math.min(w*(mono?.208:.242),h*.26), last=Math.min(w*.49,h*.5);
    const small=Math.min(w*.114,h*.14);
    digits('Year',year,w*(mono?.1175:.1575),year*.8,900,true);
    digits('Tick',small,small*.56,small*.82,700,false);
    digits('Big',last,Math.min(w*(mono?.234:.315),last*.66),last*.8,900,true);
  }
  return {images,w,h,rgba:btoa(bytes),lcd:p.type==='LCD'};
}

generate().catch(error=>{console.error(error);process.exitCode=1;});
