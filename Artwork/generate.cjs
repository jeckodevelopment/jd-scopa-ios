// Regenerate the bundled PNG cards with Node.js and sharp.
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');
const sharp = require('sharp');
const root = path.resolve(__dirname, '..');
const context = {window: {}};
vm.runInNewContext(fs.readFileSync(path.join(__dirname, 'cards.js'), 'utf8'), context);
const defs = fs.readFileSync(path.join(__dirname, 'defs.svg'), 'utf8').match(/<defs>[\s\S]*<\/defs>/)[0];
async function render(name, svg) {
  svg = svg.replace('aria-hidden="true">', 'aria-hidden="true">' + defs);
  await sharp(Buffer.from(svg)).resize(300,468).png().toFile(path.join(root,'JDScopa/Cards',name+'.png'));
}
(async () => {
  for (const suit of ['denari','coppe','spade','bastoni']) {
    for(let value=1; value<=10; value++) {
      const id=suit+'-'+value;
      await render(id,context.window.JDCardArtwork.cardSVG({id,suit,value}));
    }
  }
  await render('back',context.window.JDCardArtwork.backSVG());
})().catch(error=>{console.error(error);process.exitCode=1;});
