"""Compile the user-supplied JSON, preserving its exact per-start calculations.

No recipes or quantities are invented here. Sparse packed strings avoid allocating
hundreds of thousands of Lua tables at login. Only the chosen start is decoded.
"""
from pathlib import Path
from functools import lru_cache
import hashlib, json, math

ROOT = Path(__file__).resolve().parent.parent
INPUT = ROOT/'Development/ProfessionImport'
OUTPUT = ROOT/'Source/Mortoizes_Auctions/ProfessionData.lua'

def lua(v):
    if v is None: return 'nil'
    if isinstance(v, bool): return 'true' if v else 'false'
    if isinstance(v, (int, float)): return str(v)
    if isinstance(v, str):
        return '"'+v.replace('\\','\\\\').replace('"','\\"').replace('\n','\\n').replace('\r','\\r').replace('\t','\\t')+'"'
    if isinstance(v, list): return '{'+','.join(lua(x) for x in v)+'}'
    return '{'+','.join('['+lua(str(k))+']='+lua(x) for k,x in v.items())+'}'

@lru_cache(maxsize=None)
def counts(yellow, green, gray, first, end, segments):
    # Same +3 skill lattice and independent-craft reserve as the supplied route model.
    probabilities = []
    expected = 0
    for level in range(first, end, 3):
        p = 1 if level < yellow else (gray-level)/(gray-yellow)
        assert 0 < p <= 1
        expected += 1/p
        probabilities.append(p if level < yellow else min(p, .25 if level >= green else .75))
    mass = [1.] + [0.]*len(probabilities)
    attempts = 0
    while mass[-1] < 1-.05/segments:
        for i in range(len(probabilities), 0, -1):
            mass[i] = mass[i-1]*probabilities[i-1] + mass[i]*(1-probabilities[i] if i<len(probabilities) else 1)
        mass[0] *= 1-probabilities[0]
        attempts += 1
    return f'{math.ceil(expected-1e-9)}:{attempts}'


def compile_detours(route, profiles):
    alternatives = route['alternativeRecipes'][:]
    # The two researched Cooking routes also supply compatible substitutions for one another.
    if route['skillLineId'] == 185:
        for other in profiles:
            if other['skillLineId'] != 185 or other is route:
                continue
            for step in other['steps']:
                if step.get('spell') and not any(x.get('spell',{}).get('id')==step['spell']['id']
                    and x['start']<=step['start'] and x['end']>=step['end']
                    for x in route['steps']+alternatives):
                    alternatives.append(step)
    # Store only actually reachable step bounds. Keep count pairs packed until needed.
    bounds = {}
    cuts = {a[k] for a in alternatives for k in ('start','end')}
    for step in route['steps']+alternatives:
        spell = step.get('spell')
        if not spell: continue
        for end in {step['end']} | {x for x in cuts if step['start']<x<step['end']}:
            key=f"{spell['id']}/{end}"
            begin=min(bounds.get(key,[step['start']])[0],step['start'])
            bounds[key]=[begin,spell,end]
    cap=max(1,len(cuts)+sum(s.get('type')=='craft' and s['spell']['y']<s['end'] for s in route['steps']))
    packed={}
    for key,(begin,spell,end) in bounds.items():
        packed[key]=[begin,','.join(counts(spell['y'],spell['g'],spell['gray'],n,end,cap) for n in range(begin,end))]
    # The supplied primary route has a different reserve budget from a route with detours.
    # Keep only primary count tables that differ. Expected counts share the same probabilities.
    primary = {}
    segments = max(1, sum(s.get('type') == 'craft' and s['spell']['y'] < s['end'] for s in route['steps']))
    for step in route['steps']:
        spell = step.get('spell')
        if not spell: continue
        end = step['end']
        key = f"{spell['id']}/{end}"
        begin = packed[key][0]
        base = [begin, ','.join(counts(spell['y'],spell['g'],spell['gray'],n,end,segments) for n in range(begin,end))]
        if base != packed[key]: primary[key] = base
    return alternatives,packed,primary


