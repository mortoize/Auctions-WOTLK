local A=MortoizesAuctions
local W=A.BrowseWidgets
local events=CreateFrame('Frame')
local trainer,job,filters
local function restoreFilters()
 local saved=filters;filters=nil
 if saved then for k,value in pairs(saved) do SetTrainerServiceTypeFilter(k,value) end end
end

local function services()
 local rows,keys={},{}
 for i=1,GetNumTrainerServices() do
  local name,rank,state=GetTrainerServiceInfo(i)
  if name and state~='header' then
   local link=GetTrainerServiceItemLink and GetTrainerServiceItemLink(i)
   local id=link and tonumber(link:match('spell:(%d+)') or link:match('enchant:(%d+)'))
   local key=id and tostring(id) or name..'/'..(rank or '')
   local cost,cp1,cp2=GetTrainerServiceCost(i)
   local r={index=i,key=key,name=name,rank=rank or '',state=state,id=id,cost=cost,primary=(cp1 or 0)>0 or (cp2 or 0)>0}
   rows[#rows+1]=r
   if keys[key] then keys[key].ambiguous=true;r.ambiguous=true end
   keys[key]=r
  end
 end
 return rows,keys
end
local function eligible(r)
 return r and not r.ambiguous and r.state=='available' and type(r.cost)=='number'
end
local function advance()
 if not job or not trainer then return end
 local _,keys=services()
 if UnitGUID and UnitGUID('npc')~=job.npc then job=nil;return end
 if job.pending then
  local r=keys[job.pending.key]
  if r and r.state~='used' and not (r.id and IsSpellKnown and IsSpellKnown(r.id)) then return end
  job.pending=nil
 end
 while job.next<=#job.order do
  local original=job.order[job.next];job.next=job.next+1
  local r=keys[original.key]
  if eligible(r) and not r.primary then
   if r.cost>original.cost or r.cost>GetMoney() then
    job=nil;A:Notify(A:L('Training stopped. Price or available money changed.','A tanulás megállt. Megváltozott az ár vagy az elérhető pénz.'));return
   end
   job.pending=r;job.deadline=GetTime()+6;events:Show()
   BuyTrainerService(r.index);return
  end
 end
 job=nil
end
local function goalServices()
 local active=A:ActiveCraftQueue()
 local route=active and active.mode=='goal' and active.route or A:CurrentProfessionRoute()
 local rank,learned=A:ProfessionSkill(route)
 local limit,target,known=A:ProfessionGoalLimit(route,learned)
 local ids,names={},{}
 local function include(r)
  if r then ids[r.id]=true;names[(GetSpellInfo and GetSpellInfo(r.id)) or r.name]=true end
 end
 if learned and not known then
  if target and not target.invalid then include(target) end
  if rank<limit then local step=A:GuideStep(route,rank);include(step and step.spell) end
 end
 return function(r) return r.id and ids[r.id] or not r.id and names[r.name] end
end
function A:RenderProfessionTrainer()
 local f=self.trainerPanel
 if not f or not f:IsShown() or not trainer then return end
 local rows,keys=services()
 f.rowsData=rows;f.offset=math.min(f.offset or 0,math.max(0,#rows-8))
 local available,total=0,0
 for _,r in ipairs(rows) do if eligible(r) and not r.primary then available=available+1;total=total+r.cost end end
 local states={used=self:L('Learned','Megtanulva'),available=self:L('Available','Tanulható'),unavailable=self:L('Requirements','Feltétel hiányzik')}
 for i,b in ipairs(f.rows) do
  local r=rows[f.offset+i];b.data=r
  if r then b:SetText((f.selected==r.key and '› ' or '')..r.name..' '..r.rank..'  •  '..(states[r.state] or r.state)..'  •  '..self:Money(r.cost));b:Show()
  else b:Hide() end
 end
 f.all:SetText(self:L('Learn all','Mind megtanulása')..' ('..available..') • '..self:Money(total))
 if job or available==0 or total>GetMoney() then f.all:Disable() else f.all:Enable() end
 local matches=goalServices();local goals=0
 for _,r in ipairs(rows) do if eligible(r) and not r.primary and matches(r) then goals=goals+1 end end
 f.goal:SetText(self:L('For goal','A célhoz')..' ('..goals..')');if job or goals==0 then f.goal:Disable() else f.goal:Enable() end
 if job or not eligible(keys[f.selected]) then f.learn:Disable() else f.learn:Enable() end
end
function A:TrainServices(all)
 if not trainer or job then return end
 local f=self.trainerPanel;local rows,keys=services()
 if not all then
  local r=keys[f.selected]
  if not eligible(r) or r.cost>GetMoney() then return end
  if r.primary then
   if ClassTrainer_SetSelection and ClassTrainerTrainButton_OnClick and ClassTrainerFrame then
    ClassTrainerFrame.selectedService=r.index;ClassTrainer_SetSelection(r.index);ClassTrainerTrainButton_OnClick()
   end
   return
  end
  rows={r}
 end
 local selected,total={},0
 local matches=all=='goal' and goalServices()
 for _,r in ipairs(rows) do if eligible(r) and not r.primary and (not matches or matches(r)) then selected[#selected+1]=r;total=total+r.cost end end
 if #selected==0 or total>GetMoney() then return end
 job={order=selected,next=1,npc=UnitGUID and UnitGUID('npc')};advance();self:RenderProfessionTrainer()
end
function A:OpenProfessionTrainer()
 if not IsTradeskillTrainer or not IsTradeskillTrainer() or not GetNumTrainerServices or not BuyTrainerService then return end
 trainer=true
 if GetTrainerServiceTypeFilter and SetTrainerServiceTypeFilter and not filters then
  filters={}
  for _,k in ipairs({'available','unavailable','used'}) do
   local value=GetTrainerServiceTypeFilter(k)
   if not value or value==0 then filters[k]=0;SetTrainerServiceTypeFilter(k,1) end
  end
 end
 if ExpandTrainerSkillLine then ExpandTrainerSkillLine(0) end
 local f=self.trainerPanel
 if not f then
  f=CreateFrame('Frame','MortoizesAuctionsTrainer',UIParent);self.trainerPanel=f;f.workshopTheme=true
  f:SetSize(490,330);f:SetTemplate('Default');f:SetFrameStrata('DIALOG');f:SetClampedToScreen(true);f:EnableMouse(true);f:SetPoint('CENTER')
  W.label(f,self:L('Profession trainer','Szakmaoktató'),12,-9,410)
  W.button(f,'X',449,-7,28,function() f:Hide() end)
  f.rows={}
  for i=1,8 do
   f.rows[i]=W.button(f,'',10,-39-(i-1)*25,470,function(b) f.selected=b.data.key;A:RenderProfessionTrainer() end)
  end
  f:EnableMouseWheel(true);f:SetScript('OnMouseWheel',function(_,d) f.offset=math.max(0,f.offset-d*3);A:RenderProfessionTrainer() end)
  f.learn=W.button(f,self:L('Learn selected','Kijelölt megtanulása'),10,-265,170,function() A:TrainServices(false) end)
  f.all=W.button(f,'',187,-265,293,function() A:TrainServices(true) end)
  f.goal=W.button(f,'',10,-296,210,function() A:TrainServices('goal') end)
  f:SetScript('OnHide',function() job=nil;restoreFilters();if trainer and CloseTrainer then trainer=nil;CloseTrainer() end;A:ReleaseTrainerPresentation() end)
  UISpecialFrames=UISpecialFrames or {};table.insert(UISpecialFrames,'MortoizesAuctionsTrainer')
 end
 f.selected=nil;f.offset=0;self:InstallProfessionPresenters();f:Show();self:RenderProfessionTrainer()
end
events:RegisterEvent('TRAINER_SHOW');events:RegisterEvent('TRAINER_UPDATE');events:RegisterEvent('TRAINER_CLOSED');events:RegisterEvent('PLAYER_MONEY')
events:SetScript('OnEvent',function(_,event)
 if not A.initialized then return end
 if event=='TRAINER_SHOW' then job=nil;trainer=nil;if A.trainerPanel then A.trainerPanel:Hide() end;A:OpenProfessionTrainer()
 elseif event=='TRAINER_CLOSED' then trainer=nil;job=nil;if A.trainerPanel then A.trainerPanel:Hide() end;restoreFilters();A:ReleaseTrainerPresentation()
 elseif trainer then
  if event=='TRAINER_UPDATE' then advance() end
  A:RenderProfessionTrainer()
 end
end)
events:SetScript('OnUpdate',function()
 if not job then events:Hide();return end
 if job.pending and GetTime()>job.deadline then
  job=nil;A:Notify(A:L('Training confirmation timed out. Check the trainer list.','A tanulás visszaigazolása elmaradt. Ellenőrizd az oktató listáját.'));A:RenderProfessionTrainer()
 end
end)
