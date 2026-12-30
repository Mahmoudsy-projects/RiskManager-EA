const fs=require('fs'),assert=require('node:assert/strict')
const read=p=>fs.readFileSync(__dirname+'/'+p,'utf8').replaceAll('\r','')
const ui=read('Compact.mqh'),report=read('ReportWindow.mqh')
const clrSilver=0,clrWhite=1,clrOrange=2,clrRed=3
const tint=eval(ui.match(/color SpreadTint[^]*?\n}/)[0].replace('color ','function ').replaceAll('double ','')+';SpreadTint')
for(const [n,h] of [[.5,.7],[1.2,2],[15,25]]){
 assert.deepEqual([0,n,n+.001,h,h+.001].map(x=>tint(x,n,h)),[1,1,2,2,3])
}
assert.equal(tint(0,0,0),0)
for(const scale of [.5,.75,1,1.25,1.5,2]){
 const SC=x=>Math.round(x*scale),GP=SC(4),ACT_H=SC(28),PERF_BOX_PAD=GP,REPORTS_BOX_PAD=GP
 const PERF_HDR_H=SC(26),REPORTS_HDR_H=SC(26),REPORTS_TAB_H=SC(22),PERF_ROW_H=SC(22),REPORTS_ROW_H=SC(20),REPORTS_ROW_COUNT=3
 const reportH=SC(68)+GP+7*(ACT_H+GP),MathRound=Math.round
 const [p,t,r,s,h]=eval(report.slice(report.indexOf('int space='),report.indexOf('int corner=')).replaceAll('(double)','').replaceAll('(int)','').replace(/(int|double) /g,'let ')+';[perfHeader,tabH,perfRow,statsRow,statsHeader]')
 assert(Math.min(p,t,r,s,h)>=SC(18))
 assert.equal(SC(24)+p+t+3*r+3*s+h+2*SC(3)+7*GP,reportH)
}
assert.deepEqual(report.match(/P\+"[^"]+"/g),read('../EA124/ReportWindow.mqh').match(/P\+"[^"]+"/g))
for(const [prev,next,allow] of [['EA124','EA125',['Compact.mqh','ReportWindow.mqh']],['Hub131','Hub132',['Vertical.mqh']]]){
 for(const f of fs.readdirSync(__dirname+'/../'+prev).filter(x=>x.endsWith('.mqh')&&!allow.includes(x)))assert.equal(read('../'+prev+'/'+f),read('../'+next+'/'+f))
}
console.log('Spread boundaries, scaled report rows, report IDs and protected modules passed')
