"""Native ledger admission and all owned pending-state transitions, full TOC."""
import unittest
from job_fixture import runtime

class PendingAdmissionTests(unittest.TestCase):
    def setUp(self):
        self.v=runtime()
        self.v.execute("""
          function SeedLedger(n,state,age)
           A.db.ledger={};A.db.serial=n;A.db.summaries={}
           for i=1,n do A.db.ledger[i]={id=i,kind='bid',state=state,at=A:Now()-(age or 0),character=A:Character(),market=A:MarketKey(),price=i,count=1}end
          end
          function Entry(state)return A:NewEntry('buy',{state=state,key='9',link=link(9),count=1,price=90})end
        """)

    def test_all_new_entry_states_keep_199_200_admission_and_original_limit_precedence(self):
        self.v.execute("""
          for _,state in ipairs({'pending','confirmed','uncertain','partial','failed'})do
           SeedLedger(200,'pending');local serial=A.db.serial
           local row,reason=Entry(state)
           assert(row==nil and reason=='pending-limit'and #A.db.ledger==200 and A.db.serial==serial,'A nonpending invoice bypassed the pending cap')
           SeedLedger(199,'pending');row,reason=Entry(state)
           assert(row and row.id==200 and row.state==state and reason==nil and #A.db.ledger==200)
          end
          SeedLedger(10000,'pending');local row,reason=Entry('confirmed')
          assert(row==nil and reason=='ledger-limit'and A.db.serial==10000,'Ledger-limit precedence changed')
          DrainJobs()
        """)

    def test_confirmed_appends_count_final_state_and_reentrant_changed_sees_admission(self):
        self.v.execute("""
          SeedLedger(199,'pending');assert(Entry('confirmed').id==200)
          local changed=A.Changed;local once=false;local nested,why
          A.Changed=function(self)
           if not once then once=true;nested,why=Entry('confirmed')end
           return changed(self)
          end
          local pending=Entry('pending');A.Changed=changed
          assert(pending and pending.id==201 and pending.state=='pending')
          assert(nested==nil and why=='pending-limit'and #A.db.ledger==201,'Changed callback observed a stale pending count')
        """)

    def test_finish_trade_releases_capacity_before_acquisition_callback(self):
        self.v.execute("""
          SeedLedger(200,'pending');assert(select(2,Entry('confirmed'))=='pending-limit')
          local entry=A.db.ledger[1];local acquired
          A.trade={entry=entry,kind='bid',started=GetTime(),acquisitionCallback=function()
           acquired=Entry('confirmed');assert(acquired and acquired.id==201,'Trade completion kept a stale full count')
          end}
          A:FinishTrade('confirmed')
          assert(entry.state=='confirmed'and acquired and A.trade==nil and #A.db.ledger==201)
          assert(Entry('pending'));assert(select(2,Entry('confirmed'))=='pending-limit')
        """)

    def test_postall_batch_completion_releases_capacity_before_changed_and_keeps_sequence(self):
        self.v.execute("""
          SeedLedger(200,'pending');assert(select(2,Entry('confirmed'))=='pending-limit')
          A.PostBagCount=function()return 0 end
          local entry=A.db.ledger[1];local plan={key='9',expected=0,completed=0,index=1,batches={{},{}}}
          local t={entry=entry,kind='post',phase='active',started=GetTime(),acknowledged=1,stacks=1,postAll=plan}
          A.trade=t;local changed=A.Changed;local observed
          -- Prevent recursive observation while NewEntry calls Changed.
          local entered=false
          A.Changed=function(self)if not entered then entered=true;observed=Entry('confirmed')end;return changed(self)end
          A:PostAllTick(t);A.Changed=changed
          assert(observed and observed.id==201 and entry.state=='confirmed','PostAll retained the pending count')
          assert(t.batchComplete and t.phase=='next'and plan.index==2 and plan.completed==1 and A.trade==t)
        """)

    def test_maintenance_waits_for_mail_then_expires_pending_and_aggregates_atomically(self):
        self.v.execute("""
          SeedLedger(200,'pending',41*86400);A.db.settings.ledgerDays=30
          assert(select(2,Entry('confirmed'))=='pending-limit')
          A.jobs.mail=coroutine.create(function()coroutine.yield()end);A:Maintain()
          local co=A.jobs.maintenance;assert(coroutine.resume(co));assert(A.db.ledger[1].state=='pending'and #A.db.ledger==200,'Maintenance changed ledger under mail owner')
          A.jobs.mail=nil
          while A.jobs.maintenance do
           local ok,err=coroutine.resume(co);assert(ok,err)
           if coroutine.status(co)=='dead'then A.jobs.maintenance=nil end
           local archived=0;for _,s in pairs(A.db.summaries)do archived=archived+s.count;assert(s.unknown==s.count and s.income==0 and s.outgo==0 and s.fees==0)end
           assert(archived+#A.db.ledger==200,'Archive/source removal was not atomic')
          end
          assert(#A.db.ledger==0 and Entry('pending').id==201,'Expired pending rows remained in admission')
        """)

    def test_maintenance_pending_expiry_releases_capacity_without_removal(self):
        self.v.execute("""
          SeedLedger(200,'pending',41*86400);A.db.settings.ledgerDays=90
          assert(select(2,Entry('confirmed'))=='pending-limit');A:Maintain()
          local ok,err=coroutine.resume(A.jobs.maintenance);assert(ok,err)
          assert(A.db.ledger[1].state=='uncertain'and #A.db.ledger==200)
          local invoice=Entry('confirmed');assert(invoice and invoice.id==201,'Pending expiry did not invalidate admission before yield')
          DrainJobs();assert(#A.db.ledger==201)
        """)

    def test_purge_reload_replaced_ledger_and_length_change_rebuild_and_release_old_graph(self):
        self.v.execute("""
          SeedLedger(200,'pending');assert(select(2,Entry('confirmed'))=='pending-limit')
          local old=A.db.ledger;local weak=setmetatable({old},{__mode='v'});old=nil
          A:Purge('ledger');collectgarbage('collect');collectgarbage('collect')
          assert(weak[1]==nil,'Purged ledger retained by the admission cache')
          assert(Entry('pending').id==201)
          SeedLedger(200,'pending');assert(select(2,Entry('confirmed'))=='pending-limit')
          table.remove(A.db.ledger);local added=Entry('confirmed');assert(added and added.id==201,'Length change reused a stale count')
          SeedLedger(200,'pending');assert(select(2,Entry('confirmed'))=='pending-limit')
          SeedLedger(200,'confirmed');local replaced=Entry('confirmed');assert(replaced and replaced.id==201,'Same-length ledger replacement kept a stale count')
          local previous=A.db;local weakDB=setmetatable({previous},{__mode='v'});previous=nil
          MortoizesAuctionsDB={ledger={{state='pending'}},serial=50};A:InitStorage();collectgarbage('collect');collectgarbage('collect')
          assert(weakDB[1]==nil,'InitStorage retained the previous database through the counter')
          assert(Entry('confirmed').id==51 and #A.db.ledger==2)
        """)

    def test_legacy_metatable_sparse_and_replaced_iterator_keep_original_live_scan(self):
        self.v.execute("""
          for _,protected in ipairs({true,false})do
           SeedLedger(199,'pending');local state='confirmed'
           A.db.ledger[200]=setmetatable({},{__index=function(_,k)if k=='state'then return state end end,__metatable=protected})
           assert(Entry('confirmed'));state='pending'
           assert(select(2,Entry('confirmed'))=='pending-limit','Dynamic legacy row was cached')
          end
          A.db.ledger={{state='confirmed'},{state='confirmed'},{state='pending'},{state='pending'}};A.db.ledger[2]=nil;A.limits.pending=1
          assert(Entry('pending'));assert(Entry('confirmed'),'Sparse appended row was counted outside the native ipairs prefix')
          A.limits.pending=200;SeedLedger(200,'pending');assert(select(2,Entry('confirmed'))=='pending-limit')
          local original=ipairs;ipairs=function(t)if t==A.db.ledger then return function()end,t,0 end;return original(t)end
          local row=Entry('confirmed');ipairs=original;assert(row,'Replacement iterator was ignored')
        """)

    def test_native_mail_yield_observes_completed_trade_and_keeps_invoice_highwater(self):
        self.v.execute("""
          SeedLedger(200,'pending');assert(select(2,Entry('confirmed'))=='pending-limit')
          A.mailOpen=true;A.inboxUpdated=true;INBOX={{typ='buyer',id=9,count=1,bid=90}}
          A:ReadMail();local co=A.jobs.mail;local ok,err=coroutine.resume(co);assert(ok,err)
          assert(coroutine.status(co)=='suspended'and #A.db.ledger==200)
          A.trade={entry=A.db.ledger[1],kind='bid',started=GetTime()};A:FinishTrade('confirmed')
          DrainJobs();local invoice=A.db.ledger[201]
          assert(invoice and invoice.source=='invoice'and invoice.state=='confirmed'and invoice.price==90 and invoice.count==1 and invoice.invoiced)
          assert(invoice.match=='unresolved'and A.db.ledger[1].state=='confirmed')
          local marks=0;for _,mark in pairs(A.db.mailMarks)do marks=marks+1;assert(mark.seen==1)end;assert(marks==1)
          A:ReadMail();DrainJobs();assert(#A.db.ledger==201,'Invoice high-water was replayed')
        """)

    def test_confirmed_batch_bounds_pending_work_without_timing_assertions(self):
        self.v.execute("""
          SeedLedger(5000,'confirmed');local instructions=0
          debug.sethook(function()instructions=instructions+1000 end,'',1000)
          for i=1,500 do assert(Entry('confirmed'))end
          debug.sethook()
          assert(instructions<2000000,'Confirmed invoice admission repeated full ledger scans')
          assert(#A.db.ledger==5500 and A.db.serial==5500)
          for i,row in ipairs(A.db.ledger)do assert(row.id==i and row.state=='confirmed')end
        """)

    def test_invalid_fields_preserve_serial_error_and_later_admission(self):
        self.v.execute("""
          SeedLedger(199,'pending');local ok=pcall(A.NewEntry,A,'buy',1)
          assert(not ok and A.db.serial==200 and #A.db.ledger==199)
          assert(Entry('confirmed').id==201 and Entry('pending').id==202)
          assert(select(2,Entry('confirmed'))=='pending-limit'and #A.db.ledger==201)
        """)

if __name__=='__main__':unittest.main(verbosity=2)
