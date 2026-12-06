"""Original AceGUI core/edit/multiline/slider + fork skins; no client C rendering."""
from pathlib import Path
import hashlib,json
from run_tests import runtime,ROOT,TESTS,SOURCE
from test_elvui_design import block,TOOLKIT,SKINS,CLIENT

GUI=CLIENT/'ElvUI_OptionsUI/Libraries/Ace3/AceGUI-3.0'
ACE_SKIN=CLIENT/'ElvUI/Modules/Skins/Addons/Ace3.lua'

def client(vm=None):
    if vm is None:
        vm,_=runtime()
    vm.execute((TESTS/'native_movers.lua').read_text('utf8'))
    vm.execute((TESTS/'input_primitives.lua').read_text('utf8'))
    vm.execute('''local E=ElvUI[1];E.frames={};E.texts={};E.mult=1;E.PixelMode=true
    E.db.general.font='Profile A';E.db.general.fontSize=11
    E.media.glossTex='gloss';E.media.textcolor={.8,.85,.9}
    E.private={skins={ace3={enable=true}}};E.global={general={locale='enUS'}}
    E.Libs.LSM={Fetch=function(_,_,name) return name end}
    E.Libs.ACL={GetLocale=function() return setmetatable({},{__index=function(_,k)return k end}) end}
    TEST_SKINS=E:GetModule('Skins');TEST_SKINS.HandleSliderFrame=function() end
    ''')
    toolkit=TOOLKIT.read_text('utf-8-sig')
    native=block(toolkit,'local backdropr,','local function Size(')+block(toolkit,'local function SetTemplate(','local function CreateBackdrop(')+block(toolkit,'local function CreateBackdrop(','local function FontTemplate(')+block(toolkit,'local function FontTemplate(','local function StyleButton(')
    vm.execute('local E=ElvUI[1];local LSM=E.Libs.LSM;'+native+'''MOCK_FRAME.SetTemplate=SetTemplate;MOCK_FRAME.CreateBackdrop=CreateBackdrop;MOCK_FRAME.FontTemplate=FontTemplate''')
    skins=SKINS.read_text('utf-8-sig')
    vm.execute('local E=ElvUI[1];local S=TEST_SKINS;local find=string.find;'+block(skins,'function S:SetModifiedBackdrop()','function S:StatusBarColorGradient(')+block(skins,'function S:HandleButton(','function S:HandleButtonHighlight(')+block(skins,'function S:HandleEditBox(','local dropdownArrowColor'))
    vm.execute((GUI/'AceGUI-3.0.lua').read_text('utf-8-sig'),name='native-AceGUI-core')
    vm.eval('function(s)assert(loadstring(s,"@ElvUI/Skins/Ace3.lua"))("ElvUI",ElvUI)end')(ACE_SKIN.read_text('utf-8-sig'))
    vm.execute("local gui=LibStub('AceGUI-3.0');ElvUI[1].Libs.AceGUI=gui;TEST_SKINS:HookAce3(gui,41)")
    for widget in ('EditBox','MultiLineEditBox','Slider'):
        path=GUI/f'widgets/AceGUIWidget-{widget}.lua'
        vm.execute(path.read_text('utf-8-sig'),name='native-'+widget)
    vm.execute((TESTS/'native_recipe_fixture.lua').read_text('utf8'))
    return vm

def verify(vm=None):
    vm=client(vm)
    result=dict(vm.execute((TESTS/'input_focus.lua').read_text('utf8'),name='input-focus'))
    files=[TOOLKIT,SKINS,ACE_SKIN,GUI/'AceGUI-3.0.lua']+[GUI/f'widgets/AceGUIWidget-{w}.lua' for w in ('EditBox','MultiLineEditBox','Slider')]
    result['native_sources']={str(p):hashlib.sha256(p.read_bytes()).hexdigest() for p in files}
    result['live_client_tested']=False
    (ROOT/'Development/INPUT_FOCUS_RESULTS.json').write_text(json.dumps(result,indent=2)+'\n',encoding='utf8')
    return result

if __name__=='__main__':print(json.dumps(verify(),indent=2))
