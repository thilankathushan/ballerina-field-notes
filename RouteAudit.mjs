import fs from 'node:fs';
import assert from 'node:assert/strict';
import {spawnSync} from 'node:child_process';
const sample=JSON.parse(fs.readFileSync('RouteAudit.json'));
const a=sample.steps?.[0], b=sample.steps?.[1];
const cases=[
 [{...sample,blocked:[{x:1,y:1}]},{visited:3,blue:1,green:1,missing:[]}],
 [{...sample,blocked:[{x:0,y:1}]},'Entered block'],
 [sample,{visited:3,blue:1,green:1,missing:['1,1']}],
 [{...sample,steps:[a,b,a,b]},{visited:2,blue:1,green:0,missing:['0,1','1,1']}],
 [{...sample,steps:[a,{...a,plate:'blue'}]},'Conflicting readings'],
 [{...sample,steps:[a,{...b,y:1}]},'Non-adjacent'],
 [{...sample,width:1},'Outside grid']
];
function reference(d){
  const walls=(d.blocked??[]).map(w=>[w.x,w.y].join(","));
  const m=new Map();let prev;
  for(const c of d.steps){
   if(c.x>=d.width||c.y>=d.height||c.x<0||c.y<0)return 'Outside grid';
   if(prev&&Math.abs(c.x-prev.x)+Math.abs(c.y-prev.y)>1)return 'Non-adjacent';
   prev=c;
   const k=[c.x,c.y].join(',');
   if(walls.includes(k))return 'Entered block';
   if(m.has(k)&&m.get(k)!==c.plate)return 'Conflicting readings';
   m.set(k,c.plate);
  }
  const count=color=>[...m.values()].filter(v=>v===color).length;
  const missing=Array.from({length:d.width*d.height},(_,i)=>[i%d.width,Math.floor(i/d.width)].join(',')).filter(k=>!m.has(k)&&!walls.includes(k));
  return {visited:m.size,blue:count('blue'),green:count('green'),missing};

}
for(const [input,expected] of cases){
 assert.deepEqual(reference(input),expected);
 if(process.argv.includes('--reference'))continue;
 const r=spawnSync('java',['-jar','RouteAudit.jar',JSON.stringify(input)],{encoding:'utf8'});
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
