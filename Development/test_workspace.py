"""Native ElvUI profile, cold drag and workspace integration regression."""
from pathlib import Path
import hashlib, json
from run_tests import runtime, ROOT, TESTS

CORE=Path('E:/world of warcraft 3.3.5a hd/Interface/AddOns/ElvUI/Core')

def client(lua=None):
    if lua is None:
        lua,_=runtime()
    lua.execute((TESTS/'native_movers.lua').read_text('utf8'),name='native_movers.lua')
    load=lua.eval('function(text,name) assert(loadstring(text,"@ElvUI/Core/"..name))("ElvUI",{ElvUI[1],NativeLocale,{},{},{}}) end')
    load((CORE/'Movers.lua').read_text('utf-8-sig'),'Movers.lua')
    lua.execute('NativeCoordFrame=FRAMES[#FRAMES]')
    load((CORE/'Config.lua').read_text('utf-8-sig'),'Config.lua')
    lua.execute('''local E=ElvUI[1]
    function E:Grid_Show() ElvUIGrid=ElvUIGrid or CreateFrame('Frame','ElvUIGrid',UIParent);ElvUIGrid:Show() end
    function E:Grid_Hide() if ElvUIGrid then ElvUIGrid:Hide() end end''')
    lua.execute((TESTS/'native_recipe_fixture.lua').read_text('utf8'),name='native_recipe_fixture.lua')
    return lua

def verify(runtime_factory=None):
    lua=client(runtime_factory() if runtime_factory else None)
    result=dict(lua.execute((TESTS/'workspace.lua').read_text('utf8'),name='workspace.lua'))
    panels=client(runtime_factory() if runtime_factory else None)
    panels.execute('function GetItemQualityColor() return 1,1,1,"ffffffff" end')
    native=ROOT/'Development/External/FrameXML335/UIParent.lua'
    panels.execute(native.read_text('utf-8-sig'),name='@FrameXML/UIParent.lua')
    panels.execute((TESTS/'native_panels.lua').read_text('utf8'))
    auction=ROOT/'Development/External/FrameXML335/Blizzard_AuctionUI.lua'
    registration=next(line for line in auction.read_text('utf-8-sig').splitlines() if line.startswith('UIPanelWindows["AuctionFrame"]'))
    panels.execute(registration,name='@FrameXML/auction-registration')
    result['native_panel_checks']=panels.execute((TESTS/'workspace_panels.lua').read_text('utf8'),name='workspace_panels.lua')
    result['checks']+=result['native_panel_checks']
    result['cold_open_checks']=0
    for scenario in ('geometry','recipes_auction','recipes_launcher','recipes_profession',
                     'recipes_detached_auction','recipes_auto_off_auction',
                     'recipes_profile_auction','recipes_combat_auction','guide_auction','disenchant_auction'):
        cold=client(runtime_factory() if runtime_factory else None)
        cold.globals().COLD_SCENARIO=scenario
        result['cold_open_checks']+=cold.execute((TESTS/'workspace_cold.lua').read_text('utf8'),name='workspace_cold.lua/'+scenario)
    result['checks']+=result['cold_open_checks']
    result['strict_unanchored_geometry']=True
    result['framexml_sources']={str(p.relative_to(ROOT)):hashlib.sha256(p.read_bytes()).hexdigest() for p in (native,auction)}
    result['native_sources']={str(CORE/f):hashlib.sha256((CORE/f).read_bytes()).hexdigest() for f in ('Movers.lua','Config.lua')}
    result['live_client_tested']=False
    (ROOT/'Development/WORKSPACE_RESULTS.json').write_text(json.dumps(result,indent=2)+'\n',encoding='utf8')
    return result

if __name__=='__main__':
    print(json.dumps(verify(),indent=2))
