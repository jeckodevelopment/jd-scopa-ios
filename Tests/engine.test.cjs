const assert = require('node:assert/strict');
const engine = require('../JDScopa/Engine/engine.js');
const vm = require('node:vm');
const fs = require('node:fs');
const path = require('node:path');
assert.equal(new Set(engine.deck().map(c=>c.id)).size,40);
const card=(suit,value)=>({suit,value,id:suit+'-'+value});
assert.deepEqual(engine.takes(card('coppe',5),[card('denari',5),card('spade',2),card('bastoni',3)]),[['denari-5']]);
assert.deepEqual(engine.takes(card('coppe',5),[card('spade',2),card('bastoni',3)]),[['spade-2','bastoni-3']]);
for(const difficulty of ['easy','standard','hard']) {
  for(let n=0;n<12;n++) {
    const s=engine.create({difficulty,target:11});
    let moves=0;
    while(s.stage!=='match-over' && moves<2000) {
      if(s.stage==='round-over') { engine.nextRound(s); continue; }
      const m=engine.choose(s);
      engine.play(s,s.turn,m.cardId,m.capture);
      moves++;
      const cards=[...s.deck,...s.table,...s.hands.flat(),...s.captured.flat()];
      assert.equal(cards.length,40);
      assert.equal(new Set(cards.map(c=>c.id)).size,40);
    }
    assert.equal(s.stage,'match-over');
  }
}
const context=vm.createContext({});
for(const file of ['engine.js','bridge.js']) vm.runInContext(fs.readFileSync(path.join(__dirname,'../JDScopa/Engine',file),'utf8'),context);
const snapshot=vm.runInContext("newMatch('standard', 11)",context);
assert.equal(JSON.parse(snapshot).hands.length,2);
assert.equal(vm.runInContext('restoreMatch('+JSON.stringify(snapshot)+')',context),snapshot);
console.log('Scopa engine and bridge tests passed');
