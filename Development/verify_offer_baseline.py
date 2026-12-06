"""Compare released beta52 and current TOC using the same native-page fixtures."""
from pathlib import Path
import hashlib
import json
import zipfile
from lupa.lua51 import LuaRuntime
from run_tests import ROOT, TESTS, runtime

BASELINE=ROOT/'Package/Mortoizes_Auctions_v0.2.0-beta52.zip'

def verify():
    old=LuaRuntime(unpack_returned_tuples=True)
    old.execute((TESTS/'mock.lua').read_text('utf8'))
    with zipfile.ZipFile(BASELINE) as z:
        toc=z.read('Mortoizes_Auctions/Mortoizes_Auctions.toc').decode('utf8')
        for name in toc.splitlines():
            if name.strip() and not name.startswith('#'):
                old.execute(z.read('Mortoizes_Auctions/'+name.strip()).decode('utf8'),name=name)
    old.globals().EXPECT_OLD=True
    old_flow=dict(old.execute((TESTS/'offer_reuse.lua').read_text('utf8')))
    current,_=runtime()
    new_flow=dict(current.execute((TESTS/'offer_reuse.lua').read_text('utf8')))
    measure='''
      local A=MortoizesAuctions;local rows={}
      for i=1,5000 do rows[i]={key='44',count=20,buyout=2000,owner='Trader'} end
      local result;A:PlanPurchase(rows,'44',20,0,0,0,function(p) result=p end)
      local resumes=0
      while A.jobs.planner do
       local co=A.jobs.planner;local ok,err=coroutine.resume(co);assert(ok,err);resumes=resumes+1
       if coroutine.status(co)=='dead' then A.jobs.planner=nil end
      end
      assert(result.cost==2000 and #result.rows==1)
      return resumes
    '''
    old_resumes=old.execute(measure);new_resumes=current.execute(measure)
    assert old_flow['queue_queries']==3 and new_flow['queue_queries']==0
    assert old_resumes==5001 and new_resumes<100
    report={'baseline_version':'0.2.0-beta52','baseline_sha256':hashlib.sha256(BASELINE.read_bytes()).hexdigest(),
      'method':'Actual released and current Lua 5.1 code, identical fixture; coroutine counts and native-query calls, no network/game timing.',
      'three_same_page_stack_purchases':{'old_extra_queries':old_flow['queue_queries'],'new_extra_queries':new_flow['queue_queries']},
      'five_thousand_twenty_stacks_buy_twenty':{'old_coroutine_resumes':old_resumes,'new_coroutine_resumes':new_resumes,'same_cost':2000},
      'live_client_tested':False}
    (ROOT/'Development/PERFORMANCE_RESULTS.json').write_text(json.dumps(report,indent=2)+'\n',encoding='utf8')
    return report

if __name__=='__main__': print(json.dumps(verify(),indent=2))
