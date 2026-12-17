-- Route only this addon's ElvUI pages through the optional owned adapter.
local function MortoizeSelectGroup(dialog, app, ...)
 local engine = ElvUI and ElvUI[1]
 if app == 'ElvUI' and engine and engine.Mortoize and type(engine.Mortoize.SelectOptionsPath) == 'function' and type(engine.MortoizeOpenOptions) == 'function' then
  return engine:MortoizeOpenOptions({...})
 end
 return dialog:SelectGroup(app, ...)
end
-- End owned options route adapter.
local function __m(value) local L=_G["Mortoizes_Auctions_DocumentationLocale"];return L and L:Source(value)or value end
local A=MortoizesAuctions
local E=ElvUI[1]
local W=A.BrowseWidgets
local function text(en,hu) return A:L(en,hu) end
local function openOptions()
 if InCombatLockdown and InCombatLockdown() then return end
 local dialog=E.Libs and E.Libs.AceConfigDialog
 if not (dialog and dialog.OpenFrames and dialog.OpenFrames.ElvUI) and E.MortoizeOpenOptions then E:MortoizeOpenOptions() end
 A:InsertOptions();dialog=E.Libs and E.Libs.AceConfigDialog
 if dialog and dialog.SelectGroup then MortoizeSelectGroup(dialog, 'ElvUI','mortoizesAuctions','disenchant') end
