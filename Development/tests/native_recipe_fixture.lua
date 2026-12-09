-- Native API observations; deliberately independent of any Skillet cache.
NATIVE_PROFESSION='Cooking';NATIVE_LINKED=false
NATIVE_LEARNED={'Cooking','Tailoring'}
NATIVE_RECIPES={
 Cooking={{name='Food',header=true},{id=2538,name='Charred Wolf Meat',output=2679,min=1,max=1,reagents={{2672,'Stringy Wolf Meat',1}}},{id=2539,name='Spiced Wolf Meat',output=2680,min=1,max=1,reagents={{2672,'Stringy Wolf Meat',1},{2678,'Mild Spices',1}}}},
 Tailoring={{name='Materials',header=true},{id=2963,name='Bolt of Linen Cloth',output=2996,min=1,max=1,reagents={{2589,'Linen Cloth',2}}},{name='Armor',header=true},{id=2385,name='Brown Linen Vest',output=2568,min=1,max=1,reagents={{2996,'Bolt of Linen Cloth',1},{2320,'Coarse Thread',1}}}},
}
function GetNumSkillLines() return #NATIVE_LEARNED end
function GetSkillLineInfo(i) return NATIVE_LEARNED[i],false end
function GetTradeSkillLine() return NATIVE_PROFESSION end
function IsTradeSkillLinked() return NATIVE_LINKED end
function GetNumTradeSkills() return #(NATIVE_RECIPES[NATIVE_PROFESSION] or {}) end
function GetTradeSkillInfo(i) local r=NATIVE_RECIPES[NATIVE_PROFESSION][i];return r.name,r.header and 'header' or r.difficulty or 'optimal',0,true end
function GetTradeSkillRecipeLink(i) local r=NATIVE_RECIPES[NATIVE_PROFESSION][i];return r.id and ('enchant:'..r.id) end
function GetTradeSkillItemLink(i) local r=NATIVE_RECIPES[NATIVE_PROFESSION][i];return r.output and link(r.output) or ('enchant:'..r.id) end
function GetTradeSkillNumMade(i) local r=NATIVE_RECIPES[NATIVE_PROFESSION][i];return r.min,r.max end
function GetTradeSkillNumReagents(i) return #NATIVE_RECIPES[NATIVE_PROFESSION][i].reagents end
function GetTradeSkillReagentInfo(i,j) local r=NATIVE_RECIPES[NATIVE_PROFESSION][i].reagents[j];return r[2],'icon',r[3],0 end
function GetTradeSkillReagentItemLink(i,j) return link(NATIVE_RECIPES[NATIVE_PROFESSION][i].reagents[j][1]) end
function GetTradeSkillIcon(i) return 'Interface\\Icons\\INV_Misc_Food_14' end
