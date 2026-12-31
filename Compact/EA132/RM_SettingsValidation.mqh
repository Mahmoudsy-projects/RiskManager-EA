string ruleTitle[SET_COUNT]={
 "Risk per Trade","Risk / Reward","Max Open Risk","Daily Loss Limit","Weekly Loss Limit",
 "Monthly Loss Limit","Floating Loss Limit","Consecutive Stops","Consecutive Behavioral Errors",
 "Entry Interval","Auto Break Even","Extra Pips","Auto Trailing Stop","Trailing Method",
 "EMA Period","Auto Partial Close","Volume to Close"};
string ruleHelp[SET_COUNT]={
 "Base risk before the dashboard multiplier. Max 3%.",
 "Profit target in R for new orders.",
 "Combined risk across symbols. Max 10%.",
 "Net daily loss plus open risk. Max 6%.",
 "Weekly drawdown lock. Max 16%.",
 "Monthly drawdown lock. Max 20%.",
 "Attempts to close open trades across symbols.",
 "Weighted stops before a market cooldown.",
 "Errors before a behavior cooldown.",
 "Early entries count as behavioral errors.",
 "Offset entry by spread and extra pips.",
 "Buffer beyond spread for automatic break even.",
 "Start at this R. Active trails continue when off.",
 "Also affects manual and active trailing stops.",
 "EMA length for trailing stops.",
 "Close part of a position at this R level.",
 "Percentage of volume, subject to broker lot sizes."};
double setSteps[SET_COUNT]={0.05,1,0.25,0.25,0.25,0.25,0.1,1,1,1,0.25,1,0.25,1,1,0.25,5};
bool WholeRule(int i){return (i>=7 && i<=9)||i==11||i==13||i==14;}
string RuleUnit(int i){
   if(i==0||(i>=2&&i<=6)||i==16)return "%";
   if(i==1||i==10||i==12||i==15)return "R";
   return i==9?"min":"";
}
string RuleText(double n){
   string v=DoubleToString(n,8);
   while(StringFind(v,".")>=0 && StringSubstr(v,StringLen(v)-1)=="0")v=StringSubstr(v,0,StringLen(v)-1);
   if(StringSubstr(v,StringLen(v)-1)==".")v=StringSubstr(v,0,StringLen(v)-1);
   return v;
}
double RuleMax(int i){
   if(i==0)return RISKPERTRADE_CEILING;
   if(i==2)return MAXTOTALRISK_CEILING;
   if(i==3)return MAXDAILYRISK_CEILING;
   if(i==4)return MAXWEEKLYDD_CEILING;
   if(i==5)return MAXMONTHLYDD_CEILING;
   if(i==13)return 1;
   if(i==6||i==16)return 100;
   return WholeRule(i)?2147483647.0:99999999.0;
}
bool ValidRule(int i,double v){
   if(!MathIsValidNumber(v)||v>RuleMax(i)||v<0)return false;
   if(i==16 && v>=100)return false;
   if(WholeRule(i)&&MathFloor(v)!=v)return false;
   return v>0 || i==11 || i==13;
}
bool ReadNumber(int i,string text,double &v){
   StringTrimLeft(text);StringTrimRight(text);
   StringReplace(text,",",".");
   int dot=-1,digits=0;
   for(int j=0;j<StringLen(text);j++){
      ushort c=StringGetCharacter(text,j);
      if(c==46 && dot<0 && !WholeRule(i))dot=j;
      else if(c>=48 && c<=57)digits++;
      else return false;
   }
   if(digits==0||digits>16||(dot>=0 && StringLen(text)-dot>9))return false;
   v=StringToDouble(text);
   return ValidRule(i,v);
}
string RuleError(int i){
   if(i==16)return "Volume must be above 0 and below 100%.";
   string msg=WholeRule(i)?"Enter a whole number":"Enter a number";
   return msg+(i==11?" from 0":" above 0")+(RuleMax(i)<=100?" up to "+RuleText(RuleMax(i)):"")+".";
}
string RuleWarning(){
   if(ChangedRule(6)&&draft.enabled[6]&&GetFloatingPLPercent()<=-draft.value[6])
      return "Floating loss at limit! Open trades may close now.";
   if(DraftChanged(10,16))return "Open trades may be modified or partially closed.";
   if(ChangedRule(6)&&draft.enabled[6])return "Floating protection can close trades on all symbols.";
   if(DraftChanged(2,9))return "Applies to charts with this account and magic.";
   return "";
}