end
function A:DEYieldText(row)
 local lines={};if not row or not row.data then return '' end
 local loot=self.disenchantData.loot[row.data[2]] or {};local grouped={}
 for _,entry in ipairs(loot) do
  if entry[3]>0 then
   local group=grouped[entry[3]] or {sum=0,zero=0};grouped[entry[3]]=group
   if entry[2]==0 then group.zero=group.zero+1 else group.sum=group.sum+entry[2] end
  end
 end
 local value,missing=0,0
 for _,entry in ipairs(loot) do
  local probability=entry[2]/100
  if entry[2]==0 and entry[3]>0 then local group=grouped[entry[3]];probability=math.max(0,100-group.sum)/math.max(1,group.zero)/100 end
  local amount=probability*(entry[4]+entry[5])/2
  if amount>0 then
   local link=self:ItemLink(tostring(entry[1]));local name=GetItemInfo(entry[1]) or ('#'..entry[1])
   lines[#lines+1]=(link or name)..' x'..string.format('%.2f',amount)
   local price=self:ProfessionCachedUnit(tostring(entry[1]))
   if price then value=value+price*amount else missing=missing+1 end
  end
 end
 return text('Reference mean yield: ','Referencia szerinti átlagos hozam: ')..table.concat(lines,', ')..'\n'..
  text('Estimated material value: ','Becsült anyagérték: ')..(missing>0 and text('incomplete','hiányos') or self:Money(value))..
  text(' | Reference data, not guaranteed realm loot.',' | Referenciaadat, nem garantált realmhozam.')
end
function A:RenderDisenchant()
 local f=self.disenchantWindow;if not f or not f:IsShown() then return end
 local state=self:DEEvaluate();self.deState=state
 local selected
 local advance=self.deAdvanceAfter
 if advance then
  self.deAdvanceAfter=nil
  for _,row in ipairs(state.candidates) do
   if row.bag>advance.bag or row.bag==advance.bag and row.slot>advance.slot then selected=row;break end
  end
  selected=selected or state.candidates[1] or state.bank[1]
 end
 for _,row in ipairs(state.rows) do
  local old=self.deSelected
  if not selected and old and row.bag==old.bag and row.slot==old.slot and row.link==old.link then selected=row;break end
 end
 selected=selected or state.candidates[1] or state.bank[1] or state.rows[1];self.deSelected=selected
 if selected and advance then
  for i,row in ipairs(state.rows) do if row==selected and (i<=f.offset or i>f.offset+8) then f.offset=math.max(0,i-8);break end end
 end
 f.summary:SetText(text('Enchanting: ','Enchanting: ')..state.rank..' | '..#state.candidates..text(' bag candidates',' táskás jelölt')..' | '..#state.bank..text(' bank candidates',' banki jelölt'))
 f.offset=math.min(f.offset,math.max(0,#state.rows-8))
 for i,button in ipairs(f.rows) do
  local row=state.rows[f.offset+i];button.row=row
  if row then
   button.name:SetText(self:DisplayItem(row))
   button.detail:SetText((row.bank and text('Bank','Bank') or text('Bags','Táska'))..__m(' | ilvl ')..(row.level or '?')..' | '..(row.reason or row.rule or ''))
   self:UISelection(button,selected==row);button:Show()
  else button:Hide() end
 end
 f.selected:SetText(selected and self:DisplayItem(selected) or text('No item selected','Nincs kijelölt tárgy'))
 f.yield:SetText(self:DEYieldText(selected))
 local pending=self.dePending
 local blocked=self:DEBlockReason(selected)
 self.deDisplayedBlock=blocked
 local status=state.reason or blocked or self.deMessage or text('One click disenchants one item. The next item is selected automatically.','Egy kattintás egy bontás. A következő tárgy kijelölése automatikus.')
 if InCombatLockdown and InCombatLockdown() then status=text('Paused in combat','Harc közben szünetel') end
 f.status:SetText(status)
 if not (InCombatLockdown and InCombatLockdown()) then
  self:DEPrepareAction(not blocked and selected or nil,state.spell)
  if self.dePrepared then f.cast:Enable();f.cast:SetAlpha(1) else f.cast:Disable();f.cast:SetAlpha(.4) end
 end
 if #state.bank>0 and self.bankOpen and not pending and not self:QueueSupplyBusy() then f.withdraw:Enable() else f.withdraw:Disable() end
 if selected then f.never:Enable() else f.never:Disable() end
 f.enabled:SetChecked(self:DEConfig().enabled)
end
function A:ShowDisenchant()
 if InCombatLockdown and InCombatLockdown() then self.pendingDisenchant=true;return end
 local f=self.disenchantWindow
 if not f then
  f=CreateFrame('Frame','MortoizesAuctionsDisenchant',UIParent);self.disenchantWindow=f
  self:UIFrame(f);f:SetSize(780,570);f:SetPoint('CENTER');f:SetFrameStrata('DIALOG');f:SetClampedToScreen(true)
  f:SetMovable(true);f:RegisterForDrag('LeftButton');f:EnableMouse(true)
  f:SetScript('OnDragStart',function(s) if not InCombatLockdown() then s:StartMoving() end end)
  f:SetScript('OnDragStop',function(s) s:StopMovingOrSizing() end)
  W.label(f,self.title..' | '..text('Disenchant','Bontás'),14,-10,610)
  W.button(f,'X',738,-8,28,function() if not InCombatLockdown() then f:Hide() end end)
  f.summary=W.label(f,'',14,-42,750)
  W.button(f,text('Rules','Szabályok'),14,-70,150,openOptions)
  W.button(f,text('Refresh','Frissítés'),172,-70,150,function()
   if A.dePending and not (UnitCastingInfo and UnitCastingInfo('player')) and not (LootFrame and LootFrame:IsShown()) and GetTime()-A.dePending.started>20 then A.dePending=nil end
   A.auctionableCache=nil;A:RequestDERefresh()
  end)
  W.button(f,text('Help','Súgó'),330,-70,130,function() A:OpenHelp('disenchant') end)
  f.enabled=W.check(f,text('Enable helper','Segéd engedélyezése'),478,-72,280)
  f.enabled:SetScript('OnClick',function() A:DEConfig().enabled=f.enabled:GetChecked() and true or false;A.deMessage=nil;A:DEInvalidateAction();A:RenderDisenchant() end)
  f.rows={};f.offset=0
  for i=1,8 do
   local b=W.button(f,'',14,-108-(i-1)*35,750,function(s) A.deSelected=s.row;A:RenderDisenchant() end);b:SetHeight(33)
   b.name=W.label(b,'',6,-2,300,26);b.detail=W.label(b,'',312,-2,430,26)
   b:SetScript('OnEnter',function(s) if s.row then A:ShowItemTooltip(s,s.row) end end)
   b:SetScript('OnLeave',function() GameTooltip:Hide() end);f.rows[i]=b
  end
  f:EnableMouseWheel(true);f:SetScript('OnMouseWheel',function(_,d) f.offset=math.max(0,f.offset-d*3);A:RenderDisenchant() end)
  f.selected=W.label(f,'',14,-398,750,22)
  f.yield=W.label(f,'',14,-424,750,66)
  f.withdraw=W.button(f,text('Prepare from bank','Előkészítés a bankból'),14,-494,232,function() A:DEBankWithdraw() end)
  f.never=W.button(f,text('Never disenchant','Soha ne bontsa'),254,-494,232,function()
   if A.deSelected then A:DEConfig().never[A.deSelected.key]=true;A:RequestDERefresh() end
  end)
  local cast=CreateFrame('Button',nil,f,'SecureActionButtonTemplate');f.cast=cast
  cast:SetPoint('TOPLEFT',494,-494);cast:SetSize(270,24);cast:EnableMouse(true);E:GetModule('Skins'):HandleButton(cast)
  local label=cast:CreateFontString(nil,'OVERLAY','GameFontNormal');label:SetAllPoints();label:SetJustifyH('CENTER');self:UIFont(label)
  label:SetText(text('Disenchant selected item','Kijelölt tárgy bontása'));cast:SetFontString(label)
  cast:RegisterForClicks('LeftButtonUp');cast:SetScript('PreClick',function(s,button,down) A:DEPreClick(s,button,down) end)
  cast:SetScript('PostClick',function() A:DEPostClick() end)
  if RegisterStateDriver then RegisterStateDriver(cast,'visibility','[combat] hide; show') else cast:Hide() end
  f.status=W.label(f,'',14,-530,750,30)
  f:SetScript('OnShow',function() A:RequestDERefresh() end)
  f:SetScript('OnHide',function() A:DEInvalidateAction() end)
 end
 if not self.deDriver then
  local driver=CreateFrame('Frame');self.deDriver=driver
  for _,event in ipairs({'BAG_UPDATE','ITEM_LOCK_CHANGED','PLAYERBANKSLOTS_CHANGED','BANKFRAME_OPENED','BANKFRAME_CLOSED','SPELLS_CHANGED','CHAT_MSG_SKILL','PLAYER_REGEN_DISABLED','PLAYER_REGEN_ENABLED','UNIT_SPELLCAST_SENT','UNIT_SPELLCAST_START','UNIT_SPELLCAST_STOP','UNIT_SPELLCAST_CHANNEL_STOP','UNIT_SPELLCAST_SUCCEEDED','UNIT_SPELLCAST_FAILED','UNIT_SPELLCAST_INTERRUPTED','UI_ERROR_MESSAGE','LOOT_OPENED','LOOT_CLOSED'}) do driver:RegisterEvent(event) end
  driver:SetScript('OnEvent',function(_,event,...)
   if event=='PLAYER_REGEN_ENABLED' and A.pendingDisenchant then A.pendingDisenchant=nil;A:ShowDisenchant() end
   A:DEEvent(event,...)
  end)
  driver:SetScript('OnUpdate',function()
   A:DEPendingTick()
   local shown=A.disenchantWindow and A.disenchantWindow:IsShown()
   if shown and GetTime()>=(driver.blockCheckAt or 0) then
    driver.blockCheckAt=GetTime()+.2
    if A:DEBlockReason(A.deSelected)~=A.deDisplayedBlock then A:RequestDERefresh() end
   end
   if A.deRefreshAt and GetTime()>=A.deRefreshAt then A.deRefreshAt=nil;A:RenderDisenchant() end
   if not A.deRefreshAt and not A.dePending and not shown then driver:Hide() end
  end)
 end
 f:Show();self:RenderDisenchant();self:RequestDERefresh()
end
function A:BuildDEOptions()
 local function changed() A:DEInvalidateAction();A:RequestDERefresh() end
 local function cfg() return A:DEConfig() end
 local function rule() return cfg().rules[A.deEditRule or 1] end
 local args={
  intro={type='description',order=0,width='full',name=text('Character-local rules. Preview is automatic; every disenchant requires a secure click. Bank items are moved to bags first. Craft queue reservations remain protected.','Karakterhelyi szabályok. Az előnézet automatikus; minden bontás secure kattintást igényel. A banki tárgyakat előbb táskába készítjük. A gyártósor foglalásai védettek.')},
  enabled={type='toggle',order=1,name=text('Enable helper','Segéd engedélyezése'),get=function() return cfg().enabled end,set=function(_,v) cfg().enabled=v;changed() end},
  open={type='execute',order=2,name=text('Open disenchant panel','Bontás megnyitása'),func=function() if E.Config_CloseWindow then E:Config_CloseWindow() end;A:OpenTool('disenchant','launcher') end},
  launcher={type='toggle',order=2.1,width='double',name=text('ElvUI bag Disenchant button','ElvUI táska Disenchant gomb'),
   get=function() return A:BagLauncherEnabled() end,set=function(_,v) cfg().showBagLauncher=v;A:UpdateDELaunchers() end,
   desc=text('Opens this window; never casts directly. The shared minimap launcher has its own visibility setting under Launcher and windows.','Ezt az ablakot nyitja, közvetlenül nem bont. A közös minimapgyorsgomb láthatósága a Gyorsgomb és ablakok alatt külön állítható.')},
  autoLoot={type='toggle',order=3,name=text('Collect this helper’s loot','A segéd saját lootjának átvétele'),get=function() return cfg().autoLoot end,set=function(_,v) cfg().autoLoot=v end},
  protectSets={type='toggle',order=4,name=text('Protect equipment-set item IDs','Felszerelésszettek tárgy-ID-inek védelme'),get=function() return cfg().protectSets end,set=function(_,v) cfg().protectSets=v;changed() end},
  selected={type='select',order=5,name=text('Rule','Szabály'),disabled=function() return #cfg().rules==0 end,values=function() local out={};for i,r in ipairs(cfg().rules) do out[i]=r.name end;return out end,get=function() return rule() and (A.deEditRule or 1) or nil end,set=function(_,v) A.deEditRule=v end},
  delete={type='execute',order=5.1,name=text('Delete rule','Szabály törlése'),disabled=function() return not rule() end,
   confirm=function() return text('Delete this rule?','Törlöd ezt a szabályt?') end,func=function()
    if rule() then table.remove(cfg().rules,A.deEditRule or 1) end;A.deEditRule=1;changed()
   end},
  create={type='input',order=6,name=text('New rule name','Új szabály neve'),get=function() return '' end,set=function(_,v)
   if v:match('%S') and #cfg().rules<20 then local r=A:Copy(rule() or A:DefaultDERule());r.name=v:sub(1,64);r.enabled=false;cfg().rules[#cfg().rules+1]=r;A.deEditRule=#cfg().rules;changed() end
  end},
 }
 local fields={
  name={type='input',name=text('Rule name','Szabály neve')},
  enabled={type='toggle',name=text('Rule enabled','Szabály aktív')},
  priority={type='range',min=0,max=100,step=1,name=text('Priority','Prioritás')},
  minLevel={type='range',min=1,max=300,step=1,name=text('Minimum item level','Minimum itemlevel')},
  maxLevel={type='range',min=1,max=300,step=1,name=text('Maximum item level','Maximum itemlevel')},
  kind={type='select',values={any=text('Any type','Bármely típus'),weapon=text('Weapon','Fegyver'),armor=text('Armor','Páncél')},name=text('Item type','Tárgytípus')},
  binding={type='select',values={any=text('Any binding','Bármely kötés'),bound=text('Bound / BoP','Kötött / BoP'),unbound=text('Tradeable','Kereskedhető')},name=text('Binding','Kötés')},
  bags={type='toggle',name=text('Bags','Táskák')},
  bank={type='toggle',name=text('Bank (when open)','Bank (nyitott banknál)')},
  keep={type='range',min=0,max=200,step=1,name=text('Keep quantity per variant','Megtartandó mennyiség változatonként')},
 }
 local group={type='group',order=7,inline=true,name=text('Selected rule','Kijelölt szabály'),hidden=function() return not rule() end,args={}}
 args.rule=group
 local order={'name','enabled','priority','minLevel','maxLevel','kind','binding','bags','bank','keep'}
 for i,key in ipairs(order) do
  local field=key;local option=fields[field];option.order=i;option.get=function() return rule()[field] end
  option.set=function(_,v) rule()[field]=type(v)=='string' and v:sub(1,64) or v;changed() end
  group.args[field]=option
 end
 for i=2,4 do
  local quality=i
  group.args['quality'..i]={type='toggle',order=10+i,name=({[2]=text('Uncommon (green)','Zöld'),[3]=text('Rare (blue)','Kék'),[4]=text('Epic (purple)','Lila')})[i],
   get=function() return rule().qualities[quality] end,set=function(_,v) rule().qualities[quality]=v;changed() end}
 end
 local function listOption(order,en,hu,getList)
  return {type='input',order=order,width='full',multiline=3,name=text(en,hu),get=function() local out=A:Keys(getList());table.sort(out);return table.concat(out,' ') end,
   validate=function(_,v) local n=0;for key in v:gmatch('%S+') do if not key:match('^%d+[%d:%-]*$') or #key>120 then return text('Invalid item ID / key','Érvénytelen tárgy-ID / kulcs') end;n=n+1 end;return n<=500 or text('Maximum 500 entries','Legfeljebb 500 bejegyzés') end,
   set=function(_,v) local list=getList();for key in pairs(list) do list[key]=nil end;for key in v:gmatch('%S+') do list[key]=true end;changed() end}
 end
 group.args.always=listOption(15,'Explicitly allowed item IDs / variants','Kifejezetten engedett tárgy-ID-k / változatok',function() return rule().always end)
 args.never=listOption(8,'Never disenchant item IDs / variants','Soha ne bontsa: tárgy-ID-k / változatok',function() return cfg().never end)
 return {type='group',order=29,name=text('Disenchant','Bontás'),args=args}
end

