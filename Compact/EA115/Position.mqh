// Native MT4 drag handles leave chart scrolling and trade lines untouched.
string PosKey(string panel){return "RMCompact."+IntegerToString(ChartID())+"."+panel;}
int SavedAxis(string panel,string axis,int fallback,int limit){
   string k=PosKey(panel)+axis;
   int pos=GlobalVariableCheck(k)?(int)GlobalVariableGet(k):fallback;
   return MathMax(0,MathMin(limit,pos));
}
void SaveOrigin(string panel,int x,int y){
   GlobalVariableSet(PosKey(panel)+"X",x);
   GlobalVariableSet(PosKey(panel)+"Y",y);
}
void ResetOrigin(string panel){
   GlobalVariableDel(PosKey(panel)+"X");
   GlobalVariableDel(PosKey(panel)+"Y");
}
void MakeHandle(string name){
   ObjectSetInteger(0,name,OBJPROP_SELECTABLE,true);
   ObjectSetInteger(0,name,OBJPROP_SELECTED,false);
   ObjectSetInteger(0,name,OBJPROP_ZORDER,1000003);
   ObjectSetString(0,name,OBJPROP_TOOLTIP,"Double-click to select, then drag");
}
