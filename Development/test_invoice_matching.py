"""Complete financial books, dynamic native writers and bounded invoice work."""
import unittest
from mail_matching_fixture import runtime

class InvoiceMatchingTests(unittest.TestCase):
    def compare(self,body,**options):
        results=[]
        for legacy in (True,False):
            v=runtime(legacy=legacy,**options);v.execute(body);results.append(v.globals().Result)
        self.assertEqual(results[0],results[1])

    def test_unique_ambiguous_bid_partial_and_unmatched_buyers_keep_full_books(self):
        for states in ('confirmed','uncertain','partial','pending','failed'):
            with self.subTest(state=states):
                self.compare("""
                  Reset({Row(1,'bid','STATE',90,9,1),Row(2,'buy','confirmed',80,8,2)},2)
                  Invoices(3,'buyer',9,90,1);RunMail()
                  local first=A.db.ledger[1]
                  if 'STATE'=='pending'or'STATE'=='failed'then assert(not first.invoiced and #A.db.ledger==5)
                  else assert(first.invoiced and first.bidWon and first.kind=='buy'and first.state=='confirmed'and #A.db.ledger==4)end
                  for _,mark in pairs(A.db.mailMarks)do assert(mark.seen==3)end
                  local n=#A.db.ledger;RunMail();assert(#A.db.ledger==n);Result=Canon(A.db)
                """.replace('STATE',states))
        self.compare("""
          Reset({Row(1,'buy','confirmed',90,9,1),Row(2,'bid','uncertain',90,9,1)})
          Invoices(4,'buyer',9,90,1);RunMail()
          assert(not A.db.ledger[1].invoiced and not A.db.ledger[2].invoiced and #A.db.ledger==6)
          for i=3,6 do local r=A.db.ledger[i];assert(r.state=='uncertain'and r.match=='ambiguous-existing-purchases'and r.invoiced and r.fee==7 and r.deposit==3)end
          Result=Canon(A.db)
        """)
        self.compare("""
          local wrongKey=Row(1,'buy','confirmed',90,8,1);wrongKey.link='item:9'
          local wrongCount=Row(2,'bid','confirmed',90,9,2);local match=Row(3,'bid','confirmed',90,9,1)
          local foreign=Row(4,'buy','confirmed',90,9,1);foreign.character='OtherRealm/OtherPlayer'
          Reset({wrongKey,wrongCount,match,foreign});Invoices(2,'buyer',9,90,1);RunMail()
          assert(not wrongKey.invoiced and not wrongCount.invoiced and not foreign.invoiced and match.bidWon and match.invoiced)
          assert(#A.db.ledger==5 and A.db.ledger[5].match=='unresolved');Result=Canon(A.db)
        """)

    def test_seller_remaining_stacks_exact_fees_and_ambiguity_are_live(self):
        self.compare("""
          local post=Row(1,'post','partial',100,9,6);post.stack=2;post.stacks=3;post.posted=3;post.minBid=80
          Reset({post});Invoices(4,'seller',9,90);RunMail()
          assert(post.sold==3 and post.invoiced and #A.db.ledger==5)
          for i=2,4 do local r=A.db.ledger[i];assert(r.kind=='sale'and r.postId==1 and r.count==2 and r.price==90 and r.fee==7 and r.deposit==3 and r.market=='Test/Alliance'and r.match=='unique-candidate')end
          assert(A.db.ledger[5].match=='unresolved'and A.db.ledger[5].count==nil)
          Result=Canon(A.db)
        """)
        for price,min_bid,posted,sold,expected in [(0,80,2,0,2),(100,95,2,0,0),(85,80,2,0,0),(100,80,3,3,0)]:
            with self.subTest(price=price,min_bid=min_bid,posted=posted,sold=sold):
                self.compare(f"""
                  local post=Row(1,'post','uncertain',{price},9,4);post.stack=2;post.stacks={posted};post.posted={posted};post.minBid={min_bid};post.sold={sold}
                  Reset({{post}});Invoices(2,'seller',9,90);RunMail();assert(#A.db.ledger==3)
                  local matched=0;for i=2,3 do if A.db.ledger[i].postId==1 then matched=matched+1;assert(A.db.ledger[i].count==2 and A.db.ledger[i].fee==7)end end
                  assert(matched=={expected} and post.sold=={sold+expected});Result=Canon(A.db)
                """)

    def test_pending_postall_completion_after_first_scan_is_visible_to_next_occurrence(self):
        self.compare("""
          local post=Row(1,'post','pending',100,9,6);post.stack=2;post.stacks=3;post.posted=0;post.minBid=80
          local rows={post};for i=2,256 do rows[i]=Row(i,'cancel','confirmed',i)end;Reset(rows)
          local yield=A.Yield;local done=false
          A.Yield=function(self)
           if not done then
            done=true;A.PostBagCount=function()return 0 end
            local plan={key='9',expected=0,completed=0,index=1,batches={{}}}
            local t={entry=post,kind='post',phase='active',started=GetTime(),acknowledged=3,stacks=3,postAll=plan,messages=0}
            A.trade=t;A:PostAllEvent(t,'AUCTION_MULTISELL_UPDATE',3,3);A:PostAllTick(t)
            assert(post.state=='confirmed'and post.posted==3 and A.trade==nil)
           end
           return yield(self)
          end
          Invoices(10,'seller',9,90);RunMail();A.Yield=yield
          assert(post.sold==3 and post.invoiced)
          assert(A.db.ledger[257].match=='unresolved')
          for i=258,260 do assert(A.db.ledger[i].postId==1 and A.db.ledger[i].count==2)end
          Result=Canon(A.db)
        """)

    def test_native_entry_appended_by_changed_is_indexed_without_duplicate_invoice(self):
        self.compare("""
          local rows={};for i=1,512 do rows[i]=Row(i,'cancel','confirmed',i)end;Reset(rows)
          local changed=A.Changed;local appended
          A.Changed=function(self)
           if not appended then
            appended=true;appended=A:NewEntry('bid',{state='confirmed',key='9',link='item:9',count=1,price=90})
           end
           return changed(self)
          end
          Invoices(10,'buyer',9,90,1);RunMail();A.Changed=changed
          assert(appended and appended.id==514 and appended.invoiced and appended.bidWon and appended.kind=='buy')
          assert(#A.db.ledger==522 and A.db.ledger[513].source=='invoice'and A.db.ledger[515].source=='invoice')
          Result=Canon(A.db)
        """)

    def test_unknown_item_query_keeps_complete_order_and_does_not_stop_after_ambiguity(self):
        self.compare("""
          local rows={};for i=1,600 do rows[i]=Row(i,i<=100 and'buy'or'cancel','confirmed',90,9,1)end;Reset(rows)
          local native=GetItemInfo;local calls={}
          GetItemInfo=function(link)calls[#calls+1]=link;return native(link)end
          Invoices(10,'buyer',9,90,1);RunMail()
          assert(#calls==1000 and #A.db.ledger==610,'Original candidate reads were truncated')
          for i=601,610 do assert(A.db.ledger[i].state=='uncertain')end
          Result=Canon({A.db,calls})
        """)

    def test_missing_metadata_recovers_after_yield_without_a_batch_snapshot(self):
        self.compare("""
          local rows={Row(1,'bid','uncertain',90,9,1)};for i=2,256 do rows[i]=Row(i,'cancel','confirmed',i)end;Reset(rows)
          local query=GetItemInfo;local ready=false
          GetItemInfo=function(link)if not ready then return nil end;return query(link)end
          local yield=A.Yield;A.Yield=function(self)ready=true;return yield(self)end
          Invoices(10,'buyer',9,90,1);RunMail();A.Yield=yield
          assert(rows[1].invoiced and rows[1].bidWon and #A.db.ledger==265)
          assert(A.db.ledger[257].match=='unresolved'and A.db.ledger[258].match=='unresolved')
          Result=Canon(A.db)
        """)

    def test_secure_marked_posthook_keeps_every_native_query_callback(self):
        setup="local native=GetItemInfo;QueryCalls=0;GetItemInfo=function(link)QueryCalls=QueryCalls+1;return native(link)end"
        self.compare("""
          local rows={Row(1,'buy','confirmed',90,9,1),Row(2,'bid','confirmed',90,9,1)}
          for i=3,512 do rows[i]=Row(i,'cancel','confirmed',i)end;Reset(rows)
          Invoices(10,'buyer',9,90,1);RunMail()
          assert(QueryCalls==20,'Secure status must not authorize skipping post-hook callbacks')
          assert(#A.db.ledger==522);for i=513,522 do assert(A.db.ledger[i].state=='uncertain')end
          Result=Canon({A.db,QueryCalls})
        """,trusted=True,setup=setup)

    def test_secure_marked_missing_and_positive_metadata_are_both_live(self):
        setup="local query=GetItemInfo;NameCalls=0;GetItemInfo=function(link)NameCalls=NameCalls+1;if NameCalls==1 then return nil end;return query(link)end"
        self.compare("""
          Reset({Row(1,'bid','uncertain',90,9,1),Row(2,'bid','confirmed',90,9,1)})
          Invoices(3,'buyer',9,90,1);RunMail()
          assert(A.db.ledger[1].bidWon and A.db.ledger[2].bidWon and #A.db.ledger==3)
          assert(A.db.ledger[3].source=='invoice'and A.db.ledger[3].match=='unresolved')
          Result=Canon(A.db)
        """,trusted=True,setup=setup)
        v=runtime(trusted=True,setup=setup)
        v.execute("Reset({Row(1,'bid','uncertain',90,9,1),Row(2,'bid','confirmed',90,9,1)});Invoices(3,'buyer',9,90,1);RunMail();assert(NameCalls==3,'Native positive or missing query callback was skipped')")

    def test_actual_C_query_keeps_complete_first_return_and_call_count(self):
        setup="""
          GetItemInfo=string.upper
          GetInboxInvoiceInfo=function(i)local r=INBOX[i];return r.typ,'ITEM:'..r.id,r.other or'Trader',r.bid,r.buyout or r.bid,r.deposit or 0,r.fee or 0 end
        """
        books=[];counts=[]
        for legacy in (True,False):
            v=runtime(legacy=legacy,trusted=True,setup=setup)
            v.execute("""
              local rows={};for i=1,100 do rows[i]=Row(i,'buy','confirmed',90,9,1)end;Reset(rows)
              Invoices(100,'buyer',9,90,1);CQueries=0
              A:ReadMail();local co=A.jobs.mail
              debug.sethook(co,function(event)if event=='call'and debug.getinfo(2,'f').func==GetItemInfo then CQueries=CQueries+1 end end,'c')
              DrainJobs();debug.sethook(co)
              assert(#A.db.ledger==200);for i=101,200 do assert(A.db.ledger[i].state=='uncertain'and A.db.ledger[i].match=='ambiguous-existing-purchases')end
              Result=Canon(A.db)
            """)
            books.append(v.globals().Result);counts.append(v.globals().CQueries)
        self.assertEqual(books[0],books[1]);self.assertEqual(counts[0],10000)
        self.assertEqual(counts[1],10000)

    def test_query_identity_change_keeps_current_provider_live(self):
        self.compare("""
          Reset({Row(1,'bid','confirmed',90,9,1),Row(2,'bid','confirmed',90,9,1)})
          local changed=A.Changed;local first=true;local query=GetItemInfo
          A.Changed=function(self)if first then first=false;GetItemInfo=function()return 'OtherItem'end end;return changed(self)end
          Invoices(3,'buyer',9,90,1);RunMail();A.Changed=changed;GetItemInfo=query
          assert(not A.db.ledger[1].invoiced and not A.db.ledger[2].invoiced)
          assert(A.db.ledger[3].state=='uncertain'and A.db.ledger[4].match=='unresolved'and A.db.ledger[5].match=='unresolved')
          Result=Canon(A.db)
        """,trusted=True)

    def test_metadata_changes_at_native_yield_are_visible(self):
        setup="local native=GetItemInfo;ItemReady=true;GetItemInfo=function(link)if ItemReady then return native(link)end;return 'OtherItem'end"
        self.compare("""
          local rows={};for i=1,256 do rows[i]=Row(i,'buy','confirmed',90,9,1)end;Reset(rows)
          local yield=A.Yield;A.Yield=function(self)ItemReady=false;return yield(self)end
          Invoices(3,'buyer',9,90,1);RunMail();A.Yield=yield
          assert(A.db.ledger[257].state=='uncertain'and A.db.ledger[258].match=='unresolved'and A.db.ledger[259].match=='unresolved')
          Result=Canon(A.db)
        """,trusted=True,setup=setup)

    def test_legacy_protected_false_sparse_overcap_and_custom_character_fall_back(self):
        changes=["rows[1].price=nil;DynamicPrice=80;rows[1]=setmetatable(rows[1],{__index=function(_,k)if k=='price'then return DynamicPrice end end,__metatable=false});local nativeYield=A.Yield;A.Yield=function(self)DynamicPrice=90;return nativeYield(self)end","rows[1]=setmetatable(rows[1],{__metatable=false})","rows[2]=nil","for i=257,10001 do rows[i]=Row(i,'cancel','confirmed',i)end;A.limits.logs=10010","local original=A.Character;A.Character=function(self)return original(self)end"]
        for change in changes:
            with self.subTest(change=change):
                self.compare("""
                  local rows={};for i=1,256 do rows[i]=Row(i,'cancel','confirmed',i)end
                  rows[1]=Row(1,'bid','uncertain',90,9,1)
                """+change+"""
                  Reset(rows);Invoices(10,'buyer',9,90,1);RunMail();Result=Canon(A.db)
                """)

    def test_owner_change_inside_indexed_yield_finishes_original_live_suffix(self):
        self.compare("""
          local rows={};for i=1,768 do rows[i]=Row(i,i<=200 and'post'or'cancel','confirmed',100);rows[i].posted=3;rows[i].stack=1;rows[i].minBid=80 end;Reset(rows)
          local yield=A.Yield;local ticks=0;local character=A.Character;local trace={}
          A.Yield=function(self)ticks=ticks+1;if ticks==7 then A.Character=function(owner)trace[#trace+1]='character';return character(owner)end end;return yield(self)end
          Invoices(10,'seller',9,90);RunMail();A.Yield=yield;A.Character=character
          assert(#A.db.ledger==778 and A.db.ledger[769].match=='unresolved'and A.db.ledger[770].match=='unresolved')
          Result=Canon({A.db,trace})
        """)

    def test_full_pending_cap_keeps_highwater_until_native_trade_frees_capacity(self):
        self.compare("""
          local rows={};for i=1,200 do rows[i]=Row(i,'bid','pending',i)end;Reset(rows)
          Invoices(10,'buyer',9,90,1);RunMail();assert(#A.db.ledger==200 and A.db.serial==200)
          for _,mark in pairs(A.db.mailMarks)do assert(mark.seen==0)end
          A.trade={entry=rows[1],kind='bid',started=GetTime()};A:FinishTrade('failed');RunMail()
          assert(#A.db.ledger==210);for _,mark in pairs(A.db.mailMarks)do assert(mark.seen==10)end
          Result=Canon(A.db)
        """)

    def test_multiset_shrink_reappearance_and_growth_preserve_original_highwater(self):
        self.compare("""
          Reset();Invoices(3,'buyer',9,90,1);RunMail();assert(#A.db.ledger==3)
          Invoices(1,'buyer',9,90,1);RunMail();assert(#A.db.ledger==3)
          for _,mark in pairs(A.db.mailMarks)do assert(mark.seen==3 and mark.ambiguous and mark.warned)end
          Invoices(3,'buyer',9,90,1);RunMail();assert(#A.db.ledger==3)
          Invoices(4,'buyer',9,90,1);RunMail();assert(#A.db.ledger==4)
          for _,mark in pairs(A.db.mailMarks)do assert(mark.seen==4 and mark.ambiguous and mark.warned)end
          Result=Canon({A.db,A.status})
        """)

    def test_query_error_keeps_original_error_object_and_uncommitted_invoice(self):
        self.compare("""
          Reset({Row(1,'buy','confirmed',90,9,1)});Invoices(3,'buyer',9,90,1)
          local marker={original_error=true};GetItemInfo=function()error(marker)end
          A:ReadMail();local ok,err=coroutine.resume(A.jobs.mail)
          assert(not ok and err==marker and #A.db.ledger==1 and A.db.serial==1)
          for _,mark in pairs(A.db.mailMarks)do assert(mark.seen==0)end
          Result=Canon(A.db)
        """)

    def test_database_handover_inside_indexed_yield_keeps_original_bound_iterator(self):
        self.compare("""
          local rows={};for i=1,768 do rows[i]=Row(i,i<=200 and'post'or'cancel','confirmed',100);rows[i].posted=3;rows[i].stack=1;rows[i].minBid=80 end;Reset(rows)
          local yield=A.Yield;local ticks=0
          A.Yield=function(self)ticks=ticks+1;if ticks==7 then MortoizesAuctionsDB={serial=1000};A:InitStorage()end;return yield(self)end
          Invoices(10,'seller',9,90);RunMail();A.Yield=yield
          assert(#A.db.ledger==9 and A.db.serial==1009 and next(A.db.mailMarks)==nil)
          for _,row in ipairs(A.db.ledger)do assert(row.kind=='sale'and row.state=='confirmed'and row.match=='unresolved')end
          Result=Canon(A.db)
        """)

    def test_candidate_work_is_bounded_for_missing_buyer_price_among_many_posts(self):
        v=runtime();v.execute("""
          local rows={};for i=1,5000 do rows[i]=Row(i,'post','confirmed',100);rows[i].posted=1;rows[i].minBid=80 end;Reset(rows)
          Invoices(100,'buyer',9,90,1);local instructions=0
          A:ReadMail();local co=A.jobs.mail
          debug.sethook(co,function()instructions=instructions+1000 end,'',1000)
          DrainJobs();debug.sethook(co)
          assert(instructions<5000000,'Missing buyer price repeatedly traversed unrelated seller buckets')
          assert(#A.db.ledger==5100);for _,mark in pairs(A.db.mailMarks)do assert(mark.seen==100)end
        """)

    def test_same_length_database_handover_in_query_preserves_lookup_context(self):
        self.compare("""
          local rows={};for i=1,768 do rows[i]=Row(i,'cancel','confirmed',i)end
          local first=Row(1,'bid','confirmed',90,9,1);local second=Row(200,'bid','pending',90,9,1)
          rows[1]=first;rows[200]=second;Reset(rows)
          local set=A.SetLedgerState;local completed=false
          A.SetLedgerState=function(self,row,state)
           set(self,row,state)
           if row==first and not completed then
            completed=true;A.trade={entry=second,kind='bid',started=GetTime()};A:FinishTrade('confirmed')
           end
          end
          local query=GetItemInfo;local trace={};local fresh
          GetItemInfo=function(link)
           trace[#trace+1]={link,A.db.serial}
           if #trace==2 then
            local replacement={};for i=1,768 do replacement[i]=Row(i,'cancel','confirmed',i)end
            fresh=Row(500,'bid','confirmed',90,9,1);replacement[500]=fresh
            MortoizesAuctionsDB={ledger=replacement,serial=1000};A:InitStorage()
           end
           return query(link)
          end
          Invoices(10,'buyer',9,90,1);RunMail();A.SetLedgerState=set;GetItemInfo=query
          assert(fresh and fresh.invoiced and fresh.bidWon and #A.db.ledger==775 and A.db.serial==1007)
          assert(#trace==3 and trace[3][2]==1000,'Lookup observed a stale indexed owner after financial admission')
          Result=Canon({A.db,trace})
        """)

    def test_cancelled_mail_index_does_not_retain_old_ledger_graph(self):
        v=runtime();v.execute("""
          local rows={};for i=1,512 do rows[i]=Row(i,'buy','confirmed',90,9,1)end;Reset(rows)
          local weak=setmetatable({rows},{__mode='v'});rows=nil;Invoices(10,'buyer',9,90,1)
          A:ReadMail();local co=A.jobs.mail;local ok,err=coroutine.resume(co);assert(ok,err)
          assert(coroutine.status(co)=='suspended');A.jobs.mail=nil;co=nil
          MortoizesAuctionsDB={};A:InitStorage();collectgarbage('collect');collectgarbage('collect')
          assert(weak[1]==nil,'Cancelled job retained the indexed ledger')
        """)

if __name__=='__main__':unittest.main(verbosity=2)
