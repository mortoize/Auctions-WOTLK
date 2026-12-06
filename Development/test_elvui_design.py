"""Run actual installed ElvUI fork registry, font and skin bodies against the widget fixture."""
from pathlib import Path
import hashlib
from run_tests import runtime, SOURCE, TESTS

CLIENT=Path(r'E:\world of warcraft 3.3.5a hd\Interface\AddOns')
TOOLKIT=CLIENT/'ElvUI/Core/Toolkit.lua'
SKINS=CLIENT/'ElvUI/Modules/Skins/Skins.lua'
REGISTRY=CLIENT/'ElvUI_OptionsUI/Libraries/Ace3/AceConfig-3.0/AceConfigRegistry-3.0/AceConfigRegistry-3.0.lua'
def read(p): return p.read_text(encoding='utf-8-sig')
def block(text,start,end): return text[text.index(start):text.index(end,text.index(start))]

def verify():
    vm,_=runtime()
    vm.execute('''INIT();drain()
      local old=LibStub;TEST_REGISTRY={};LibStub=setmetatable({NewLibrary=function() return TEST_REGISTRY end},
       {__call=function(_,name,...) if name=="CallbackHandler-1.0" then return {New=function() return {Fire=function() end} end} end;return old(name,...) end})''')
    vm.execute(read(REGISTRY),name='native-AceConfigRegistry-ElvUI')
    vm.execute('''local E=ElvUI[1];E.frames={};E.texts={};E.mult=1;E.PixelMode=true
      E.db={general={font="Profile A",fontSize=11,fontStyle="OUTLINE"}}
      E.media.glossTex="gloss";E.media.textcolor={.8,.85,.9}
      E.Libs={LSM={Fetch=function(_,kind,name) return name end},AceConfigRegistry=TEST_REGISTRY}
      function E:UpdateFontTemplates() end
      local F=MOCK_FRAME
      function F:SetBackdrop(v) self.nativeBackdrop=v end
      function F:SetFont(...) self.nativeFont={...} end
      function F:SetOutside() end
      function F:SetShadowOffset() end
      function F:SetShadowColor() end
      TEST_SKINS=E:GetModule("Skins")
    ''')
    toolkit=read(TOOLKIT)
    native=block(toolkit,'local backdropr,','local function Size(')+block(toolkit,'local function SetTemplate(','local function CreateBackdrop(')+block(toolkit,'local function CreateBackdrop(','local function FontTemplate(')+block(toolkit,'local function FontTemplate(','local function StyleButton(')
    vm.execute('local E=ElvUI[1];local LSM=E.Libs.LSM;'+native+'''
      MOCK_FRAME.SetTemplate=SetTemplate;MOCK_FRAME.CreateBackdrop=CreateBackdrop;MOCK_FRAME.FontTemplate=FontTemplate
    ''')
    skins=read(SKINS)
    vm.execute('local E=ElvUI[1];local S=TEST_SKINS;local find=string.find;'+
      block(skins,'function S:SetModifiedBackdrop()','function S:StatusBarColorGradient(')+
      block(skins,'function S:HandleButton(','function S:HandleButtonHighlight(')+
      block(skins,'function S:HandleEditBox(','local dropdownArrowColor'))
    vm.execute(read(SOURCE/'UIStyle.lua'),name='UIStyle-native-reload')
    vm.execute(read(TESTS/'native_recipe_fixture.lua'),name='native-recipe-fixture')
    checks=vm.execute(read(TESTS/'elvui_design.lua'),name='elvui-design')
    arrows={str(p.relative_to(SOURCE)) for p in SOURCE.rglob('*.lua') if any(0x2190<=ord(c)<=0x21ff or 0x27f0<=ord(c)<=0x27ff or 0x2900<=ord(c)<=0x297f for c in read(p))}
    assert not arrows, f'Runtime Unicode arrows: {sorted(arrows)}'
    return {'checks':checks+1,'native_inputs':{str(p):hashlib.sha256(p.read_bytes()).hexdigest() for p in (TOOLKIT,SKINS,REGISTRY)},'live_render_tested':False}

if __name__=='__main__':
    import json
    print(json.dumps(verify(),indent=2))
