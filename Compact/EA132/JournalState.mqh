// Journal only. IDs are append-only array positions. No order APIs.
struct JItem {int kind,parent; bool enabled; string label;};
struct JRecord {int root,strat,setup; string conditions,emotions,available;};
JItem catalog[],work[];
JRecord journal[],editing;
string jFile,jSignal;
int jVersion=-1,jBase=-1,jPartial=0;
string jTitles[4]={"Entry Conditions","Strategies","Setups","Emotions"};
int jPage=0,jPages=1,jX,jY,jW,jH;
