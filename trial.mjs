import {execFileSync} from 'node:child_process';
import assert from 'node:assert/strict';
// Equivalent generic fixture for the attendance-only tie. No actual roster.
const labels=['Slot A','Slot B'];
const poll={labels,quorum:20,generalPractice:true,players:Array.from({length:20},(_,i)=>({id:String(i),catcher:false,slots:[0,1]}))};
const result=JSON.parse(execFileSync('java',['-jar','PracticeSlot.jar',JSON.stringify(poll)]));
assert.deepEqual(result,{attendance:20,choices:labels});
console.log(result);
