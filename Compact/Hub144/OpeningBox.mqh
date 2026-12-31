// Compact SOB controls. Stored per symbol like the existing enable switch.
string SOBKey(){return "EH142_SOB_"+Symbol();}
int SOBMarkets(){return (SOB_EnableTokyo?1:0)+(SOB_EnableLondon?2:0)+(SOB_EnableNewYork?4:0);}
void LoadSOBPanel(){
   bool legacy=!GlobalVariableCheck(SOBKey());
   string key=legacy?"EH141_SOB_"+Symbol():SOBKey();
   if(!GlobalVariableCheck(key))return;
   int state=(int)GlobalVariableGet(key);
   if(state<1 || (state&7)==0)return;
   SOB_EnableTokyo=(state&1)!=0;
   SOB_EnableLondon=(state&2)!=0;
   SOB_EnableNewYork=(state&4)!=0;
   SOB_ShowLastXDays=(legacy && (state&8)==0)?1:MathMin(365,state/16);
}
void SOBChip(string id,string text,int x,int y,int w,int h,bool on){
   VExtra(id,text,x,y,w,h);
   HubSetBg(VName(id),on?CLR_SUBTOGGLE_ACTIVE:CLR_INACTIVE_GRAY);
}
void SOBRow(string row,int x,int y,int w,int h){
   int b=w/3;
   if(row==BTN_SOB){
      int more=w/5;
      VShow(BTN_SOB,x,y,w-more,h);
      SOBChip("SOBMore",sobMore?"-":"...",x+w-more,y,more,h,sobMore);
      ObjectSetString(0,VName("SOBMore"),OBJPROP_TOOLTIP,"Markets and history length");
   }else if(row==VName("TYO")){
      SOBChip("TYO","TYO",x,y,b,h,SOB_EnableTokyo);
      SOBChip("LDN","LDN",x+b,y,b,h,SOB_EnableLondon);
      SOBChip("NY","NY",x+2*b,y,w-2*b,h,SOB_EnableNewYork);
   }else{
      int side=w/4;
      SOBChip("DaysLess","-",x,y,side,h,false);
      SOBChip("DaysN","Days "+(string)SOB_ShowLastXDays,x+side,y,w-2*side,h,SOB_ShowLastXDays>1);
      ObjectSetString(0,VName("DaysN"),OBJPROP_TOOLTIP,"0 or 1 = current day only. 2 = current and previous day.");
      SOBChip("DaysMore","+",x+w-side,y,side,h,false);
   }
}
bool SOBAction(string n){
   if(n==VName("SOBMore")){sobMore=!sobMore;return true;}
   if(n==VName("DaysLess") || n==VName("DaysMore")){
      SOB_ShowLastXDays=MathMax(0,MathMin(365,SOB_ShowLastXDays+(n==VName("DaysMore")?1:-1)));

   }else if(n==VName("TYO")){if(SOBMarkets()!=1)SOB_EnableTokyo=!SOB_EnableTokyo;}
   else if(n==VName("LDN")){if(SOBMarkets()!=2)SOB_EnableLondon=!SOB_EnableLondon;}
   else if(n==VName("NY")){if(SOBMarkets()!=4)SOB_EnableNewYork=!SOB_EnableNewYork;}
   else return false;
   GlobalVariableSet(SOBKey(),SOB_ShowLastXDays*16+SOBMarkets());
   if(sobVisible)SOB_Recalculate();
   return true;
}
