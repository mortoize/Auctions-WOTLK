local A=MortoizesAuctions
INIT();drain();A.ah=true;A.marketKey=A:MarketKey()
local checks=0
local function check(v,label) assert(v,label);checks=checks+1 end
local function plan(rows,n,extra,cap,budget)
 local result,reason
 A:PlanPurchase(rows,'44',n,extra,cap,budget,function(p,_,r) result,reason=p,r end)
 local resumes=0
 while A.jobs.planner do
  local co=A.jobs.planner;local ok,err=coroutine.resume(co);assert(ok,err)
  resumes=resumes+1;if coroutine.status(co)=='dead' then A.jobs.planner=nil end
 end
 return result,reason,resumes
end
-- Independent exhaustive subsets, including oversized stacks, prices and foreign owners.
math.randomseed(33512340)
for case=1,240 do
 local rows={};local n=math.random(1,20);local extra=math.random(0,6)
 local cap=case%3==0 and math.random(2,20) or 0;local budget=case%4==0 and math.random(10,150) or 0
 for i=1,math.random(2,11) do
  rows[i]={key=i%7==0 and '45' or '44',count=math.random(1,16),buyout=math.random(1,75),owner=i%8==0 and 'Mortoize' or (i%9==0 and '' or 'Trader'),index=i}
 end
 local best,bq
 for mask=1,2^#rows-1 do
  local qty,cost,valid=0,0,true
  for i,row in ipairs(rows) do if math.floor(mask/2^(i-1))%2==1 then
   qty=qty+row.count;cost=cost+row.buyout
   if row.key~='44' or row.owner=='' or row.owner=='Mortoize' or (cap>0 and row.buyout/row.count>cap) then valid=false end
  end end
  if valid and qty>=n and qty<=n+extra and (budget==0 or cost<=budget) and (not best or cost<best or cost==best and qty<bq) then best,bq=cost,qty end
 end
 local result,reason=plan(rows,n,extra,cap,budget)
 check((best==nil and result==nil and reason=='unavailable') or (result and result.cost==best and result.quantity==bq),'exhaustive optimum case '..case)
 if result then
  local used,qty,cost={},0,0
  for _,row in ipairs(result.rows) do check(not used[row],'one native occurrence used at most once');used[row]=true;qty=qty+row.count;cost=cost+row.buyout end
  check(qty==result.quantity and cost==result.cost,'reconstructed stacks agree')
 end
end
local rows={}
for i=1,5000 do rows[i]={key='44',count=20,buyout=i==4999 and 100 or 200,owner='Trader',index=i} end
local result,_,resumes=plan(rows,20,0,0,0)
check(result and result.cost==100 and result.rows[1]==rows[4999],'large book retains the cheapest late occurrence')
check(result.considered==5000 and result.retained==1,'dominance removes only provably unnecessary stacks')
check(resumes<100,'large book does not wait one frame per offer')
for _,row in ipairs(rows) do row.buyout=200 end
result=plan(rows,40,0,0,0)
check(#result.rows==2 and result.rows[1]==rows[2] and result.rows[2]==rows[1],'equal-price tie retains original source occurrences')
return {checks=checks,large_book_resumes=resumes,offers=5000,retained_for_twenty=1,exhaustive_cases=240}
