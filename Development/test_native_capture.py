"""Native capture results, session/source lifetime, fallback and book consumers."""
import unittest
from native_capture_fixture import runtime

class NativeCaptureTests(unittest.TestCase):
    def test_native_event_builds_private_book_and_publishes_all_recipe_fields_atomically(self):
        v=runtime()
        v.execute("""
          A:CaptureKnownRecipes();Expected=Canon(A.db.nativeRecipes)
          A.db.nativeRecipes=nil;StartCapture();local co=A.jobs.nativeRecipes
          TickCapture();assert(A.jobs.nativeRecipes==co and A.db.nativeRecipes==nil)
          assert(DrainCapture()>=1);assert(Canon(A.db.nativeRecipes)==Expected)
          local r=A:RecipeByID(800001)
          assert(r.nativeIndex==2 and r.difficultyRank==350 and r.difficulty=='optimal' and r.nativeProfession==185)
          assert(r.description=='Native description 2' and r.tools=='Cooking Fire, Native Tool' and r.cooldownUntil==NOW+60)
          assert(#r==8 and #r.reagents==8 and r.nummade==1 and r.maxmade==2 and r.group=='Food')
          local old=A.db.nativeRecipes;local record=old[A:Character()];local recipes=record.recipes
          local before=Canon(old)
          for _,row in ipairs(NATIVE_RECIPES.Cooking)do if row.id then row.name=row.name..' updated'end end
          StartCapture();TickCapture()
          assert(A.db.nativeRecipes==old and record.recipes==recipes and Canon(old)==before)
          DrainCapture()
          assert(A.db.nativeRecipes~=old and A:OwnRecipes()~=recipes and Canon(old)==before)
          assert(A:RecipeByID(800001).name=='Native Food 1 updated')
        """)

    def test_original_caps_invalid_rows_aliases_and_other_characters_survive_sliced_capture(self):
        for count in (0,1,2999,3000,3001,4999,5000):
            with self.subTest(native_recipe_rows=count):
                v=runtime();v.globals().N=count
                v.execute("""
                  MakeRecipes(N)
                  local key=A:Character()
                  A.db.nativeRecipes={[key]={recipes={
                   ['skillet:old']={id='skillet:old',source='Skillet',profession='Cooking',name='Native Food 1',link='item:20001'}
                  },at=NOW-10,custom='preserved'}}
                  for i=1,8 do A.db.nativeRecipes['Alt'..i]={recipes={[i]={name='Alt '..i}},at=NOW-i}end
                  Before=A:Copy(A.db.nativeRecipes);Complete=A:CaptureKnownRecipes();Expected=Canon(A.db.nativeRecipes)
                  A.db.nativeRecipes=A:Copy(Before);StartCapture();DrainCapture()
                  assert(Canon(A.db.nativeRecipes)==Expected)
                """)
        v=runtime()
        v.execute("""
          A:CaptureKnownRecipes();local old=A:Copy(A.db.nativeRecipes)
          NATIVE_RECIPES.Cooking[2].reagents[1][3]=0
          local ok=A:CaptureKnownRecipes();assert(not ok);local expected=Canon(A.db.nativeRecipes)
          A.db.nativeRecipes=old;StartCapture();DrainCapture()
          assert(Canon(A.db.nativeRecipes)==expected and A:RecipeByID(800001).reagents[1][2]==2)
        """)

    def test_native_filter_header_and_search_changes_discard_draft_and_restart(self):
        changes=[
          "SetTradeSkillSubClassFilter(0,1)","SetTradeSkillInvSlotFilter(0,1)",
          "TradeSkillOnlyShowMakeable(true)","ExpandTradeSkillSubClass(0)",
          "CollapseTradeSkillSubClass(0)","SetTradeSkillItemNameFilter('changed')",
          "TradeSkillFrameEditBox:SetText('changed')",
        ]
        for change in changes:
            with self.subTest(change=change):
                v=runtime();v.execute("StartCapture();TickCapture();assert(A.db.nativeRecipes==nil)")
                v.execute(change);v.execute("""
                  TickCapture();assert(A.db.nativeRecipes==nil and A.jobs.nativeRecipes==nil)
                  PumpCapture();assert(A.jobs.nativeRecipes);DrainCapture();assert(A:Count(A:OwnRecipes())==100)
                """)

    def test_close_cancels_without_publication_or_reopening_and_releases_draft(self):
        v=runtime()
        v.execute("""
          StartCapture('TRADE_SKILL_SHOW');TickCapture()
          assert(A.recipePicker:IsShown() and A.recipePicker.status:GetText()==A:L('Reading','Olvasás'))
          local weak=setmetatable({A.jobs.nativeRecipes},{__mode='v'})
          CloseTradeSkill();TickCapture();PumpCapture()
          assert(not A.jobs.nativeRecipes and not A.db.nativeRecipes and not A.liveWorkshop)
          assert(not A.recipePicker:IsShown())
          collectgarbage('collect');collectgarbage('collect');assert(weak[1]==nil)
          StartCapture('TRADE_SKILL_SHOW');DrainCapture()
          assert(A.recipePicker:IsShown() and A:Count(A:OwnRecipes())==100)
          assert(A.recipePicker.status:GetText()~=A:L('Reading','Olvasás'))
        """)

    def test_profession_link_rank_count_and_native_updates_reject_old_observations(self):
        changes=[
          "NATIVE_PROFESSION='Tailoring'", "NATIVE_LINKED=true", "RANK=351",
          "table.remove(NATIVE_RECIPES.Cooking)",
          "NativeEvent('TRADE_SKILL_UPDATE')", "NativeEvent('SKILL_LINES_CHANGED')",
        ]
        for change in changes:
            with self.subTest(change=change):
                v=runtime();v.execute("StartCapture();TickCapture()");v.execute(change)
                v.execute("DrainCapture();assert(A.db.nativeRecipes==nil)")

    def test_recipe_writer_database_and_native_function_owners_reject_stale_publication(self):
        changes=[
          "A:CaptureSkilletRecipes()", "A:CaptureKnownRecipes()",
          "A.db=A:Copy(A.db)", "A.db.nativeRecipes={external={recipes={},at=NOW}}",
          "GetTradeSkillItemLink=function()return 'item:99999'end",
          "local old=A.CaptureKnownRecipes;A.CaptureKnownRecipes=function(self)return old(self)end",
          "local old=SetTradeSkillSubClassFilter;SetTradeSkillSubClassFilter=function(...)return old(...)end",
        ]
        for change in changes:
            with self.subTest(change=change):
                v=runtime();v.execute("StartCapture();TickCapture()");v.execute(change)
                v.execute("local expected=Canon(A.db.nativeRecipes);DrainCapture();assert(Canon(A.db.nativeRecipes)==expected)")

    def test_reentrant_native_row_and_final_guard_cannot_commit_a_mixed_book(self):
        for mode in ('row','final'):
            with self.subTest(mode=mode):
                v=runtime();v.globals().Mode=mode
                v.execute("""
                  local original=GetTradeSkillReagentInfo
                  local fired=false
                  GetTradeSkillReagentInfo=function(i,j)
                   if Mode=='row' and not fired and i==5 and j==2 then fired=true;NativeEvent('TRADE_SKILL_UPDATE')end
                   return original(i,j)
                  end
                  local rank=GetSkillLineInfo;local reads=0
                  local description=GetTradeSkillDescription;local lastRow=false
                  GetTradeSkillDescription=function(i)if i==101 then lastRow=true end;return description(i)end
                  local count=A.Count;local beforeFinalPublication=false
                  A.Count=function(self,rows)
                   if Mode=='final' and rows and rows[self:Character()] and rows~=self.db.nativeRecipes then beforeFinalPublication=true end
                   return count(self,rows)
                  end
                  GetSkillLineInfo=function(...)
                   reads=reads+1
                   if Mode=='final' and lastRow and beforeFinalPublication and not fired then
                    PublishedBeforeValidation=A:RecipeByID(800001)~=nil
                    fired=true;A.db.nativeRecipes={external={recipes={},at=NOW}}
                   end
                   return rank(...)
                  end
                  StartCapture();DrainCapture()
                  assert(not A:RecipeByID(800001) and not PublishedBeforeValidation)
                """)

    def test_unknown_capture_or_missing_native_capability_uses_original_sync_entry(self):
        for change in (
          "SetTradeSkillInvSlotFilter=nil", "hooksecurefunc=nil",
          "local old=A.CaptureKnownRecipes;A.CaptureKnownRecipes=function(self,...)assert(select('#',...)==0);Wrapped=(Wrapped or 0)+1;return old(self)end",
        ):
            with self.subTest(change=change):
                v=runtime();v.execute(change)
                v.execute("NativeEvent('TRADE_SKILL_UPDATE');PumpCapture();assert(not A.jobs.nativeRecipes and A:Count(A:OwnRecipes())==100)")
                if 'Wrapped' in change:self.assertEqual(v.globals().Wrapped,1)
        v=runtime()
        v.execute("""
          assert(select('#',A:CaptureKnownRecipes())==1)
          NATIVE_LINKED=true;assert(A:CaptureKnownRecipes()==true)
          NATIVE_LINKED=false;NATIVE_PROFESSION='UNKNOWN';assert(A:CaptureKnownRecipes()==true)
        """)

    def test_native_error_and_external_job_cancel_drop_private_recipe_graph(self):
        for mode in ('error','cancel'):
            with self.subTest(mode=mode):
                v=runtime();v.globals().Mode=mode
                v.execute("""
                  if Mode=='error' then
                   local original=GetTradeSkillDescription
                   GetTradeSkillDescription=function(i)if i==50 then error('native row failed')end;return original(i)end
                  end
                  StartCapture();local weak=setmetatable({A.jobs.nativeRecipes},{__mode='v'})
                  TickCapture()
                  if Mode=='cancel'then A.jobs.nativeRecipes=nil else DrainCapture()end
                  PumpCapture();collectgarbage('collect');collectgarbage('collect')
                  assert(weak[1]==nil and not A.db.nativeRecipes)
                """)

    def test_native_recipe_publication_preserves_material_and_live_craft_resolution(self):
        v=runtime()
        v.execute("""
          A:CaptureKnownRecipes()
          local expected=Canon({A:RecipeCatalog(),A:RecipeMaterials({{id=800001,count=2}},true,true)})
          A.db.nativeRecipes=nil;StartCapture();DrainCapture()
          assert(Canon({A:RecipeCatalog(),A:RecipeMaterials({{id=800001,count=2}},true,true)})==expected)
          local r=A:RecipeByID(800001);assert(r.spellLink=='enchant:800001' and r.nativeIndex==2)
          assert(r[1].link=='item:30001:0:0:0:0:0:0:0' and r[1].needed==2)
          local route=A:WorkshopRoute('Cooking')
          assert(A:QueueCraft(route,800002,2))
          local info=GetTradeSkillInfo
          GetTradeSkillInfo=function(i)local name,kind=info(i);return name,kind,5,true end
          GetTradeSkillTools=function()return 'Cooking Fire',true end
          assert(A:AvailableCrafts(route,800002)==5)
          local row,why,recipe=A:NextCraft(route,'manual')
          assert(row.id==800002 and row.index==3 and why=='ready' and recipe==A:RecipeByID(800002))
        """)

    def test_native_getter_close_during_job_creation_does_not_restart_closed_session(self):
        v=runtime()
        v.execute("""
          local line=GetTradeSkillLine;local fired=false
          GetTradeSkillLine=function()
           if not fired then fired=true;CloseTradeSkill()end
           return line()
          end
          NativeEvent('TRADE_SKILL_UPDATE');PumpCapture();TickCapture();PumpCapture()
          assert(not A.jobs.nativeRecipes and not A.db.nativeRecipes)
        """)

    def test_same_row_native_identity_change_during_reagent_read_discards_draft(self):
        v=runtime()
        v.execute("""
          local reagent=GetTradeSkillReagentInfo;local fired=false
          GetTradeSkillReagentInfo=function(i,j)
           if i==5 and j==2 and not fired then fired=true;NATIVE_RECIPES.Cooking[i].id=999888 end
           return reagent(i,j)
          end
          StartCapture();DrainCapture();assert(not A.db.nativeRecipes)
          PumpCapture();DrainCapture()
          assert(A:RecipeByID(999888) and not A:RecipeByID(800004))
        """)

    def test_native_close_hook_cancels_before_delayed_close_event_arrives(self):
        v=runtime()
        v.execute("""
          CloseTradeSkill=function()Closed=true end
          StartCapture();TickCapture();CloseTradeSkill();DrainCapture();PumpCapture()
          assert(Closed and not A.jobs.nativeRecipes and not A.db.nativeRecipes)
          NativeEvent('TRADE_SKILL_UPDATE');PumpCapture()
          assert(not A.jobs.nativeRecipes and not A.db.nativeRecipes)
        """)

    def test_pending_status_uses_existing_translation_in_all_ten_languages(self):
        for language in ('enUS','huHU','deDE','frFR','esES','esMX','ruRU','koKR','zhCN','zhTW'):
            with self.subTest(language=language):
                v=runtime();v.globals().Language=language
                v.execute("""
                  A.DocumentationLocale:SetSelection(Language)
                  StartCapture('TRADE_SKILL_SHOW')
                  assert(A.recipePicker.status:GetText()==A.DocumentationLocale:TextID('READING'))
                  DrainCapture();assert(A.recipePicker.status:GetText()~=A.DocumentationLocale:TextID('READING'))
                """)

    def test_failed_capture_clears_reading_status_and_preserves_existing_book(self):
        v=runtime()
        v.execute("""
          A:CaptureKnownRecipes();local before=Canon(A.db.nativeRecipes)
          GetTradeSkillDescription=function(i)if i==50 then error('native read failed')end;return 'updated'end
          StartCapture('TRADE_SKILL_SHOW')
          assert(A.recipePicker.status:GetText()==A:L('Reading','Olvasás'))
          DrainCapture();PumpCapture()
          assert(A.recipePicker.status:GetText()~=A:L('Reading','Olvasás'))
          assert(Canon(A.db.nativeRecipes)==before)
        """)

if __name__=='__main__':unittest.main()
