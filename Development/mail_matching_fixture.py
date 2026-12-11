"""Full TOC and exact source/ZIP Mail; frozen owned S40 match body for parity."""
import os,zipfile
from pathlib import Path
from job_fixture import runtime as full_runtime
D=Path(__file__).resolve().parent
def mail_text():
    archive=os.environ.get('AUCTIONS_TEST_ARCHIVE')
    if archive:
        with zipfile.ZipFile(archive)as z:return z.read('Mortoizes_Auctions/Mail.lua').decode('utf-8-sig')
    source=Path(os.environ.get('AUCTIONS_TEST_SOURCE',str(D.parent/'Source/Mortoizes_Auctions')))
    return(source/'Mail.lua').read_text('utf-8-sig')
def runtime(legacy=False,trusted=False,setup=''):
    v=full_runtime()
    v.execute("""
      GetInboxItemLink=function(i,slot)local r=INBOX[i];if slot==1 and r.count then return 'item:'..r.id end end
      function Row(id,kind,state,price,key,count)
       return {id=id,kind=kind,state=state,price=price,key=tostring(key or 9),link='item:'..(key or 9),count=count or 1,at=A:Now(),character=A:Character(),market='Test/Alliance'}
      end
      function Reset(rows,n)
       A.db.ledger=rows or {};A.db.serial=n or #A.db.ledger;A.db.mailMarks={};A.db.summaries={};A.db.lists={}
       A.mailOpen=true;A.inboxUpdated=true;A.jobs={};A.jobQueue=nil;A.jobQueued=nil;A.trade=nil;INBOX={}
      end
      function Invoices(n,kind,id,bid,count)
       INBOX={};for i=1,n do INBOX[i]={typ=kind or 'buyer',id=id or 9,bid=bid or 90,count=count,fee=7,deposit=3,money=80}end
      end
      function RunMail()A:ReadMail();return DrainJobs()end
    """)
    if setup:v.execute(setup)
    v.execute("issecurevariable=function(name)return name=='GetItemInfo' end"if trusted else'issecurevariable=nil')
    v.execute((D/'tests/mail_matching_before.lua').read_text('utf-8-sig')if legacy else mail_text(),name='MailBaseline.lua'if legacy else'Mail.lua')
    return v
