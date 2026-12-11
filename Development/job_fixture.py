"""Portable actual full TOC/native callbacks with exact source/ZIP selectors."""
import os,zipfile
from pathlib import Path
from lupa.lua51 import LuaRuntime
D=Path(__file__).resolve().parent
def runtime(legacy=False):
    source=Path(os.environ['AUCTIONS_TEST_SOURCE'])if os.environ.get('AUCTIONS_TEST_SOURCE')else D.parent/'Source/Mortoizes_Auctions'
    archive=os.environ.get('AUCTIONS_TEST_ARCHIVE')
    def read(name):
        if archive:
            with zipfile.ZipFile(archive)as z:return z.read(name).decode('utf-8-sig')
        return (source/name.removeprefix('Mortoizes_Auctions/')).read_text('utf-8-sig')if name.startswith('Mortoizes_Auctions/')else(source.parent/name).read_text('utf-8-sig')
    v=LuaRuntime(unpack_returned_tuples=True);v.execute((D/'tests/mock.lua').read_text('utf-8-sig'))
    v.execute('MortoizeLocale_Mortoizes_Auctions="huHU"')
    def load_documentation(name):
        try:v.execute(read(str(name)+'/GuideData.lua'));return True
        except(FileNotFoundError,KeyError):return False,'MISSING'
    v.globals().LoadAddOn=load_documentation
    for line in read('Mortoizes_Auctions/Mortoizes_Auctions.toc').splitlines():
        if line.strip()and not line.startswith('#'):v.execute(read('Mortoizes_Auctions/'+line.strip()),name=line.strip())
    if legacy:v.execute((D/'tests/scheduler_before.lua').read_text('utf-8-sig'))
    v.execute('''A=MortoizesAuctions;A:Initialize()
      function DrainJobs(limit)
       for n=1,limit or 20000 do if not next(A.jobs)then return n-1 end;A:Tick(.016)end
       error('job queue did not finish')
      end
      DrainJobs();A.jobs={};A.jobQueue=nil;A.jobQueued=nil;A.bagsJobPending=nil
      function Canon(value)
       if type(value)=='table'then local rows={};for key,item in pairs(value)do rows[#rows+1]=Canon(key)..'='..Canon(item)end;table.sort(rows);return '{'..table.concat(rows,';')..'}'end
       return type(value)..':'..tostring(value)
      end
    ''')
    return v
