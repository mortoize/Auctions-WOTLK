"""Coordinate audit against the pinned AzerothCore spawns and real Carbonite methods."""
from pathlib import Path
import csv,re,struct,json
from run_tests import runtime,ROOT

def verify():
    vm,_=runtime();A=vm.globals().MortoizesAuctions
    source=ROOT/'Development/VendorImport'
    sql=(source/'creature.sql').read_text('utf-8')
    fields=re.findall(r'^  `([^`]+)`',sql.split('CREATE TABLE',1)[1].split('ENGINE=',1)[0],re.M)
    spawns={}
    for line in sql.split('\n'):
        if line.startswith('('):
            vals=next(csv.reader([line[1:].rstrip(',;')[:-1]],quotechar="'",escapechar='\\'))
            r=dict(zip(fields,vals));spawns[int(r['guid'])]=r
    def dbc(name):
        d=(source/name).read_bytes();_,n,_,size,_=struct.unpack_from('<4s4I',d)
        return [d[20+i*size:20+(i+1)*size] for i in range(n)]
    bounds={}
    for r in dbc('WorldMapArea.dbc'):
        id=struct.unpack_from('<I',r)[0];box=struct.unpack_from('<4f',r,16)
        if box[0]!=box[1]:bounds[(id,0)]=box
    for r in dbc('DungeonMap.dbc'):
        _,world,floor,left,right,bottom,top,parent=struct.unpack('<3I4fI',r)
        if world==571 and parent==495:bounds[(504,floor)]=(right,left,top,bottom)
    count=0;max_error=0;keldric=None
    for _,v in A.vendorData.items():
        r=spawns[v['spawn']]
        assert int(r['id1'])==v['id'] and int(r['map'])==v['world']
        assert float(r['position_x'])==v['worldX'] and float(r['position_y'])==v['worldY'] and float(r['position_z'])==v['worldZ']
        left,right,top,bottom=bounds[(v['map'],v['floor'])]
        error=max(abs((left-v['x']*(left-right))-v['worldY']),abs((top-v['y']*(top-bottom))-v['worldX']))
        assert error<=.2,(v['id'],error)
        max_error=max(max_error,error);count+=1
        if v['id']==1257:keldric=v
    engine=(ROOT.parent/'ElvUI_CarboniteRevisited/Source/ElvUI_CarboniteRevisited/Legacy/Engine.lua').read_text('latin1')
    # Extract the actual Stormwind map calibration; no replacement coordinate fixture.
    entry=re.search(r'\[2020\]=(\{Nam="Stormwind City"[^}]+\})',engine).group(1)
    vm.execute('Nx={Map={},Que={Wat={CAT=function() end}},Fav={Rec1=function() end}};tinsert=table.insert;tremove=table.remove')
    vm.execute('Nx.Map.MWI={[2020]='+entry+'};local e=Nx.Map.MWI[2020];e[4]=e[2];e[5]=e[3];Nx.Map.Tar={};Nx.Map.TNUI=1;Nx.Map.GOp={};Nx.Map.Sca=1')
    for method in ('GWP','GZP','STXY','SeT3','CTO'):
        begin=engine.index('function Nx.Map:'+method+'(');end=engine.index('\nfunction ',begin+1)
        vm.execute(engine[begin:end])
    m=vm.globals().Nx.Map
    t=m.STXY(m,2020,keldric['x']*100,keldric['y']*100,'Keldric Boucher',True)
    x,y=m.GZP(m,2020,t['TMX'],t['TMY'])
    assert abs(x-keldric['x']*100)<1e-8 and abs(y-keldric['y']*100)<1e-8
    result={'npc_source':'Pinned AzerothCore creature.sql only','checked_spawns':count,'max_roundtrip_error_yards':round(max_error,5),'keldric':{'npc':1257,'spawn':keldric['spawn'],'world':[keldric['worldX'],keldric['worldY'],keldric['worldZ']],'map_percent':[x,y],'carbonite_map':2020,'native_methods':'GWP/GZP/STXY/SeT3','result':'roundtrip matches'},'user_report_cause':'Not confirmed in live Warmane. Native seven-yard automatic completion can switch to a previous target; now disabled for NPC destinations.','live_client_tested':False}
    (ROOT/'Development/VENDOR_COORDINATE_AUDIT.json').write_text(json.dumps(result,indent=2)+'\n','utf-8')
    return result
if __name__=='__main__':print(json.dumps(verify(),indent=2))
