# Additional verification

**Modeled:** Structured bridge log filtering: allowed field and primitive tags, order-preservation of the model projection.

**Source replay:** 180 native single-field cases. This compares source behavior to the modeled contract on bounded inputs, not a proof of semantic equivalence.

**Not verified:** The model projects only metadata fields; event names, string contents/sensitivity, non-finite numeric serialization and logging call sites are not verified. Android UI, worktree concurrency, session orchestration and transport are unproved.

Reproduce from repository root with Lean 4.35.0:

```sh
lean docs/verification/ExtendedAudit.lean
node --input-type=module - <<'JS'
import assert from 'node:assert/strict'; import {createLogger} from './bridge/src/log.js';
let n=0; let item; const log=createLogger(line=>item=JSON.parse(line));
for(const key of ['requestId','sessionId','status','method','route','httpStatus','durationMs','pid','code','success','failed','errorType','body','headers','prompt','answer','time','event']) for (const value of ['s',1,false,null,[],{},undefined,()=>0,1n,Symbol()]){
 log('synthetic',{[key]:value}); let present=Object.hasOwn(item,key)&&!['time','event'].includes(key);
 assert.equal(present,!['body','headers','prompt','answer','time','event'].includes(key)&&['string','number','boolean'].includes(typeof value));assert.equal(item.event,'synthetic');n++;
}console.log(n)
JS
```
