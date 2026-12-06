"""Compare actual Lua decoding with every supplied JSON start/quantity pair."""
import json
from run_tests import runtime, ROOT

def verify():
    data=json.loads((ROOT/'Development/ProfessionImport/Warmane_Icecrown_Profession_Materials.json').read_text(encoding='utf-8'))
    lua,_=runtime()
    get=lua.eval('function(id,level,mode) return MortoizesAuctions:ProfessionMaterials(id,level,mode) end')
    checks=0
    for route in data['professions']+data['routeProfiles']:
        key=route.get('profileId',str(route['skillLineId']))
        for level,quantities in enumerate(route['perSkillStart'],1):
            for col,mode in enumerate(data['columns']):
                expected={str(item):pair[col] for item,pair in zip(route['shoppingItemIds'],quantities) if pair[col]}
                actual={r['key']:r['quantity'] for _,r in get(key,level,mode).items()}
                assert actual==expected,(key,level,mode)
                checks+=1
    return checks

if __name__=='__main__':
    print(f'PASS: {verify()} actual Lua material lists match the supplied JSON')
