/* Smoke-test the embedded drawing code with a small, isolated DOM substitute. */
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { runInNewContext } from "node:vm";
const page=readFileSync(new URL("../index.html",import.meta.url),"utf8");
const element=()=>({children:[],attrs:{},getAttribute(k){return this.attrs[k]},setAttribute(k,v){this.attrs[k]=v},addEventListener(_,fn){this.select=fn},appendChild(c){this.children.push(c)},replaceChildren(){this.children=[]}});
const buttons=[...page.matchAll(/<button [^>]+>([^<]+)<[/]button>/g)].map(m=>({...element(),textContent:m[1]}));
const ids=Object.fromEntries([...page.matchAll(/id="([^"]+)"/g)].map(m=>[m[1],element()]));
for(const [,tag,id] of page.matchAll(/<((?:circle|input) id="(loop[0-9])"[^>]+)>/g)){
  for(const [,key,value] of tag.matchAll(/(cx|r)="(\d+)"/g)) ids[id].attrs[key]=value;
}
ids.wall.value=page.match(/<input type="range"[^>]*value="(\d+)"/)[1];
const document={getElementById:id=>ids[id],createElementNS:element,querySelectorAll:()=>buttons};
const source=page.match(/<script>([\s\S]*?)<[/]script>/)[1];
runInNewContext(source,{document},{timeout:2000});
assert.equal(ids.rings.children.length,16);
assert.equal(buttons.length,7);
for (const [i,n] of [0,4,8,8,12,12,16].entries()) {
  buttons[i].select();
  assert.equal(ids.total.textContent,n+" cycles");
  assert.equal(ids.rings.children.length,n);
  assert.equal(buttons.filter(b=>b.attrs["aria-pressed"]==="true").length,1);
  for(const circle of ids.rings.children) {
    const {cx,cy,r}=circle.attrs;
    assert.ok(Math.abs(cx)>r && Math.abs(cy)>r && Math.abs(cx)+r<200 && Math.abs(cy)+r<200);
  }
}
console.log("PASS  all seven atlas controls and ring counts");
for(const [x,n] of [[0,4],[52,4],[53,3],[88,3],[89,2],[123,2],[124,1],[314,1],[315,0],[480,0],[72,3]]){
  ids.wall.value=String(x);
  ids.wall.select();
  assert.equal(ids.product.textContent,n+' × 4 = '+(n*4)+' cycles');
  assert.equal(ids.excluded.attrs.width,x);
  assert.equal(ids.boundary.attrs.d,'M'+x+' 0V224');
  assert.equal([0,1,2,3].filter(i=>ids['loop'+i].attrs['stroke-dasharray']==='none').length,n);
  assert.equal(ids.hint.textContent.startsWith('Exactly'),[53,89,124,315].includes(x));
}
console.log("PASS  five totals and all four touching cases in the schematic cut");
