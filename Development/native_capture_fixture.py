"""Full public TOC, native row APIs and real secure-hook/event/job boundaries."""
from pathlib import Path
from job_fixture import runtime as base_runtime
D=Path(__file__).parent

def runtime():
    v=base_runtime()
    v.execute((D/'tests/native_recipe_fixture.lua').read_text('utf-8-sig'))
    v.execute("""
      RANK=350;CAP=450
      function GetSkillLineInfo(i)return NATIVE_LEARNED[i],false,nil,RANK,nil,nil,CAP end
      for _,f in ipairs(FRAMES)do
       if f.scripts.OnEvent and debug.getinfo(f.scripts.OnEvent).source=='Recipes.lua'then RecipeEvents=f;break end
      end
      assert(RecipeEvents,'Actual Recipes.lua native event frame missing')
      FILTER_CALLS={}
      for _,name in ipairs({'SetTradeSkillSubClassFilter','SetTradeSkillInvSlotFilter','TradeSkillOnlyShowMakeable','ExpandTradeSkillSubClass','CollapseTradeSkillSubClass','SetTradeSkillItemNameFilter'})do
       _G[name]=function(...)FILTER_CALLS[name]=(FILTER_CALLS[name]or 0)+1 end
      end
      function CloseTradeSkill()NativeEvent('TRADE_SKILL_CLOSE')end
      TradeSkillFrameEditBox=CreateFrame('EditBox');TradeSkillFrameEditBox:SetText('')
      function GetTradeSkillDescription(i)return 'Native description '..i end
      function GetTradeSkillCooldown(i)return i==2 and 60 or 0 end
      function GetTradeSkillTools()return 'Cooking Fire',true,'Native Tool',false end
      function MakeRecipes(n,offset)
       offset=offset or 0
       NATIVE_RECIPES.Cooking={{name='Food',header=true}}
       for i=1,n do
        local r={id=800000+i+offset,name='Native Food '..i,output=20000+i+offset,min=1,max=2,reagents={}}
        for j=1,8 do r.reagents[j]={30000+j,'Native reagent '..j,2}end
        NATIVE_RECIPES.Cooking[i+1]=r
       end
      end
      function NativeEvent(name)RecipeEvents.scripts.OnEvent(RecipeEvents,name)end
      function PumpCapture()RecipeEvents.scripts.OnUpdate(RecipeEvents,.1)end
      function StartCapture(event)
       NativeEvent(event or 'TRADE_SKILL_UPDATE');PumpCapture()
       assert(A.jobs.nativeRecipes,'Expected the actual sliced route, not the synchronous fallback')
      end
      function TickCapture()A:Tick(.016)end
      function DrainCapture()
       local callbacks=0
       while A.jobs.nativeRecipes do callbacks=callbacks+1;assert(callbacks<20000);TickCapture()end
       return callbacks
      end
      MakeRecipes(100)
    """)
    return v
