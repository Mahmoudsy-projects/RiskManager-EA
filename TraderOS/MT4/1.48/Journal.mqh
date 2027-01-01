bool JHas(string list,int i){return StringFind(list,"|"+(string)i+"|")>=0;}
string JFlip(string list,int i){
   string token="|"+(string)i+"|";
   if(JHas(list,i))StringReplace(list,token,"|");
   else list+=(string)i+"|";
   return list;
}
bool JValid(string s){
   if(StringLen(s)<1 || StringLen(s)>50 || s=="N/A" || s=="—" || StringFind("=+-@",StringSubstr(s,0,1))>=0)return false;
   for(int i=0;i<StringLen(s);i++)
      if(StringGetCharacter(s,i)<32 || StringFind(",|<>\"&;\\:",StringSubstr(s,i,1))>=0)return false;
   return true;
}
int JFind(JItem &items[],int k,int p,string name){
   StringToLower(name);
   for(int i=0;i<ArraySize(items);i++){
      if(items[i].kind!=k || items[i].parent!=p)continue;
      string s=items[i].label;StringToLower(s);
      if(s==name)return i;
   }
   return -1;
}
int JAdd(JItem &items[],int k,int p,string name){
   int i=ArraySize(items);
   ArrayResize(items,i+1,32);
   items[i].kind=k;items[i].parent=p;items[i].enabled=true;items[i].label=name;
   return i;
}
bool JActive(JItem &items[],int i){
   return items[i].enabled && (items[i].kind!=2 || items[items[i].parent].enabled);
}
void JSeed(){
   ArrayResize(catalog,0);
   for(int i=0;i<4;i++)JAdd(catalog,0,-1,JValid(g_ctxLabels[i])?g_ctxLabels[i]:"Condition "+(string)(i+1));
   string emotions[];GetMentalStateOptions(emotions);
   for(int i=0;i<ArraySize(emotions);i++)JAdd(catalog,3,-1,emotions[i]);
   JAdd(catalog,3,-1,"Fear");
   string defaults[4]={"CYCLE_MATURITY","SPIKE_TRADING","CHANNEL_TRADING","RANGE_TRADING"};
   string setups[4]={"REJECTION_CANDLE,MTR_PB,MTR_LINE_BREAK,MTR_BREAKEVEN_RETEST,TR-BREAKOUT","BREAKOUT_CANDLE,SP2L_FIRST_PB_CANDLE,SP2L_50,BTB","TREND_LINE_TOUCH,PREVIOUS_LEG_50,REJECTION_CANDLE","EDGE_LIMIT,REJECTION_CANDLE"};
   for(int i=0;i<(g_stratCount>0?g_stratCount:4);i++){
      string s=g_stratCount>0?g_stratNames[i]:defaults[i],options[];
      if(!JValid(s)||JFind(catalog,1,-1,s)>=0)continue;
      int parent=JAdd(catalog,1,-1,s);
      if(g_stratCount>0)GetSetupsForStrategy(s,options);
      else StringSplit(setups[i],',',options);
      for(int z=0;z<ArraySize(options);z++)
         if(JValid(options[z]) && JFind(catalog,2,parent,options[z])<0)JAdd(catalog,2,parent,options[z]);
   }
}
int JIndex(int ticket){
   int root=GetRootTicket(ticket);
   for(int i=ArraySize(journal)-1;i>=0;i--)if(journal[i].root==root)return i;
   return -1;
}
string JName(int i){return i>=0 && i<ArraySize(catalog)?catalog[i].label:"N/A";}
string JNames(string list,int kind){
   string s="";
   for(int i=0;i<ArraySize(catalog);i++)if(catalog[i].kind==kind && JHas(list,i))s+=(s==""?"":"|")+JName(i);
   return s;
}
int JStatus(int ticket){
   int i=JIndex(ticket);
   if(i>=0){
      if(journal[i].strat>=0 && journal[i].setup>=0)return 2;
      return (journal[i].strat>=0 || journal[i].conditions!="|" || journal[i].emotions!="|")?1:0;
   }
   int old=FindTagIndex(ticket);
   if(old>=0 && g_tagStrategy[old]!="" && g_tagSetup[old]!="")return 2;
   return (old>=0 || FindCtxTagIndex(ticket)>=0)?1:0;
}
string JState(int ticket){int s=JStatus(ticket);return s==2?"Complete":s==1?"Incomplete":"Untagged";}
string JField(int ticket,int f){
   int i=JIndex(ticket);if(i<0)return "";
   JRecord r;r=journal[i];
   if(f==0)return JNames(r.conditions,0);
   if(f==1)return JNames(r.available,0);
   if(f==2)return (string)r.strat;
   if(f==3)return (string)r.setup;
   if(f==4)return r.emotions;
   return r.conditions;
}
string JHeader(int rev,int n,int m){return "RM128\t"+(string)rev+"\t"+(string)n+"\t"+(string)m;}
int JOpen(string file){return FileOpen(file,FILE_READ|FILE_TXT|FILE_UNICODE|FILE_SHARE_READ);}
bool JRead(){
   if(!FileIsExist(jFile)){
      if(jVersion>0)return false;
      JSeed();ArrayResize(journal,0);jVersion=0;return true;
   }
   int h=JOpen(jFile);if(h<0)return false;
   string a[];
   bool ok=StringSplit(FileReadString(h),9,a)==4 && a[0]=="RM128";
   if(!ok){FileClose(h);return false;}
   int v=(int)StringToInteger(a[1]),n=(int)StringToInteger(a[2]),m=(int)StringToInteger(a[3]);
   JItem tmp[];JRecord rows[];
   ok=v>0 && n>=4 && m>=0 && (ulong)n+(ulong)m<=FileSize(h);
   for(int i=0;ok && i<n;i++){
      if(StringSplit(FileReadString(h),9,a)!=4){ok=false;break;}
      int k=(int)StringToInteger(a[0]),p=(int)StringToInteger(a[1]);
      if(k<0||k>3||(k==2?(p<0||p>=i||tmp[p].kind!=1):p!=-1)||!JValid(a[3])){ok=false;break;}
      JAdd(tmp,k,p,a[3]);tmp[i].enabled=a[2]=="1";
   }
   for(int i=0;ok && i<m;i++){
      if(StringSplit(FileReadString(h),9,a)!=6){ok=false;break;}
      int s=(int)StringToInteger(a[1]),u=(int)StringToInteger(a[2]);
      if(s < -1 || u < -1 || s>=n || u>=n || (s>=0 && tmp[s].kind!=1) || (u>=0 && (tmp[u].kind!=2||tmp[u].parent!=s))){ok=false;break;}
      ArrayResize(rows,i+1,128);
      rows[i].root=(int)StringToInteger(a[0]);rows[i].strat=s;rows[i].setup=u;
      rows[i].conditions=a[3];rows[i].emotions=a[4];rows[i].available=a[5];
   }
   ok=ok && FileReadString(h)=="END";FileClose(h);
   if(!ok)return false;
   ArrayResize(catalog,n);for(int i=0;i<n;i++)catalog[i]=tmp[i];
   ArrayResize(journal,m);for(int i=0;i<m;i++)journal[i]=rows[i];
   jVersion=v;return true;
}
bool JWrite(JItem &items[],bool tag){
   int at=tag?JIndex(g_tagSelectedTicket):-1,n=ArraySize(items),m=ArraySize(journal);
   if(tag && at<0)at=m++;
   string file=jFile+".tmp";
   int h=FileOpen(file,FILE_WRITE|FILE_TXT|FILE_UNICODE);if(h<0)return false;
   bool ok=FileWriteString(h,JHeader(jVersion+1,n,m)+"\r\n")>0;
   for(int i=0;ok && i<n;i++)
      ok=FileWriteString(h,(string)items[i].kind+"\t"+(string)items[i].parent+"\t"+(items[i].enabled?"1":"0")+"\t"+items[i].label+"\r\n")>0;
   for(int i=0;ok && i<m;i++){
      JRecord r;if(i==at)r=editing;else r=journal[i];
      ok=FileWriteString(h,(string)r.root+"\t"+(string)r.strat+"\t"+(string)r.setup+"\t"+r.conditions+"\t"+r.emotions+"\t"+r.available+"\r\n")>0;
   }
   ok=ok && FileWriteString(h,"END\r\n")>0;FileFlush(h);FileClose(h);
   if(!ok || (jVersion>0 && !FileCopy(jFile,0,jFile+".bak",FILE_REWRITE)))return false;
   if(!FileMove(file,0,jFile,FILE_REWRITE))return false;
   GlobalVariableSet(jSignal,jVersion+1);
   return JRead();
}
bool JCommit(JItem &items[],bool tag){
   int lock=FileOpen(jFile+".lock",FILE_WRITE|FILE_BIN);if(lock<0)return false;
   bool ok=jVersion==jBase && jVersion>=0;
   if(FileIsExist(jFile)){
      int h=JOpen(jFile);
      if(h<0)ok=false;
      else{
         ok=ok && FileReadString(h)==JHeader(jBase,ArraySize(catalog),ArraySize(journal));
         FileClose(h);
      }
   }else ok=ok && jBase==0;
   if(ok)ok=JWrite(items,tag);
   FileClose(lock);return ok;
}
void JInit(){
   uint hash=0;string server=AccountServer();
   for(int i=0;i<StringLen(server);i++)hash=hash*31+StringGetCharacter(server,i);
   jSignal="RM128_"+(string)hash+"_"+(string)AccountNumber()+"_"+(string)MagicNumber;
   jFile=jSignal+".tsv";
   if(!JRead())Print("Journal unavailable: ",jFile);
}
void JSync(){
   if(g_tagWindowOpen || (settingsOpen && setTab==2))return;
   if(GlobalVariableCheck(jSignal)&&GlobalVariableGet(jSignal)>jVersion)JRead();
}
void JSelect(int ticket){
   RM_EnsureSnapshot(ticket);g_tagSelectedTicket=ticket;jPage=0;g_tagStep=1;
   int pos=JIndex(ticket);
   if(pos>=0){editing=journal[pos];return;}
   editing.root=GetRootTicket(ticket);
   editing.strat=JFind(catalog,1,-1,GetTagStrategy(ticket));
   editing.setup=JFind(catalog,2,editing.strat,GetTagSetup(ticket));
   int e=JFind(catalog,3,-1,GetTagMentalStateRaw(ticket));
   editing.emotions=e>=0?JFlip("|",e):"|";
   editing.conditions="|";editing.available="|";
   if(GetCtxLevelBool(ticket))editing.conditions=JFlip(editing.conditions,0);
   if(GetCtxCycleBool(ticket))editing.conditions=JFlip(editing.conditions,1);
   if(GetCtxTimeBool(ticket))editing.conditions=JFlip(editing.conditions,2);
   if(GetCtxCandleBool(ticket))editing.conditions=JFlip(editing.conditions,3);
   if(GetCtxNoneBool(ticket))editing.conditions="|-1|";
}
void JBtn(string key,int x,int y,int w,int h,string t,color c){
   string name=TAG_WIN_PREFIX+key;
   BtnC(name,x,y,w,h-GP,ShortTagText(t,36),c,0,8);
   ObjectSetInteger(0,name,OBJPROP_ZORDER,1900000);
   ObjectSetString(0,name,OBJPROP_TOOLTIP,t);
}
bool JSelected(int i){
   int k=catalog[i].kind;
   if(k==0)return JHas(editing.conditions,i);
   if(k==3)return JHas(editing.emotions,i);
   return k==1?editing.strat==i:editing.setup==i;
}
void BuildTagWindow(){
   ObjectsDeleteAll(0,TAG_WIN_PREFIX);
   if(!g_tagWindowOpen)return;
   string labels[];int ids[],n=0;
   if(g_tagStep==0)n=BuildTodayTicketList(labels);
   else{
      if(g_tagStep==1){ArrayResize(ids,1);ids[0]=-1;n=1;}
      for(int i=0;i<ArraySize(catalog);i++){
         if(catalog[i].kind!=g_tagStep-1 || (!JActive(catalog,i)&&!JSelected(i)))continue;
         if(g_tagStep==3 && catalog[i].parent!=editing.strat)continue;
         ArrayResize(ids,n+1);ids[n++]=i;
      }
   }
   int row=SC(26),cap=MathMax(1,MathMin(9,(barY-2*GP)/row-3));
   jPages=MathMax(1,(n+cap-1)/cap);jPage=MathMin(jPages-1,jPage);
   int start=jPage*cap,end=MathMin(n,start+cap);
   jH=(MathMax(1,end-start)+2+(jPages>1?1:0))*row+2*GP;
   jW=MathMin(dashboardW,SC(264));
   jX=MathMax(0,MathMin(dashboardW-jW,dashboardX>=jW+GP?dashboardX-GP-jW:dashboardX+PW+GP));
   jY=MathMax(0,MathMin(dashboardY,barY-jH));
   int x=jX+GP,y=jY+GP,w=jW-2*GP;
   RectC(TAG_WIN_PREFIX+"BG",jX,jY,jW,jH,TH_PANEL_BG,0);
   ObjectSetInteger(0,TAG_WIN_PREFIX+"BG",OBJPROP_ZORDER,1899999);
   JBtn("Header",x,y,w-row,row,g_tagStep==0?"Tag Trades":(string)g_tagStep+"/4  "+jTitles[g_tagStep-1]+"  #"+(string)g_tagSelectedTicket,TH_TAB);
   JBtn("Close",x+w-row,y,row,row,"X",TH_TAB);y+=row;
   if(!n){JBtn("Empty",x,y,w,row,g_tagStep==0?"No trades":g_tagStep==3?"Select strategy / add setups":"No active items",TH_TAB);y+=row;}
   for(int z=start;z<end;z++){
      if(g_tagStep==0){
         int t=g_tagTodayTickets[z],s=JStatus(t);
         JBtn("Trade"+(string)t,x,y,w,row,JState(t)+" "+labels[z],s==2?clrPaleGreen:s==1?clrOrange:clrMistyRose);
         ObjectSetInteger(0,TAG_WIN_PREFIX+"Trade"+(string)t,OBJPROP_COLOR,clrBlack);
      }else{
         int i=ids[z];
         bool selected=i<0?JHas(editing.conditions,-1):JSelected(i);
         JBtn("Pick"+(string)i,x,y,w,row,i<0?"None":JName(i)+(JActive(catalog,i)?"":" (off)"),selected?TH_TAB_ACTIVE:TH_BTN);
      }
      y+=row;
   }
   if(jPages>1){
      JBtn("Prev",x,y,w/3,row,"<",TH_TAB);
      JBtn("Page",x+w/3,y,w/3,row,(string)(jPage+1)+" / "+(string)jPages,TH_TAB);
      JBtn("More",x+2*w/3,y,w/3,row,">",TH_TAB);y+=row;
   }
   if(g_tagStep>0){
      JBtn("Back",x,y,w/4,row,"Back",TH_TAB);
      if(g_tagStep<4)JBtn("Next",x+w/4,y,w/4,row,"Next",TH_TAB);
      JBtn("Save",x+w/2,y,w/2,row,editing.setup>=0?"Save Tag":"Save Partial",TH_TAB_ACTIVE);
   }else JBtn("Close2",x,y,w,row,"Close",TH_TAB);
   ChartRedraw();
}
void JournalClick(string sp){
   string k=StringSubstr(sp,StringLen(TAG_WIN_PREFIX));
   if(k=="Close"||k=="Close2"){CloseTagWindow();return;}
   if(k=="Prev")jPage=(jPage+jPages-1)%jPages;
   else if(k=="More")jPage=(jPage+1)%jPages;
   else if(k=="Back"){
      if(g_tagStep==1&&directTicket>=0){CloseTagWindow();return;}
      g_tagStep=MathMax(0,g_tagStep-1);jPage=0;
   }else if(k=="Next" && g_tagStep<4){g_tagStep++;jPage=0;}
   else if(StringFind(k,"Trade")==0 && g_tagStep==0)JSelect((int)StringToInteger(StringSubstr(k,5)));
   else if(StringFind(k,"Pick")==0){
      int i=(int)StringToInteger(StringSubstr(k,4));
      if(i<0 && g_tagStep==1)editing.conditions=JHas(editing.conditions,-1)?"|":"|-1|";
      else if(i>=0 && i<ArraySize(catalog) && catalog[i].kind==g_tagStep-1){
         if(g_tagStep==1)editing.conditions=JFlip(JHas(editing.conditions,-1)?"|":editing.conditions,i);
         if(g_tagStep==2){if(i!=editing.strat)editing.setup=-1;editing.strat=i;g_tagStep=3;jPage=0;}
         else if(g_tagStep==3 && catalog[i].parent==editing.strat){editing.setup=i;g_tagStep=4;jPage=0;}
         else if(g_tagStep==4)editing.emotions=JFlip(editing.emotions,i);
      }
   }else if(k=="Save" && g_tagStep>0){
      if(!DirectSaveAllowed())return;
      if(editing.strat<0 && editing.conditions=="|" && editing.emotions=="|"){SetStatus("Select a tag first",clrOrange);return;}
      RM_EnsureSnapshot(g_tagSelectedTicket);editing.root=GetRootTicket(g_tagSelectedTicket);
      for(int i=0;i<ArraySize(catalog);i++)if(catalog[i].kind==0 && JActive(catalog,i) && !JHas(editing.available,i))editing.available=JFlip(editing.available,i);
      if(!JCommit(catalog,true)){Alert("Journal not saved. Reopen Tag Trades and retry.");return;}
      SetStatus(JState(g_tagSelectedTicket)+" #"+(string)g_tagSelectedTicket,clrLightGreen);
      CloseTagWindow();UpdateUntaggedReminder();return;
   }
   BuildTagWindow();
}

int JPartialCount(){return jPartial;}

