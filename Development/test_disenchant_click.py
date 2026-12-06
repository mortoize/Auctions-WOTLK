"""Run the original 3.3.5 secure spell/target dispatcher, never native protected calls."""
from run_tests import runtime, ROOT, TESTS
import hashlib

NATIVE=ROOT/'Development/External/FrameXML335/SecureTemplates.lua'
SHA='8582f8a16032d25c50873fc74c50fe58a08c265dc7bc162bfae171e3454ea8e4'
def verify(lua=None):
    if lua is None: lua,_=runtime()
    assert hashlib.sha256(NATIVE.read_bytes()).hexdigest()==SHA
    lua.execute((TESTS/'disenchant_click_fixture.lua').read_text('utf8'))
    lua.execute(NATIVE.read_text('utf8'),name='original-335-SecureTemplates')
    return dict(lua.execute((TESTS/'disenchant_click.lua').read_text('utf8'),name='disenchant-click'))

if __name__=='__main__': print(verify())
