"""Actual own UI callbacks -> shared current native book -> current UI consumers."""
import unittest
from native_capture_fixture import runtime

def fixture():
    v=runtime()
    v.execute("""
      function RefreshButton(parent)
       for _,f in ipairs(FRAMES)do
        if f:GetParent()==parent and f.scripts.OnClick and f.GetText and f:GetText()==A:L('Refresh','Frissítés')then return f end
       end
       error('Actual Refresh button was not found')
      end
      function AssertPrivateManualCapture()
       assert(A.jobs.nativeRecipes,'Own manual callback still called synchronous capture')
       assert(A.db.nativeRecipes==nil,'Manual callback published before native job ran')
       TickCapture();assert(A.jobs.nativeRecipes and A.db.nativeRecipes==nil)
       DrainCapture();DrainJobs()
       assert(A:Count(A:OwnRecipes())==100 and A:RecipeByID(800001).difficultyRank==350)
      end
    """)
    return v

class ManualRecipeCaptureTests(unittest.TestCase):
    def test_request_coalesces_current_native_work_and_keeps_default_sync_contract(self):
        v=fixture()
        v.execute("""
          assert(A:RequestKnownRecipes()==nil)
          local co=A.jobs.nativeRecipes;assert(co)
          A:RequestKnownRecipes();assert(A.jobs.nativeRecipes==co)
          AssertPrivateManualCapture()
          assert(select('#',A:CaptureKnownRecipes())==1 and A:CaptureKnownRecipes()==true)
        """)

    def test_recipe_picker_open_uses_sliced_capture_and_refreshes_completed_catalog(self):
        v=fixture()
        v.execute("""
          A:ShowRecipePicker()
          assert(A.recipePicker:IsShown() and A.recipePicker.status:GetText()==A:L('Reading','Olvasás'))
          AssertPrivateManualCapture()
          assert(#A.recipePicker.catalog.Cooking==100 and A.recipePicker.status:GetText()~=A:L('Reading','Olvasás'))
        """)

    def test_existing_workspace_recipe_open_uses_sliced_capture(self):
        v=fixture()
        v.execute("""
          A:ShowRecipePicker(nil,true);local frame=A.recipePicker;frame:Hide()
          A:OpenTool('recipes')
          assert(A.recipePicker==frame and frame:IsShown())
          AssertPrivateManualCapture();assert(#frame.catalog.Cooking==100)
        """)

    def test_recipe_rescan_button_uses_sliced_capture(self):
        v=fixture()
        v.execute("""
          A:ShowRecipePicker('185',true)
          local f=A.recipePicker;assert(f.profession.value=='Cooking')
          f.rescan.scripts.OnClick(f.rescan)
          AssertPrivateManualCapture();assert(#f.catalog.Cooking==100)
        """)

    def test_profession_guide_refresh_button_dirties_current_guide_after_publication(self):
        v=fixture()
        v.execute("""
          A:ShowProfessionGuideFromAH('185')
          local f=A.professionGuide;local button=RefreshButton(f)
          button.scripts.OnClick(button);f.dirty=false
          AssertPrivateManualCapture();assert(f.dirty)
          f.scripts.OnUpdate(f,.4);assert(not f.dirty and f.skill:GetText()=='350')
        """)

    def test_profession_panel_refresh_button_consumes_current_completed_recipe_book(self):
        v=fixture()
        v.execute("""
          A.ah=true;A:ShowWindow('Professions')
          local p=A.panels.Professions;p.route:SetValue('185')
          local progress=A.RefreshProfessionProgress
          A.RefreshProfessionProgress=function(self,...)
           if self:RecipeByID(800001)then PostPublicationRefresh=true end
           return progress(self,...)
          end
          p.detectButton.scripts.OnClick(p.detectButton)
          AssertPrivateManualCapture()
          assert(PostPublicationRefresh and p.route.value=='185' and p.detectedSkill==350 and p.materials and p.needsSignature)
        """)

    def test_completion_keeps_changed_picker_and_guide_routes_and_does_not_reopen_hidden_view(self):
        v=fixture()
        v.execute("""
          A:ShowRecipePicker();TickCapture()
          local f=A.recipePicker
          f.profession:SetValue('Tailoring');f.selectedIndex=2963;A:RenderRecipePicker()
          DrainCapture()
          assert(f.profession.value=='Tailoring' and not f.selectedIndex)
          A:RequestKnownRecipes();f:Hide();DrainCapture()
          assert(not f:IsShown())
          A:ShowProfessionGuideFromAH('185')
          local guide=A.professionGuide;local button=RefreshButton(guide)
          button.scripts.OnClick(button)
          guide.route:SetValue('197');guide.manual=true;guide.skill:SetText('99')
          DrainCapture();guide.scripts.OnUpdate(guide,.4)
          assert(guide.route.value=='197' and guide.manual and guide.skill:GetText()=='99')
        """)

    def test_request_preserves_unknown_wrapper_and_missing_capability_synchronous_fallback(self):
        for mode in ('wrapper','missing','closed'):
            with self.subTest(mode=mode):
                v=fixture();v.globals().Mode=mode
                v.execute("""
                  local original=A.CaptureKnownRecipes
                  if Mode=='wrapper'then
                   A.CaptureKnownRecipes=function(self,...)assert(select('#',...)==0);Calls=(Calls or 0)+1;return original(self)end
                  end
                  if Mode=='missing'then SetTradeSkillInvSlotFilter=nil end
                  if Mode=='closed'then NativeEvent('TRADE_SKILL_CLOSE')end
                  assert(A:RequestKnownRecipes()==true and (Mode~='wrapper'or Calls==1))
                  assert(not A.jobs.nativeRecipes and A:Count(A:OwnRecipes())==100)
                """)

    def test_manual_capture_native_close_or_source_change_releases_current_request(self):
        for mode in ('close','changed','reentrant'):
            with self.subTest(mode=mode):
                v=fixture();v.globals().Mode=mode
                v.execute("""
                  if Mode=='reentrant'then
                   local line=GetTradeSkillLine;local fired=false
                   GetTradeSkillLine=function()if not fired then fired=true;CloseTradeSkill()end;return line()end
                   A:RequestKnownRecipes();TickCapture();PumpCapture()
                  else
                   A:RequestKnownRecipes();TickCapture()
                   if Mode=='close'then CloseTradeSkill()else NATIVE_LINKED=true end
                   DrainCapture()
                  end
                  assert(not A.jobs.nativeRecipes and not A.db.nativeRecipes)
                """)

if __name__=='__main__':unittest.main()
