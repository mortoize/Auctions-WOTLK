local A=MortoizesAuctions
INIT();drain();MortoizeLocale_Mortoizes_Auctions=LANGUAGE
local checks=0
local function eq(value,expected,context)
 assert(value==expected,context..': '..tostring(value)..' / '..tostring(expected))
 checks=checks+1
end
local rank,cap=100,150
function GetSkillLineInfo(i) return NATIVE_LEARNED[i],false,nil,rank,0,0,cap end
local function recipe(id,name,kind)
 return {id=id,name=name,difficulty=kind,output=id+10,min=1,max=1,reagents={{2672,'Meat',1}}}
end
NATIVE_RECIPES.Cooking={{name='Alpha',header=true},recipe(33288,'Azure','easy'),recipe(2538,'Oak','trivial'),
 {name='Zulu',header=true},recipe(57423,'Zebra','optimal'),recipe(2542,'Apple','medium'),recipe(2545,'Acorn','easy')}
-- The output of the trainer-only gray recipe deliberately outranks every teaching item.
ITEMINFO={[2548]={itemLevel=300},[57433]={itemLevel=1}}
A:CaptureKnownRecipes()
local own=A:OwnRecipes()
own[16]={id=16,name='Weapon enchant',profession='Cooking',group='Zulu',link='enchant:16',outputs={},reagents={}}
NATIVE_PROFESSION='UNKNOWN'
A:ShowRecipePicker();local f=A.recipePicker
eq(f.filtered[1].name,'Zulu','highest matching group first')
eq(f.filtered[2].index,57423,'highest teaching item level first')
eq(f.rows[2].ilvlLabel:GetText(),'75','Fish Feast teaching item level shown')
eq(f.filtered[3].index,2545,'same level alphabetical')
eq(f.filtered[4].index,2542,'lower item level despite higher required level')
eq(f.selectedIndex,57423,'initial choice follows visible order')
eq(f.knowledge:GetText(),A:L('Skill-up chance','Skillup-esély')..' • '..A:L('High','Magas'),'snapshot works outside profession')
local tones={}
for i,button in ipairs(f.rows) do button.nameText.SetTextColor=function(_,r,g,b) tones[i]={r,g,b} end end
f.grouped:SetChecked(false);f.grouped.scripts.OnClick();A:RenderRecipePicker()
eq(f.filtered[1].index,57423,'flat order highest first')
eq(f.filtered[2].index,33288,'global second belongs to another group')
eq(tones[1][2],.5,'orange');eq(tones[2][2],.75,'green');eq(tones[4][2],1,'yellow')
eq(tones[5][1],.5,'gray')
f.rows[2].scripts.OnClick()
eq(f.filtered[5].levelText,'—','trainer-only does not inherit output ilvl')
eq(f.filtered[1].book,43017,'hover targets the teaching recipe')
f.search:SetText('Weapon enchant');f.search.scripts.OnTextChanged()
eq(f.rows[1].ilvlLabel:GetText(),'—','no fabricated level for a spell')
eq(f.knowledge:GetText(),A:L('Skill-up chance unknown. Open this profession to refresh.','A skillup-esélyhez nyisd meg a szakmaablakot.'),'old snapshot missing difficulty')
f.search:SetText('Zebra');f.search.scripts.OnTextChanged()
rank=101;f.scripts.OnEvent(f,'SKILL_LINES_CHANGED');f.scripts.OnUpdate(f,.3)
eq(f.knowledge:GetText(),A:L('Skill-up chance unknown. Open this profession to refresh.','A skillup-esélyhez nyisd meg a szakmaablakot.'),'changed rank invalidates stale difficulty')
NATIVE_PROFESSION='Cooking';NATIVE_RECIPES.Cooking[5].difficulty='medium';A:CaptureKnownRecipes()
eq(f.knowledge:GetText(),A:L('Skill-up chance','Skillup-esély')..' • '..A:L('Moderate','Közepes'),'live skill-up changes rank and difficulty')
rank=cap;f.scripts.OnEvent(f,'SKILL_LINES_CHANGED');f.scripts.OnUpdate(f,.3)
eq(f.knowledge:GetText(),A:L('Skill cap reached','Elérted a szakmaszint határát')..' (150/150)','cap accounts for training tier')
eq(tones[1][1],.5,'capped color gray')
return checks
