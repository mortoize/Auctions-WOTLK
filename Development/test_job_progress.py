"""Finish-then-rerun bags; fair service and native job ownership/reentry."""
import unittest
from job_fixture import runtime

class JobProgressTests(unittest.TestCase):
    def test_continuous_native_bag_events_make_progress_and_finish_with_latest_stock(self):
        v=runtime();v.execute('''local native=A.SnapshotBags;local captures=0
          A.SnapshotBags=function(self,bank)if not bank then captures=captures+1 end;return native(self,bank)end
          for n=1,20 do BAGS[0]={{id=123,count=n}};A:Event('BAG_UPDATE',0);A:Tick(.016)end
          assert(captures>=5,'continuous BAG_UPDATE starved snapshots')
          DrainJobs();assert(A:Have('123','bags')==20 and not A.jobs.bags)''')

    def test_bag_events_keep_the_active_coroutine_and_only_one_latest_followup(self):
        v=runtime();v.execute('''local calls={};A:Job('bags',function()calls[#calls+1]='first';A:Yield();calls[#calls+1]='complete'end)
          local active=A.jobs.bags
          for n=1,100 do local value=n;A:Job('bags',function()calls[#calls+1]=value end);assert(A.jobs.bags==active)end
          DrainJobs();assert(#calls==3 and calls[1]=='first'and calls[2]=='complete'and calls[3]==100 and not A.bagsJobPending)''')

    def test_other_keys_keep_latest_selection_replacement_semantics(self):
        v=runtime();v.execute('''local calls={};A:Job('browser',function()calls[#calls+1]='stale'end);local previous=A.jobs.browser
          A:Job('browser',function()calls[#calls+1]='current'end);assert(A.jobs.browser~=previous)
          DrainJobs();assert(#calls==1 and calls[1]=='current')''')

    def test_invalid_bag_callback_retains_the_original_error_without_mutating_owners(self):
        v=runtime();v.execute('''A:Job('bags',function()A:Yield()end);local active=A.jobs.bags
          local followup=function()end;A:Job('bags',followup)
          local ok,why=pcall(A.Job,A,'bags',false)
          assert(not ok and type(why)=='string'and A.jobs.bags==active and A.bagsJobPending==followup)''')

    def test_ready_jobs_rotate_when_each_resume_exhausts_the_soft_budget(self):
        v=runtime();v.execute('''local at=0;debugprofilestop=function()return at end;A.db.settings.budget=2
          local counts={};for _,key in ipairs({'browser','bags','maintenance','ledger'})do local own=key
           A:Job(own,function()for n=1,3 do counts[own]=(counts[own]or 0)+1;at=at+3;A:Yield()end end)
          end
          for n=1,4 do A:Tick(.016)end
          for _,key in ipairs({'browser','bags','maintenance','ledger'})do assert(counts[key]==1,'ready job not served: '..key)end
          DrainJobs();for _,key in ipairs({'browser','bags','maintenance','ledger'})do assert(counts[key]==3)end''')

    def test_job_replacement_then_old_error_cannot_remove_the_new_owner(self):
        v=runtime();v.execute('''local done=false
          A:Job('browser',function()A:Job('browser',function()done=true end);error('old request failed after replacement')end)
          A:Tick(.016);assert(A.jobs.browser and not done);DrainJobs();assert(done)''')

    def test_bag_error_keeps_a_new_dirty_followup_and_releases_finished_work(self):
        v=runtime();v.execute('''local done=false
          A:Job('bags',function()A:Job('bags',function()done=true end);error('old native bag error')end)
          A:Tick(.016);assert(A.jobs.bags and not done);DrainJobs();assert(done and not A.bagsJobPending)''')

    def test_cancelled_and_requeued_keys_do_not_get_duplicate_service(self):
        v=runtime();v.execute('''local calls=0;A:Job('browser',function()error('cancelled')end);A.jobs.browser=nil
          A:Job('browser',function()calls=calls+1;A:Yield();calls=calls+1 end)
          A:Tick(.016);assert(calls==1);A:Tick(.016);assert(calls==2 and not A.jobs.browser);DrainJobs()''')

    def test_repeated_replacements_keep_only_one_readiness_record_per_key(self):
        v=runtime();v.execute('''for n=1,1000 do
           A:Job('browser',function()end);A:Job('bags',function()end);A:Job('maintenance',function()end)
          end
          assert(#A.jobQueue==3);DrainJobs();assert(not A.jobQueue and not A.jobQueued and not A.bagsJobPending)''')

    def test_cancellation_inside_the_active_bag_callback_discards_its_followup(self):
        v=runtime();v.execute('''local ran=false
          A:Job('bags',function()A:Job('bags',function()ran=true end);A.jobs.bags=nil end)
          A:Tick(.016);assert(not ran and not next(A.jobs)and not A.bagsJobPending and not A.jobQueue and not A.jobQueued)''')

    def test_native_bank_visibility_and_profession_progress_are_read_at_capture(self):
        v=runtime();v.execute('''BAGS[0]={{id=123,count=7}};BAGS[-1]={{id=456,count=9}}
          A.bankOpen=true;A:SnapshotBags(true);local char=A.db.characters[A:Character()]
          local changed=A.ProfessionProgressChanged;local progress=0
          A.ProfessionProgressChanged=function(self,...)progress=progress+1;return changed(self,...)end
          A:Event('BAG_UPDATE',0);A:Tick(.016);A.bankOpen=false;BAGS[-1]={{id=456,count=99}}
          DrainJobs();assert(A:Have('123','bags')==7 and char.bank['456']==9 and progress>=1)''')

    def test_cancelled_pending_bag_work_is_collected_without_a_ghost_job(self):
        v=runtime();v.execute('''local weak=setmetatable({},{__mode='v'});local create=coroutine.create
          coroutine.create=function(fn)local co=create(fn);weak[#weak+1]=co;return co end
          A:Job('bags',function()A:Yield()end);A:Job('bags',function()error('cancelled followup')end)
          A.jobs.bags=nil;A:Tick(.016);collectgarbage('collect');collectgarbage('collect')
          assert(not A.bagsJobPending and not next(A.jobs)and not next(weak))''')

    def test_jobs_added_during_a_resume_wait_for_the_next_tick(self):
        v=runtime();v.execute('''local order={}
          A:Job('first',function()order[#order+1]='first';A:Job('new',function()order[#order+1]='new'end)end)
          A:Tick(.016);assert(#order==1 and A.jobs.new);A:Tick(.016);assert(#order==2 and order[2]=='new')''')

    def test_an_existing_ready_key_uses_its_latest_replacement_at_service(self):
        v=runtime();v.execute('''local order={};debugprofilestop=function()return 0 end
          A:Job('first',function()order[#order+1]='first';A:Job('second',function()order[#order+1]='current'end)end)
          A:Job('second',function()order[#order+1]='stale'end)
          A:Tick(.016);assert(#order==2 and order[1]=='first'and order[2]=='current'and not next(A.jobs))''')

    def test_existing_prework_and_render_paths_run_once_and_keep_driver_awake(self):
        v=runtime();v.execute('''local seen={};for _,key in ipairs({'ListPricingTick','MarketWatchTick','BrowserTick','OfferPageTick'})do
           A[key]=function()seen[key]=(seen[key]or 0)+1 end
          end
          A.window=CreateFrame('Frame');A.window:Show();local draws=0;A.Render=function()draws=draws+1 end;A:Dirty()
          A:Job('yielding',function()A:Yield()end);A:Tick(.016);assert(draws==1 and not A.dirty)
          for _,key in ipairs({'ListPricingTick','MarketWatchTick','BrowserTick','OfferPageTick'})do assert(seen[key]==1)end
          assert(A.driver:IsShown()and A.jobs.yielding);DrainJobs();assert(not A.driver:IsShown())''')

    def test_active_profession_view_progresses_during_continuous_bag_updates(self):
        v=runtime()
        from pathlib import Path
        v.execute((Path(__file__).parent/'tests/native_recipe_fixture.lua').read_text('utf-8-sig'))
        v.execute('''A:Event('AUCTION_HOUSE_SHOW');A:ShowWindow('Professions');DrainJobs()
          local native=A.RefreshProfessionProgress;local refreshed=0
          A.RefreshProfessionProgress=function(self,...)refreshed=refreshed+1;return native(self,...)end
          for n=1,30 do CLOCK=CLOCK+.016;BAGS[0]={{id=2672,count=n}};A:Event('BAG_UPDATE',0);A:Tick(.016)end
          assert(refreshed>=3,'profession progress waits forever on future bags batches')
          DrainJobs();assert(A:Have('2672','bags')==30 and not A.jobs.professionProgress)''')

    def test_profession_progress_waits_for_the_bag_owner_present_at_first_service(self):
        v=runtime();v.execute('''A.ah=true;A.panels={Professions={}};A.procurement={panel=A.panels.Professions}
          local calls=0;local captured=false;A.RefreshProfessionProgress=function()calls=calls+1;assert(captured)end
          debugprofilestop=function()return 0 end
          A:ProfessionProgressChanged()
          A:Job('bags',function()A:Yield();captured=true end)
          A:Tick(.016);assert(calls==0);A:Tick(.016);assert(calls==0);A:Tick(.016)
          assert(calls==1 and not A.jobs.professionProgress)''')

    def test_future_bag_batches_do_not_hold_a_completed_profession_dependency(self):
        v=runtime();v.execute('''A.ah=true;A.panels={Professions={}};A.procurement={panel=A.panels.Professions}
          local calls=0;local captured=false;A.RefreshProfessionProgress=function()calls=calls+1;assert(captured)end
          debugprofilestop=function()return 0 end
          A:Job('bags',function()A:Yield();captured=true;A:Job('bags',function()for n=1,10 do A:Yield()end end)end)
          A:ProfessionProgressChanged();A:Tick(.016);assert(calls==0);A:Tick(.016)
          assert(calls==1 and A.jobs.bags and not A.jobs.professionProgress);DrainJobs()''')

if __name__=='__main__':unittest.main(verbosity=2)
