INIT();drain();local A=MortoizesAuctions;MortoizeLocale_Mortoizes_Auctions=LANGUAGE or 'huHU'
MOCK_FRAME.RegisterForClicks=function() end
RegisterStateDriver=function() end
GetNumSkillLines=function() return 1 end
GetSkillLineInfo=function() return 'Enchanting',false,nil,450 end
GetSpellInfo=function(id) if id==13262 then return 'Disenchant' end end
IsSpellKnown=function(id) return id==13262 end
ITEMINFO={
 [15210]={name='Raider Shortsword',quality=2,itemLevel=16,slot='INVTYPE_WEAPON'},
 [15211]={name='Militant Shortsword',quality=2,itemLevel=22,slot='INVTYPE_WEAPON'},
 [5191]={name='Cruel Barb',quality=3,itemLevel=24,slot='INVTYPE_WEAPON'},
 [18832]={name='Brutality Blade',quality=4,itemLevel=70,slot='INVTYPE_WEAPON'},
}
BAGS={[0]={{id=15210,count=1},{id=5191,count=1},{id=18832,count=1}},[-1]={{id=15211,count=1}}}
A.bankOpen=true;A:SnapshotBags(false);A:SnapshotBags(true)
local cfg=A:DEConfig();cfg.enabled=true;cfg.rules[1].bank=true;cfg.never['18832']=true
A:BuildDEIndex();drain();A:ShowDisenchant();A:RenderDisenchant()
assert(#A.deState.candidates==1 and #A.deState.bank==1,'layout fixture eligibility')