def main():
    path=INPUT/'Warmane_Icecrown_Profession_Materials.json'
    source=json.loads(path.read_text(encoding='utf-8'))
    assert source['schemaVersion']==1 and source['clientBuild']==12340
    assert source['targetSkill']==450 and source['startSkillOffset']==1
    assert source['columns']==['expected','stocked']
    pool=[]; lookup={}; routes=[]; checks=0
    for raw in source['professions']+source.get('routeProfiles',[]):
        route={k:v for k,v in raw.items() if k!='perSkillStart'}
        route['id']=raw.get('profileId',str(raw['skillLineId']))
        route['alternativeRecipes'],route['detourCounts'],route['primaryCounts']=compile_detours(raw,source['professions']+source.get('routeProfiles',[]))
        route['starts']=[]
        assert len(raw['perSkillStart'])==450
        for values in raw['perSkillStart']:
            assert len(values)==len(raw['shoppingItemIds'])
            entries=[]
            for item,pair in zip(raw['shoppingItemIds'],values):
                assert str(item) in source['items'] and len(pair)==2
                assert all(isinstance(n,int) and n>=0 for n in pair)
                if any(pair): entries.append(f'{item}:{pair[0]}:{pair[1]}')
            packed=','.join(entries)
            if packed not in lookup:
                pool.append(packed); lookup[packed]=len(pool)
            route['starts'].append(lookup[packed])
            decoded={int(a):(int(b),int(c)) for a,b,c in (e.split(':') for e in entries)}
            assert all(decoded.get(int(item),(0,0))==tuple(pair) for item,pair in zip(raw['shoppingItemIds'],values))
            checks+=1
        assert not any(any(pair) for pair in raw['perSkillStart'][-1])
        routes.append(route)
    digest=hashlib.sha256(path.read_bytes()).hexdigest()
    result={k:source[k] for k in ['schemaVersion','dataRevision','realm','clientBuild','skillGainPerSuccess','targetSkill','notes','items','sources','sourceReview']}
    # An intermediate already in the bank is also usable by another profession on the same character.
    outputs, inputs = set(), set()
    for route in routes:
        spells = [step['spell'] for step in route['steps']+route['alternativeRecipes']+route['auxiliary'] if step.get('spell')]
        for spell in spells+route['components']:
            outputs.update(spell['out'])
            inputs.update(spell['reagents'])
    result['craftedReagents']={item:True for item in sorted(outputs & inputs)}
    result.update(sourceSHA256=digest,routes=routes,packed=pool)
    # Farm geography is supplied on demand by Carbonite. Keep the learning steps and amounts.
    for info in result['items'].values():
        if 'farm' in info['source']:
            info.pop('sourceDetail',None)
    for route in routes:
        for group in ('steps','alternativeRecipes','auxiliary','sampleStepsFrom1'):
            for step in route[group]:
                if step.get('type')=='gather':
                    step.pop('area',None)
    OUTPUT.write_text('-- Generated by Development/import_professions.py; do not edit.\nMortoizesAuctions.professionData='+lua(result)+'\n',encoding='utf-8')
    report={'source_sha256':digest,'revision':source['dataRevision'],'routes':len(routes),'professions':len(source['professions']),
            'alternative_entries':sum(len(r['alternativeRecipes']) for r in routes),'verified_starts':checks,
            'packed_rows':len(pool),'lua_bytes':OUTPUT.stat().st_size,
            'scope':'Baseline quantities are the exact supplied revision. Alternative entries combine the 40 supplied recipe intervals with compatible steps from the other supplied Cooking profile.'}
    (INPUT/'IMPORT_REPORT.json').write_text(json.dumps(report,indent=2)+'\n',encoding='utf-8')
    print(json.dumps(report,indent=2))

if __name__=='__main__': main()
