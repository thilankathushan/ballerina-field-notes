import { readFileSync, existsSync } from 'node:fs';
import assert from 'node:assert/strict';
const pages=['index','RouteAudit','PracticeSlot'];
for(const slug of pages){
 const html=readFileSync(slug+'.html','utf8');
 assert.ok(html.includes('<h1>')&&html.includes('AI assistance'));
 const links=[...html.matchAll(/href="([^"]+)"/g)].map(m=>m[1]);
 for(const link of links){
  if(link==='https://ballerina.io/learn/by-example/json-type/')continue;
  const target=link.replace('https://github.com/thilankathushan/ballerina-field-notes/blob/main/','');
  assert.ok(existsSync(target),target);
 }
 if(slug==='index')for(const article of pages.slice(1))assert.ok(links.includes(article+'.html'));
 else assert.equal(html.match(/<h2>/g).length,readFileSync(slug+'.md','utf8').match(/^## /gm).length);
 console.log(slug,'passed',links.length,'links (local targets and approved guide URL)');
}
