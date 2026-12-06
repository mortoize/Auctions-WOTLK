"""Exercise the installed AceConfigDialog-ElvUI tree and actual FeedOptions path."""
from pathlib import Path
import hashlib,json,zipfile
from run_tests import runtime, TESTS, ROOT

LIB=Path(r'E:\world of warcraft 3.3.5a hd\Interface\AddOns\ElvUI_OptionsUI\Libraries\Ace3')

def verify():
    vm,_=runtime()
    vm.execute((TESTS/'help_dialog_fixture.lua').read_text('utf8'))
    for name in ('AceConfigRegistry','AceConfigDialog'):
        path=LIB/f'AceConfig-3.0/{name}-3.0/{name}-3.0.lua'
        vm.execute(path.read_text('utf-8-sig'),name='native-'+name)
    checks=vm.execute((TESTS/'help_dialog.lua').read_text('utf8'),name='help-dialog')
    with zipfile.ZipFile(ROOT/'Package/Mortoizes_Auctions_v0.2.0-beta53.zip') as z:
        vm.execute(z.read('Mortoizes_Auctions/HelpOptions.lua').decode('utf8'),name='released-beta53-help-options')
    vm.execute('''
      local E=ElvUI[1];MortoizesAuctions:InsertOptions();HELP_LABELS={}
      HELP_DIALOG:FeedGroup('ElvUI',E.Options,HELP_GUI:Create('SimpleGroup'),HELP_DIALOG.OpenFrames.ElvUI,{'mortoizesAuctions','help'})
      local n=0;for _,label in ipairs(HELP_LABELS) do if label.kind=='Label' and type(label.text)=='string' then n=n+#label.text end end
      assert(n==0,'released beta53 Help parent was expected to reproduce the empty reader')
    ''')
    path=LIB/'AceConfig-3.0/AceConfigDialog-3.0/AceConfigDialog-3.0.lua'
    report={'checks':checks+1,'beta53_empty_help_reproduced':True,'native_dialog_sha256':hashlib.sha256(path.read_bytes()).hexdigest(),'native_taint_or_live_render_tested':False}
    (ROOT/'Development/HELP_DIALOG_RESULTS.json').write_text(json.dumps(report,indent=2)+'\n',encoding='utf8')
    return checks+1

if __name__=='__main__': print(verify())
