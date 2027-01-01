process.chdir(__dirname);const fs=require('fs'), assert=require('assert').strict;
const src=fs.readFileSync(__dirname+'/ReplayEngineEA_v1.48.mq4','utf16le');
assert(!/Order(Send|Close|Modify|Delete)|AccountBalance\(|#import/.test(src));
function body(name){
 return src.split(' '+name+'(')[1].split(/\r?\n}/)[0].split('{').slice(1).join('{')
 .replace(/\b(double|int)\s+/g,'let ').replace(/\(int\)/g,'').replaceAll('MathFloor','Math.floor')
 .replaceAll('MathMax','Math.max').replaceAll('MathMin','Math.min');
}
const hit=Function('dir,op,hi,lo,sl,tp','let fill;'+body('HitRM').replace(/return (-?\d);/g,'return [$1,fill];'));
for(const [inputs,expected] of [
 [[1,100,109,96,95,110],[0,100]],[[1,100,111,94,95,110],[-1,95]],
 [[1,93,105,92,95,110],[-1,93]],[[1,100,110,96,95,110],[1,110]],
 [[-1,100,106,89,105,90],[-1,105]],[[-1,100,104,90,105,90],[1,90]],
 [[-1,107,109,89,105,90],[-1,107]], [[1,112,114,90,95,110],[1,112]]
])assert.deepEqual(hit(...inputs),expected);
const lots=Function('cash,riskPct,slPips,mode',`
const Symbol=()=>'',Point=.01,PipFactor=()=>1,alertOnBlock=false,NormalizeDouble=x=>+x.toFixed(2);
const MarketInfo=(_,key)=>key;
const MODE_LOTSTEP=.01,MODE_MINLOT=.01,MODE_MAXLOT=20,MODE_LOTSIZE=100,MODE_TICKVALUE=mode?.0001:1,MODE_TICKSIZE=mode?.0001:.01,MODE_PROFITCALCMODE=mode;
`+body('CalcLot'));
assert.equal(lots(10000,1,500,0),.2);
assert.equal(lots(10000,1,500,1),.2);
assert.equal(lots(100,1,500,0),0);
assert.equal(lots(1000000,5,100,0),20);
console.log('8 exit scenarios, 4 sizing cases and isolation check passed');
const kind=Function("dir,en,quote",body("PendingType"));
const trigger=Function("dir,kind,en,op,hi,lo","let fill;"+body("TriggerRM").replace("bool up","let up").replace("return true;","return fill;"));
for(const [dir,en,k,fill] of [[1,105,1,108],[-1,105,-1,108],[1,95,-1,92],[-1,95,1,92]]){
 assert.equal(kind(dir,en,100),k);
 assert.equal(trigger(dir,k,en,100,104,96),false);
 assert.equal(trigger(dir,k,en,100,105,95),en);
 assert.equal(trigger(dir,k,en,fill,110,90),fill);
}
assert.equal(kind(1,100,100),0);
console.log("17 pending checks passed");

const be=Function('dir,price,buffer,exitPrice,oldSL','let target,Digits=2,NormalizeDouble=v=>+v.toFixed(2);'+body('CheckBE').replace(/return (-?\d);/g,'return [$1,target];'));
assert.deepEqual(be(1,100,.25,101,99),[1,100.25]);
assert.deepEqual(be(-1,100,.25,99,101),[1,99.75]);
assert.deepEqual(be(1,100,.25,100.25,99),[0,100.25]);
assert.deepEqual(be(-1,100,.25,99.9,101),[0,99.75]);
assert.deepEqual(be(1,100,.25,101,100.5),[-1,100.25]);
assert.deepEqual(be(-1,100,0,99,101),[1,100]);
const cut=Function('qty,step','const NormalizeDouble=x=>+x.toFixed(2);return '+src.match(/double vol=(step>0[^;]+);/)[1].replace('MathFloor','Math.floor'));
assert.equal(cut(.07,.01),.03);
assert.equal(cut(.04,.01),.02);
assert.equal(cut(.01,.01),0);
console.log('6 BE and 3 lot step checks passed');

const read=n=>fs.readFileSync(__dirname+'/'+n,'utf16le');
const module40=read('ReplayModule.mqh'),main=read('TraderOS_v1.48.mq4'),hub=read('ReplayHubTF_v1.48.mq4');
assert(!/Order(Send|Close|Modify|Delete)|AccountBalance\(|#import/.test(module40+hub));
assert(main.includes('Workspace=Trading;') && main.includes('AskOnAttach=true;'));
assert(main.includes('if(tosWaiting){TosPicker();return INIT_SUCCEEDED;}'));
assert(main.includes('ActiveWorkspace=sp==tosPrefix+"test"?ReplayOnly:Trading;'));
assert(main.includes('if(ActiveWorkspace==ReplayOnly){return RP40_OnInit();}'));
for(const event of ['OnTimer','OnTick','OnDeinit','OnChartEvent']){
 const entry=main.split(new RegExp('(?:int|void) '+event+'\\([^)]*\\)\\s*\\{'))[1].split(/\n\}/)[0];
 assert(entry.includes('ActiveWorkspace==ReplayOnly') && entry.includes('return') && entry.includes('tosWaiting'));
}
console.log('Isolation: five event gates plus simulation and indicator scan passed');
function summarize(lines){
 let risk=0,net=0,trade=false,result=[],w=0,sl=0,best=0,worst=0;
 for(const line of lines){
  const a=line.split(';'); if(a.length!==14||a[13]!=='OK')continue;
  if(['FILL SELL','FILL BUY','SELL','BUY'].includes(a[1])){risk=Math.abs(a[6]-a[7])*a[5]*a[9];trade=true;net=0;continue}
  if(!trade)continue;net+=+a[11];if(a[4]!=='0')continue;
  trade=false;result.push({net,R:net/risk});w=net>0?w+1:0;sl=a[1]==='SL'&&net<0?sl+1:0;best=Math.max(best,w);worst=Math.max(worst,sl);
 }
 return {trades:result.length,wins:result.filter(r=>r.net>0).length,net:result.reduce((a,r)=>a+r.net,0).toFixed(2),R:result.reduce((a,r)=>a+r.R,0).toFixed(2),best,worst};
}
const fill='t;BUY;100;10000;1;1;100;99;102;100;0;0;1;OK',half='t;HALF;101;10050;1;0.5;100;99;102;100;0;50;0.5;OK',end='t;TP;102;10150;0;0;100;99;102;100;0;100;0.5;OK';
assert.deepEqual(summarize([fill,half,end,fill]),{trades:1,wins:1,net:'150.00',R:'1.50',best:1,worst:0});
const multi=Array.from({length:23},(_,i)=>i+1).reverse();assert.deepEqual([0,1,2].map(p=>multi.slice(p*10,p*10+10).length),[10,10,3]);
if(process.argv[2]){
 const lines=fs.readFileSync(process.argv[2],'utf16le').replace(/^\uFEFF/,'').trim().split(/\r?\n/);
 const stats=summarize(lines);console.log('Independent ledger reference',stats);
}

const assertTime=()=>{
const code=hub.slice(hub.indexOf('bool ST_IsUSDST('),hub.indexOf('int ST_InputRuleOffsetAtUtc('))
.replace(/\/\/.*/g,'').replace(/^#.*$/gm,'').replace(/\b(int|bool|datetime) (ST_\w+)\(/g,'function $2(')
.replace(/\b(?:int|datetime) (market|utcTime|utcInstant|localRaw|month|y)(?=[,)])/g,'$1')
.replace(/\b(int|bool|datetime) /g,'let ');
const env="const ST_MKT_NY=0,ST_MKT_LONDON=1,ST_MKT_BERLIN=2,ST_MKT_TOKYO=3,ST_MKT_SYDNEY=4,ST_MKT_UTC=5,TimeYear=t=>new Date(t*1000).getUTCFullYear(),TimeDayOfWeek=t=>new Date(t*1000).getUTCDay(),IntegerToString=String,StringFormat=(s,...a)=>s.replace(/%0[24]d/g,()=>String(a.shift())),StringToTime=s=>{const [y,m,d,h,n]=s.split(/[. :]/).map(Number);return Date.UTC(y,m-1,d,h,n)/1000};";
const fn=Function(env+code+';return {ST_MarketLocalToUtc,ST_IsUSDST,ST_MarketUtcOffsetSec}')();
const cities=['America/New_York','Europe/London','Europe/Berlin','Asia/Tokyo','Australia/Sydney'];
let checks=0;
for(let y=2025;y<=2028;y++)for(let m=0;m<12;m++)for(let d=1;d<=31;d++){
 const t=Date.UTC(y,m,d,9)/1000;
 if(new Date(t*1000).getUTCMonth()!=m)continue;
 for(let i=0;i<cities.length;i++){
 const u=fn.ST_MarketLocalToUtc(i,t);
 const clock=new Intl.DateTimeFormat('en-GB',{timeZone:cities[i],hour:'2-digit',minute:'2-digit',hourCycle:'h23'}).format(new Date(u*1000));
 assert.equal(clock,'09:00',cities[i]+new Date(t*1000));checks++;
 }
}
console.log(checks,'market conversion checks passed');
};
assertTime();
const steps=Function("extra,step",hub.split('int WSteps(double extra,double step){')[1].split('}')[0].replace('(int)','').replaceAll('MathMin','Math.min').replaceAll('MathMax','Math.max').replaceAll('MathFloor','Math.floor'));
assert.deepEqual([-1,0,24.9,25,50,1500].map(v=>steps(v,25)),[1,1,1,2,3,40]);
assert(hub.includes('draftName="";Disarm();SaveDrawingState()') && !hub.includes('Button("switch"') && !hub.includes('SBox("status","MANAGE"'));
console.log("WMAP steps and static panel checks passed");


const when=src.match(/if\((reason=="BUY".*?)\) RecordTag\(mark\);/)[1];
const asks=Function("reason","return "+when);
for(const reason of ["BUY","SELL","FILL BUY","FILL SELL","PENDING","HALF","SL","TP","BE","CANCEL","CLOSE","EDIT"]){
 assert.equal(asks(reason),["BUY","SELL","FILL BUY","FILL SELL"].includes(reason));
}
assert(hub.includes('RS("ask",0)') && hub.includes('void Ask142()') && hub.includes('44*(j%3),92+23*(j/3)'));
assert(!hub.includes('StoreSetup(') && !hub.includes('Tile("system"'));
assert(module40.includes('RP40_SS("ask",(double)mark)') && module40.includes('RP40_SG("ask")>0'));
console.log('Trade prompt conditions and static layout checks passed');

{
const h=fs.readFileSync('ReplayHubTF_v1.48.mq4','utf16le').replace(/\r/g,'');
const b=src.split('bool ok=true,halt=false;')[1].split('FileFlush(h);')[0].replace(/\b(int|datetime) /g,'let ').replace(/\(datetime\)|\(long\)/g,'').replace('bars[cursor].time/(view*60)','Math.floor(bars[cursor].time/(view*60))');
const advance=Function('bars','cmd','view','stop','let n=bars.length,cursor=0,ok=true,halt=false,h,tf=1,hour,count,Append=()=>{},Aggregate=()=>true,BarRM=()=>cursor===stop;'+b+';return cursor');
const bars=[60,120,300,360,900,960,1200].map(time=>({time}));
assert.equal(advance(bars,6,5),6);assert.equal(advance(bars,3,5),2);assert.equal(advance(bars,6,1),3);assert.equal(advance(bars,6,5,3),3);assert.equal(advance(bars.slice(0,2),6,1),2);
const cats=['A','B'],sets=['a','b','c'],parents=[0,1,1];
const apply=Function('cats','sets','parents','op','cat','oldLabel','value','const ArraySize=a=>a.length,ArrayResize=(a,n)=>a.length=n;'+h.split('void ApplyChange(')[1].split('){').slice(1).join('){').split('\n}')[0].replace(/\bint /g,'let ')).bind(null,cats,sets,parents);
apply('REN','B','','C');apply('EDIT','C','b','edited');apply('DROP','A');apply('DEL','C','c');assert.deepEqual([cats,sets,parents],[['C'],['edited'],[0]]);apply('DROP','C');assert.equal(sets.length+parents.length+cats.length,0);
assert(h.includes('FileMove(file+".tmp"') && h.includes('Export143(part=="html")'));
console.log('Step, stop, library and export wiring checks passed');
}

{
const html=fs.readFileSync('ReplayDashboard.html','utf8'),mq=fs.readFileSync('ReplayHubTF_v1.48.mq4','utf16le');
assert.equal(Buffer.from([...mq.matchAll(/^"([A-Za-z0-9+/=]{50,})"/gm)].map(m=>m[1]).join(''),'base64').toString(),html);
const header=mq.match(/string csv="(Ticket,.*?)\\r/)[1];
const csv=header+'\n1,XAU,2026.10.01 12:00,2026.10.01 12:30,BUY,1,TP,100,1,200,2,"تست, A",B,London,true,2,1,2,3,4\n2,XAU,2026.10.02 12:00,2026.10.02 12:30,SELL,1,SL,100,1,-100,-1,X,Y,Tokyo,true,1,1,2,3,4';
const js=html.split('<script>')[1].split('</script>')[0];
const element={classList:{remove(){},add(){},toggle(){}},style:{},options:[],addEventListener(){},querySelector(){return this},querySelectorAll(){return []},setAttribute(){},dataset:{}};
const doc={...element,documentElement:element};
new Function('document','window','getComputedStyle','assert',js+'\nassert.equal(ALL.length,2);assert.equal(stats(ALL).netR,1);assert.equal(stats(ALL).netPct,1);assert.equal(ALL[0].parts,2);F.session="London";assert.equal(applyFilters().length,1);UNIT="USD";render();UNIT="PCT";render();')(doc,{RM_CSV_LINES:[csv]},()=>({getPropertyValue:()=>''}),assert);
console.log('Dashboard UTF8 template, totals, filter, partial exits, R/%/$ render passed');
}

{
const module145=fs.readFileSync("ReplayModule.mqh","utf16le");
assert(module145.includes("CHART_SHOW_PERIOD_SEP,true"));
assert(module145.includes("RP40_tf=RP40_pick145"));
assert(module145.includes("RP40_tf=RP40_list[ix].base"));
assert(src.includes("base==1 || base==5 || base==15 || base==60"));
const range=src.split("bool Range145(")[1].split("){")[1].split("\n}")[0].replaceAll("(ENUM_TIMEFRAMES)","").replace("int total","let total").replace("return early>","return [early,late,early>").replace("late>=early;","late>=early];");
const limits=Function("mins","iBars","iTime","let early,late,sym;"+range);
for(const m of [1,5,15,60]){
assert.equal(limits(m,()=>102),false);
const b=Array.from({length:103},(_,i)=>({time:1800000000+i*m*60}));
const [a,z,ok]=limits(m,()=>104,(_,tf,i)=>b[103-i].time);
assert(ok);assert.equal(a,b[0].time+m*60);assert.equal(z,b[102].time);
for(const t of [a,z]){let cursor=0;while(cursor<b.length&&b[cursor].time+m*60<=t)cursor++;assert.equal(cursor,t===a?1:102)}
}
console.log("All four history boundaries, minimum bars, restore wiring and separator check passed");
}

{
const code=src.replace(/\r/g,'');
const lower=code.split('int Lower146(datetime value){')[1].split('\n}')[0].replaceAll('int ','let ').replace('ArraySize(slots146)','slots146.length').replace('(lo+hi)/2','Math.floor((lo+hi)/2)');
const lookup=Function('slots146','value',lower);
assert(code.includes('CopyTime(sym,(ENUM_TIMEFRAMES)pick145,2,count146,slots146)'));
assert(code.includes('ObjectSetString(0,ui+"date145",OBJPROP_TEXT,chosenText147)'));
assert(!code.split('void CalendarClick146')[1].split('bool Action145')[0].includes('GlobalVariable'));
for(const tf of [1,5,15,60]){
const times=[0,1,4].flatMap(d=>Array.from({length:8},(_,i)=>1709164800+d*86400+(i+1)*tf*60));
for(const t of [...times,0,times.at(-1)+1,1709164800+2*86400,1709164800+3*86400])assert.equal(lookup(times,t),times.filter(x=>x<t).length);
assert.equal(lookup(times,1709164800+2*86400),lookup(times,1709164800+3*86400));
}
console.log("Calendar: four TFs, leap day, month transition, market gaps and selection wiring passed");
}

{
 const cal=src.split('void CalendarClick146(string part){')[1].split('if(part=="prev"')[0].replace('string chosenText147','let chosenText147');
 const run=Function('slots146','chosen146','part','let ui="",pick145=5,OBJPROP_TEXT=0,out="",msg="";const TimeToString=x=>{if(!x)throw Error("read after close");return x},TF145=()=>"M5",ObjectSetString=(a,b,c,d)=>out=d,CloseMonth146=()=>slots146.length=0,Error145=s=>msg=s;'+cal.replaceAll('return;','return [out,msg,slots146.length];'));
 assert.deepEqual(run(["2026.07.01 11:40"],0,"go"),["2026.07.01 11:40","Selected M5   |   2026.07.01 11:40",0]);
 assert(src.includes('part=="dismiss147"')&&!src.includes('typing146'));
 assert(src.includes('if(part=="start145")CalendarClick146("go")'));
 console.log("M5 select after array release, start routing, dismiss checks passed");
}

