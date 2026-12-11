"""Own adapter public capability fixture and frozen own pre-index callback."""
from pathlib import Path
from native_capture_fixture import runtime as base_runtime
D=Path(__file__).parent
def runtime(legacy=False):
    v=base_runtime()
    if legacy:v.execute((D/'tests/skillet_capture_before.lua').read_text('utf-8-sig'))
    v.execute("""
      ProviderRows={};EncodedRows={};DecodeCalls=0
      Skillet={db={server={recipes={[UnitName('player')]={Cooking=EncodedRows}}}},stitch={}}
      function Skillet.GetPlayerQueues()return {}end
      function Skillet.stitch:DecodeRecipe(value)
       DecodeCalls=DecodeCalls+1
       if value=='throws'then error('bad encoded recipe')end
       return ProviderRows[value]
      end
      function AddProvider(id,name,output,spell)
       local r={name=name or('Native Food '..id),link=spell and('enchant:'..spell)or link(output or(20000+id)),nummade=2,difficulty='optimal',texture='icon'}
       for j=1,8 do r[j]={link=link(30000+j),name='Native reagent '..j,needed=2}end
       local encoded='recipe/'..id;ProviderRows[encoded]=r;EncodedRows[#EncodedRows+1]=encoded;return r
      end
      function FillProvider(count,native)
       MakeRecipes(math.min(count,3000))
       if native then A:CaptureKnownRecipes();for _,r in pairs(A:OwnRecipes())do r.difficulty=nil end end
       for i=1,count do AddProvider(i)end
      end
      function CaptureProvider()
       local before=Canon({Skillet.db,ProviderRows})
       A:CaptureSkilletRecipes()
       assert(Canon({Skillet.db,ProviderRows})==before,'Own bridge changed foreign provider rows')
       return Canon(A.db.nativeRecipes)
      end
    """)
    return v
