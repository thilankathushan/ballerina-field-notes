import fs from 'node:fs';
import assert from 'node:assert/strict';
import {spawnSync} from 'node:child_process';
const sample=JSON.parse(fs.readFileSync('PracticeSlot.json'));
const cases=[
 [{...sample,bullpen:true,players:sample.players.map(p=>({...p,pitcher:p.id==='A'}))},{attendance:0,choices:[]}],
 [{...sample,bullpen:true,players:sample.players.map(p=>({...p,pitcher:p.id==='B'}))},{attendance:2,choices:['Thu 16:00']}],
 [sample,{attendance:2,choices:['Thu 16:00']}],
 [{...sample,quorum:3},{attendance:0,choices:[]}],
 [{...sample,players:sample.players.slice(0,2).map(p=>({...p,slots:[0,1]}))},{attendance:2,choices:sample.labels}],
 [{...sample,players:[...sample.players,sample.players[0]]},'duplicate player'],
 [{...sample,labels:['Tue']},'Unknown slot']
];
function reference(d){
 if(new Set(d.players.map(p=>p.id)).size!==d.players.length)return 'duplicate player';
 if(d.players.some(p=>p.slots.some(s=>!d.labels[s])))return 'Unknown slot';
 const scores=d.labels.map((_,i)=>{
  const list=d.players.filter(p=>p.slots.includes(i));
  return list.length>=d.quorum&&list.some(p=>p.catcher&&(!d.bullpen||list.some(q=>q.pitcher&&q.id!==p.id)))?list.length:0;
 });
 const attendance=Math.max(...scores);
 return {attendance,choices:d.labels.filter((_,i)=>attendance&&scores[i]===attendance)};
}
for(const [input,expected] of cases){
 assert.deepEqual(reference(input),expected);
 if(process.argv.includes('--reference'))continue;
 const r=spawnSync('java',['-jar','PracticeSlot.jar',JSON.stringify(input)],{encoding:'utf8'});
 if(r.error)throw r.error;
 if(typeof expected==='string'){
  assert.notEqual(r.status,0);
  assert.ok((r.stdout+r.stderr).includes(expected),r.stderr);
 }else{
  assert.equal(r.status,0,r.stderr);
  assert.deepEqual(JSON.parse(r.stdout),expected);
 }
}
console.log('7 cases passed',process.argv.includes('--reference')?'(reference only)':'(Ballerina + reference)');
