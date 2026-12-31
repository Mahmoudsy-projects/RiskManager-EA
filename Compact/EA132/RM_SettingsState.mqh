// The dialog edits a snapshot. No trading code reads the draft.
#define SET_COUNT 17
#define SET_UI "RM126Settings_"
bool settingsOpen=false;
int setX,setY,setW,setH,setTab,setPage,setPages;
double setVersion;
string setNotice="";
struct RuleSet { double value[SET_COUNT]; bool enabled[SET_COUNT]; };
RuleSet draft,original;
double activeRiskPerTrade;
double activeBEatR;
int activeBEextra;
double activeAutoTrailingTriggerRR;
ETrailingMode activeTrailingMode;
int activeTrailingEMAPeriod;
double activeAutoHalfCloseTriggerRR;
double activeAutoHalfClosePercent;
bool activeAutoBE,activeEnableAutoTrailing,activeEnableAutoHalfClose;
string setValues[SET_COUNT]={"RiskPerTrade","RiskReward","MaxTotalRisk","MaxDailyNetLossAllowed","MaxWeeklyNetLossAllowed","MaxMonthlyNetLossAllowed","InpMaxFloatingDDPercent","MarketCDCount","BehaviorCDCount","MinEntryIntervalMinutes","BEatR","BEextra","AutoTrailingTriggerRR","TrailingMode","TrailingEMAPeriod","AutoHalfCloseTriggerRR","AutoHalfClosePercent"};
string setFlags[SET_COUNT]={"","","","EnableDailyDD","EnableWeeklyDD","EnableMonthlyDD","InpEnableFloatingDD","EnableMarketCD","EnableBehaviorCD","EnableEntryInterval","AutoBE","","EnableAutoTrailing","","","EnableAutoHalfClose",""};
bool SharedRule(int i){return i>=2 && i<=9;}
void CaptureRules(RuleSet &s,bool defaults=false){
   for(int i=0;i<SET_COUNT;i++)s.enabled[i]=true;
   s.value[0]=defaults?RiskPerTrade:activeRiskPerTrade;
   s.value[1]=defaults?RiskReward:g_riskReward;
   s.value[2]=MaxTotalRisk;
   s.value[3]=MaxDailyNetLossAllowed;
   s.enabled[3]=EnableDailyDD;
   s.value[4]=MaxWeeklyNetLossAllowed;
   s.enabled[4]=EnableWeeklyDD;
   s.value[5]=MaxMonthlyNetLossAllowed;
   s.enabled[5]=EnableMonthlyDD;
   s.value[6]=InpMaxFloatingDDPercent;
   s.enabled[6]=InpEnableFloatingDD;
   s.value[7]=MarketCDCount;
   s.enabled[7]=EnableMarketCD;
   s.value[8]=BehaviorCDCount;
   s.enabled[8]=EnableBehaviorCD;
   s.value[9]=MinEntryIntervalMinutes;
   s.enabled[9]=EnableEntryInterval;
   s.value[10]=defaults?BEatR:activeBEatR;
   s.enabled[10]=defaults?AutoBE:activeAutoBE;
   s.value[11]=defaults?BEextra:activeBEextra;
   s.value[12]=defaults?AutoTrailingTriggerRR:activeAutoTrailingTriggerRR;
   s.enabled[12]=defaults?EnableAutoTrailing:activeEnableAutoTrailing;
   s.value[13]=defaults?TrailingMode:activeTrailingMode;
   s.value[14]=defaults?TrailingEMAPeriod:activeTrailingEMAPeriod;
   s.value[15]=defaults?AutoHalfCloseTriggerRR:activeAutoHalfCloseTriggerRR;
   s.enabled[15]=defaults?EnableAutoHalfClose:activeEnableAutoHalfClose;
   s.value[16]=defaults?AutoHalfClosePercent:activeAutoHalfClosePercent;
}
void ApplyLocalRules(RuleSet &s){
   activeRiskPerTrade=s.value[0];
   g_riskReward=s.value[1];
   activeBEatR=s.value[10];
   activeAutoBE=s.enabled[10];
   activeBEextra=(int)s.value[11];
   activeAutoTrailingTriggerRR=s.value[12];
   activeEnableAutoTrailing=s.enabled[12];
   activeTrailingMode=(ETrailingMode)s.value[13];
   activeTrailingEMAPeriod=(int)s.value[14];
   activeAutoHalfCloseTriggerRR=s.value[15];
   activeEnableAutoHalfClose=s.enabled[15];
   activeAutoHalfClosePercent=s.value[16];
}
// Store only explicit overrides, scoped to the chart, symbol, account and magic.
// Keep v126 keys even when a saved override was based on a custom input.
string LocalPrefix(){
   string scope=AccountServer()+"|"+Symbol()+"|"+(string)ChartID();
   uint hash=2166136261;
   for(int i=0;i<StringLen(scope);i++)hash=(hash^StringGetCharacter(scope,i))*16777619;
   return "RM126."+(string)AccountNumber()+"."+(string)MagicNumber+"."+(string)hash+".";
}
double LocalValue(string key,double base){
   if(!GlobalVariableCheck(key))return base;
   return GlobalVariableGet(key);
}
void LoadLocalRules(){
   RuleSet s;CaptureRules(s,true);
   for(int i=0;i<SET_COUNT;i++){
      if(SharedRule(i))continue;
      string k=LocalPrefix()+(string)i;
      s.value[i]=LocalValue(k,s.value[i]);
      if(setFlags[i]!="")s.enabled[i]=LocalValue(k+"F",(double)s.enabled[i])>0.5;
   }
   ApplyLocalRules(s);
}
bool ChangedRule(int i){
   return draft.value[i]!=original.value[i] || draft.enabled[i]!=original.enabled[i];
}
bool DraftChanged(int first=0,int last=SET_COUNT-1){
   for(int i=first;i<=last;i++)if(ChangedRule(i))return true;
   return false;
}
// Serialize publishers and reject stale dialogs. Never reset lock timers or counters.
string SettingsMutex(){return RM_CfgKey("SET_LOCK");}
bool SettingsAcquire(){
   string k=SettingsMutex();
   if(!GlobalVariableCheck(k) && !GlobalVariableTemp(k) && !GlobalVariableCheck(k))return false;
   return GlobalVariableSetOnCondition(k,1,0);
}
void SettingsRelease(){GlobalVariableSetOnCondition(SettingsMutex(),0,1);}
struct SettingWrite {string key; double before,after; bool existed;};
SettingWrite pendingWrites[70];
int writeCount;
void QueueSetting(string key,double value){
   pendingWrites[writeCount].key=key;
   pendingWrites[writeCount].after=value;
   pendingWrites[writeCount].existed=GlobalVariableCheck(key);
   pendingWrites[writeCount].before=pendingWrites[writeCount].existed?GlobalVariableGet(key):0;
   writeCount++;
}
bool CommitRules(){
   if(!SettingsAcquire()){setNotice="Another chart is saving. Try again.";return false;}
   if(!GlobalVariableCheck(RM_CfgVerKey()) || GlobalVariableGet(RM_CfgVerKey())!=setVersion){
      SettingsRelease();setNotice="Shared rules changed. Cancel and reopen Settings.";return false;
   }

   writeCount=0;
   for(int i=0;i<SET_COUNT;i++){
      if(!ChangedRule(i))continue;
      bool shared=SharedRule(i);
      string k=LocalPrefix()+(string)i;
      if(draft.value[i]!=original.value[i]){

         QueueSetting(shared?RM_CfgKey(setValues[i]):k,draft.value[i]);
      }
      if(draft.enabled[i]!=original.enabled[i]){

         QueueSetting(shared?RM_CfgKey(setFlags[i]):k+"F",(double)draft.enabled[i]);
      }
   }
   if(DraftChanged(2,9))QueueSetting(RM_CfgVerKey(),setVersion+1);
   for(int j=0;j<writeCount;j++){
      if(GlobalVariableSet(pendingWrites[j].key,pendingWrites[j].after)!=0)continue;
      for(int n=j-1;n>=0;n--){
         if(pendingWrites[n].existed)GlobalVariableSet(pendingWrites[n].key,pendingWrites[n].before);
         else GlobalVariableDel(pendingWrites[n].key);
      }
      SettingsRelease();setNotice="Storage error. Verify settings before retrying.";return false;
   }
   ApplyLocalRules(draft);
   if(DraftChanged(2,9))RM_CfgApply();
   SettingsRelease();
   GlobalVariablesFlush();
   ApplyRiskCeilings();
   return true;
}
