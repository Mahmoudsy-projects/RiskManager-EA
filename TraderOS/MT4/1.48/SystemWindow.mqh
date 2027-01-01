// Optional Persian keyboard mapping for terminals whose edit control uses ANSI.
bool jFa=false;
string JConvert(string s,bool toFa){
   string keys="qwertyuiop[]asdfghjkl;'zxcvbnm,`CH",letters="ضصثقفغعهخحجچشسیبلاتنمکگظطزرذدئوپژآ";
   string src=toFa?keys:letters,dst=toFa?letters:keys,out="";
   for(int i=0;i<StringLen(s);i++){
      string c=StringSubstr(s,i,1);
      int pos=StringFind(src,c);
      out+=(pos<0?c:StringSubstr(dst,pos,1));
   }
   return out;
}
// Trading System has its own draft, independent of risk settings.
int jKind=-1,jEdit=-2,jParent=-1;
string jText="";
bool jDirty=false;
void JCapture(){
   if(jEdit!=-2 && ObjectFind(0,SetID("E0"))>=0)jText=ObjectGetString(0,SetID("E0"),OBJPROP_TEXT);
}
int jStrategy=-1,jStrategyPage=0,jListPage=0;
bool JChoosing(){return jKind==2 && jStrategy<0;}
bool JListed(int i){
   if(JChoosing())return work[i].kind==1;
   return work[i].kind==jKind && (jKind!=2 || work[i].parent==jStrategy);
}
int JSetupCount(int p){
   int n=0;
   for(int i=0;i<ArraySize(work);i++)if(work[i].kind==2 && work[i].parent==p)n++;
   return n;
}
void JOpenSettings(){
   if(barY<SC(213)){setNotice="Enlarge chart for Trading System.";SetFooter();return;}
   if(DraftChanged()){setNotice="Save or cancel rule changes first.";SetFooter();return;}
   if(!JRead()){setNotice="Journal unavailable. Check Files.";SetFooter();return;}
   jBase=jVersion;jKind=-1;jEdit=-2;jDirty=false;setPage=0;setTab=2;setNotice="";
   ArrayResize(work,ArraySize(catalog));
   for(int i=0;i<ArraySize(work);i++)work[i]=catalog[i];
   RenderSettings();
}
void JSystem(int x,int y,int w,int row){
   if(jKind<0){
      for(int k=0;k<4;k++){
         int n=0,total=0;
         for(int i=0;i<ArraySize(work);i++)if(work[i].kind==k){total++;if(JActive(work,i))n++;}
         SetButton("Cat"+(string)k,x,y+row*k,w,row-GP,jTitles[k]+"     "+(string)n+" / "+(string)total,TH_BTN);
      }
      if(setNotice=="")setNotice="Active / total   |   Select a category to edit.";
   }else{
      SetButton("Back",x,y,w/4,row-GP,"< Back",TH_TAB);
      string title=JChoosing()?"Select Strategy":jKind==2?work[jStrategy].label:jTitles[jKind];
      SetLabel("Category",x+w/4+GP,y,(JChoosing()?3*w/4:w/2)-GP,row,title,TH_WHITE);
      if(!JChoosing())SetButton(jEdit==-2?"Add":"Done",x+3*w/4,y,w/4,row-GP,jEdit==-2?"+ Add":"Done",TH_TAB_ACTIVE);
      y+=row;
      if(jEdit!=-2){
         if(jKind==2){
            SetLabel("Parent",x,y,w,row,"Strategy: "+work[jParent].label,TH_WHITE);y+=row;
         }
         SetLabel("Hint",x,y,3*w/4,row,jFa?"Persian keys (type in EN)":jEdit<0?"New name":"Edit name",TH_WHITE);
         SetButton("Lang",x+3*w/4,y,w/4,row-GP,jFa?"FA":"EN",jFa?TH_TAB_ACTIVE:TH_TAB);
         SetEdit(0,x,y+row,w,row-GP);
         ObjectSetString(0,SetID("E0"),OBJPROP_TOOLTIP,"Enter a name");
         ObjectSetString(0,SetID("E0"),OBJPROP_FONT,"Tahoma");
         ObjectSetString(0,SetID("E0"),OBJPROP_TEXT,jText);
         if(setNotice=="")setNotice=jFa?"Type Persian key positions with Windows set to EN.":"Done adds to draft. Save & Apply commits it.";
      }else{
         int skip=setPage*(setRows-1),shown=0;
         for(int i=0;i<ArraySize(work)&&shown<setRows-1;i++){
            if(!JListed(i))continue;
            if(skip>0){skip--;continue;}
            string t=work[i].label;
            if(JChoosing()){
               string key="Select"+(string)i;
               SetButton(key,x,y,w,row-GP,ShortTagText(t,26)+(work[i].enabled?"":" (OFF)")+"   ["+(string)JSetupCount(i)+"]  >",TH_BTN);
               ObjectSetString(0,SetID(key),OBJPROP_TOOLTIP,t);
               y+=row;shown++;continue;
            }
            SetButton("Edit"+(string)i,x,y,3*w/4,row-GP,ShortTagText(t,32),TH_BTN);
            ObjectSetString(0,SetID("Edit"+(string)i),OBJPROP_TOOLTIP,t);
            SetButton("Use"+(string)i,x+3*w/4,y,w/4,row-GP,!work[i].enabled?"OFF":JActive(work,i)?"ON":"Hidden",JActive(work,i)?TH_TAB_ACTIVE:TH_TAB);
            y+=row;shown++;
         }
         if(!shown)SetLabel("Empty",x,y,w,row,JChoosing()?"Add a strategy in Strategies first.":"No items yet. Click + Add.",TH_NEUTRAL);
         if(setNotice=="" && JChoosing())setNotice="Select a strategy. [ ] shows its setup count.";
         if(setNotice=="")setNotice="Click a name to edit. OFF keeps existing tags.";
      }
   }
   SetFooter();
}
bool JFinish(){
   if(jEdit==-2)return true;
   StringTrimLeft(jText);StringTrimRight(jText);
   string name=jFa?JConvert(jText,true):jText;
   if(StringFind(name,"?")>=0){setNotice="For Persian, choose FA and type with EN keyboard.";return false;}
   if(!JValid(name)){setNotice="Use 1-50 characters without separators or markup.";return false;}
   int match=JFind(work,jKind,jParent,name);
   if(match>=0 && match!=jEdit){setNotice="This name already exists.";return false;}
   if(jEdit<0){JAdd(work,jKind,jParent,name);setPage=ArraySize(work);}
   else setPage=jListPage;
   if(jEdit>=0)work[jEdit].label=name;
   jDirty=true;jEdit=-2;return true;
}
void JSettingsClick(string k){
   JCapture();setNotice="";
   if(k=="X"||k=="footCancel"){
      if(k=="X" && (jDirty||jEdit!=-2)&&!setDiscard){setDiscard=true;setNotice="Discard changes? Click X again.";SetFooter();return;}
      CloseSettings();return;
   }
   setDiscard=false;
   if(k=="footSave"){
      if(JFinish()){
         if(!jDirty||JCommit(work,false)){CloseSettings();SetStatus("Trading System saved",clrLightGreen);return;}
         setNotice="Save failed or changed elsewhere. Reopen Settings.";
      }
   }else if(k=="Rules"||k=="Manage"){
      if(jDirty||jEdit!=-2)setNotice="Save or cancel Trading System changes first.";
      else {setTab=k=="Rules"?0:1;setPage=0;}
   }else if(k=="Reset")ResetOrigin("Settings");
   else if(k=="footPrev")setPage=(setPage+setPages-1)%setPages;
   else if(k=="footNext")setPage=(setPage+1)%setPages;
   else if(k=="Back"){
      if(jEdit!=-2){jEdit=-2;setPage=jListPage;}
      else if(jKind==2 && jStrategy>=0){jStrategy=-1;setPage=jStrategyPage;}
      else {jKind=-1;setPage=0;}
   }else if(StringFind(k,"Cat")==0){
      jKind=(int)StringToInteger(StringSubstr(k,3));jStrategy=-1;setPage=0;
   }else if(JChoosing() && StringFind(k,"Select")==0){
      jStrategyPage=setPage;jStrategy=(int)StringToInteger(StringSubstr(k,6));setPage=0;
   }else if(k=="Add" && !JChoosing()){
      jParent=jKind==2?jStrategy:-1;jListPage=setPage;
      jFa=false;jText="";jEdit=-1;
   }else if(k=="Lang")jFa=!jFa;
   else if(k=="Done")JFinish();
   else if(StringFind(k,"Edit")==0){
      jListPage=setPage;jEdit=(int)StringToInteger(StringSubstr(k,4));jParent=work[jEdit].parent;jText=work[jEdit].label;jFa=JConvert(jText,false)!=jText;if(jFa)jText=JConvert(jText,false);
   }else if(StringFind(k,"Use")==0){
      int i=(int)StringToInteger(StringSubstr(k,3));work[i].enabled=!work[i].enabled;jDirty=true;
   }
   RenderSettings();
}

void JDimensions(int head,int foot,int row){
   int n=0;
   for(int i=0;i<ArraySize(work);i++)if(JListed(i))n++;
   setRows=MathMax(2,MathMin(8,(barY-head-foot)/row));
   setPages=(jKind<0||jEdit!=-2)?1:MathMax(1,(n+setRows-2)/(setRows-1));
   setPage=MathMin(setPage,setPages-1);
   int rows=(jKind<0||jEdit!=-2)?4:MathMax(2,MathMin(n+1,setRows));
   setH=head+foot+rows*row;
}

