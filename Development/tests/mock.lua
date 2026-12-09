-- Behavioral WotLK 3.3.5 API fixture. No game installation is loaded or modified.
NOW=1800000000; CLOCK=10; MONEY=100000000; COMBAT=false; QUERIES={}; CALLS={}; FRAMES={}; HOOKS={}; INBOX={}; BAGS={}; LIST={}; OWNER={}; BIDDER={}
ERR_AUCTION_BID_PLACED='Bid accepted'; ERR_AUCTION_STARTED='Auction created'; ERR_AUCTION_REMOVED='Auction removed'
function time() return NOW end
function GetTime() return CLOCK end
function debugprofilestop() return os.clock()*1000 end
function date(fmt,t) return os.date(fmt,t) end
function GetRealmName() return 'WarmaneTest' end
function UnitClass() return 'Death Knight','DEATHKNIGHT' end
function UnitLevel() return 80 end
function UnitName() return 'Mortoize' end
function UnitFactionGroup() return 'Horde' end
function GetAuctionHouseDepositRate() return RATE or 0.05 end
function InCombatLockdown() return COMBAT end
function GetMoney() return MONEY end
function GetItemInfo(x)
 local id=tonumber(x) or tonumber(tostring(x):match('item:(%d+)'))
 if not id or id==999999 then return end
 if ITEMINFO and ITEMINFO[id]==false then return end
 if ITEMINFO and ITEMINFO[id] then local r=ITEMINFO[id]; return r.name or ('Item'..id),'|cffffffff|Hitem:'..id..':0:0:0:0:0:0:0:80|h[Item'..id..']|h|r',r.quality or 1,r.itemLevel or 80,r.requiredLevel or 1,r.class or 'Trade Goods',r.subclass or 'Other',r.maxStack or 20,r.slot or '',1,100 end
 return 'Item'..id,'|cffffffff|Hitem:'..id..':0:0:0:0:0:0:0:80|h[Item'..id..']|h|r',1,80,1,'Trade Goods','Other',20,'',1,100
end
function GetItemStats(x) local id=tonumber(tostring(x):match('item:(%d+)')); if ITEMSTATS and ITEMSTATS[id]==false then return nil end; return ITEMSTATS and ITEMSTATS[id] or {} end
function GetAuctionItemClasses() return 'Weapon','Armor','Container','Consumable','Glyph','Trade Goods','Projectile','Quiver','Recipe','Gem','Miscellaneous','Quest' end
function GetAuctionItemSubClasses(c) if c==1 then return 'One-Handed Axes','Two-Handed Axes','Bows','Guns','One-Handed Maces','Two-Handed Maces','Polearms','One-Handed Swords','Two-Handed Swords','Staves','Fist Weapons','Miscellaneous','Daggers','Thrown','Crossbows','Wands','Fishing Poles' elseif c==2 then return 'Miscellaneous','Cloth','Leather','Mail','Plate' elseif c==10 then return 'Red','Blue','Yellow','Purple','Green','Orange','Meta','Simple','Prismatic' end; return 'Other' end
function GetAuctionInvTypes(c,s) if c==2 then return 'INVTYPE_HEAD',true,'INVTYPE_NECK',false,'INVTYPE_SHOULDER',true,'INVTYPE_CHEST',true end end
INVTYPE_HEAD='Head'; INVTYPE_NECK='Neck'; INVTYPE_SHOULDER='Shoulder'; INVTYPE_CHEST='Chest'
function link(id) return select(2,GetItemInfo(id)) end
function offer(id,count,buyout,owner,bid) return {link=link(id),name='Item'..id,count=count,buyout=buyout,owner=owner or 'Trader',bid=bid or 0,minBid=100,increment=10} end
local function list(k) return k=='owner' and OWNER or k=='bidder' and BIDDER or LIST end
function GetAuctionItemLink(k,i) local r=list(k)[i]; return r and r.link end
function GetAuctionItemInfo(k,i) local r=list(k)[i]; if not r then return end; return r.name,1,r.count,r.quality or 1,true,r.level or 1,r.minBid,r.increment,r.buyout,r.bid,r.high,r.owner,r.saleStatus or 0 end
function GetAuctionItemTimeLeft() return 3 end
function GetNumAuctionItems(k) return #list(k),k=='list' and (TOTAL or #LIST) or #list(k) end
function IsShiftKeyDown() return SHIFT==true end
function IsModifiedClick(kind) return kind=='CHATLINK' and SHIFT==true end
function ChatEdit_GetActiveWindow() return ACTIVECHAT end
function ChatEdit_InsertLink(link) CALLS.chatLink=link; return ACTIVECHAT~=nil end
function HandleModifiedItemClick(link) if SHIFT then ChatEdit_InsertLink(link) end end
function CanSendAuctionQuery() return CANQUERY~=false,CANALL==true end
function QueryAuctionItems(...) QUERIES[#QUERIES+1]={...} end
function GetOwnerAuctionItems(p) CALLS.owner=p end
function GetBidderAuctionItems(p) CALLS.bidder=p end
function PlaceAuctionBid(k,i,p) CALLS.buy={k,i,p} end
function CancelAuction(i) CALLS.cancel=i end
function CanCancelAuction() return true end
function StartAuction(...) CALLS.post={...} end
function CancelSell() CALLS.stop=true end
function GetCursorInfo() return CURSOR end
function ClearCursor() CURSOR=nil end
function PickupContainerItem(b,s) CURSOR='item'; SELL=BAGS[b] and BAGS[b][s] end
function ClickAuctionSellItemButton() end
function GetAuctionSellItemInfo() if SELL then return 'Item'..SELL.id,1,SELL.count,1,true,100,100,20,SELL.count end end
function CalculateAuctionDeposit(d,n) return d*(n or 1)*100 end
function GetContainerNumSlots(b) return #(BAGS[b] or {}) end
function GetContainerItemLink(b,s) local r=BAGS[b] and BAGS[b][s]; return r and link(r.id) end
function GetContainerItemInfo(b,s) local r=BAGS[b] and BAGS[b][s]; if r then return 1,r.count,r.locked end end
function GetInboxNumItems() return #INBOX,#INBOX end
function GetInboxHeaderInfo(i) local r=INBOX[i]; return nil,nil,'Auction House',r.subject or 'Auction invoice',r.money or 0,0,29,r.count and 1 or nil end
function GetInboxInvoiceInfo(i) local r=INBOX[i]; return r.typ,'Item'..r.id,r.other or 'Trader',r.bid,r.buyout or r.bid,r.deposit or 0,r.fee or 0 end
function GetInboxItemLink(i,slot) local r=INBOX[i]; return slot==1 and r.count and link(r.id) or nil end
function GetInboxItem(i,slot) local r=INBOX[i]; if slot==1 and r.count then return 'Item'..r.id,1,r.count,1,true end end
function hooksecurefunc(target,name,fn)
 local owner
 if type(target)=='table' then owner=target else fn=name;name=target;owner=_G end
 local original=owner[name] or function() end
 owner[name]=function(...) local out={original(...)}; fn(...); return unpack(out) end
 HOOKS[name]=true
end
function UpdateAddOnMemoryUsage() end
function GetAddOnMemoryUsage() return 42 end
function IsAddOnLoaded() return true end
SlashCmdList={}; UISpecialFrames={}
local Frame={}
MOCK_FRAME=Frame
local function nop() end
Frame.SetFontObject=nop; Frame.SetTextInsets=nop; Frame.SetAltArrowKeyMode=nop
Frame.SetOrientation=nop; Frame.SetValueStep=nop; Frame.SetThumbTexture=nop
function Frame:SetHighlightTexture(texture,blend) self.highlightTexture=texture;self.highlightBlend=blend end
function Frame:RegisterForClicks(...) self.clickButtons={...} end
function IsControlKeyDown() return CTRL==true end
function IsAltKeyDown() return ALT==true end
function Frame:ClearLines() self.bagItem=nil end
function Frame:SetBagItem(bag,slot) self.bagItem=BAGS[bag] and BAGS[bag][slot] end
function Frame:NumLines() return self.bagItem and 2 or 0 end
ITEM_SOULBOUND='Soulbound'; ITEM_BIND_ON_PICKUP='Binds when picked up'
MortoizesAuctionsBindingTipTextLeft2={GetText=function() local r=MortoizesAuctions.bindingTip.bagItem; return r and r.bound and ITEM_SOULBOUND or '' end}
for _,k in ipairs({'SetFrameStrata','EnableMouse','EnableMouseWheel','SetTemplate','SetMovable','SetClampedToScreen','RegisterForDrag','StartMoving','StopMovingOrSizing','SetAllPoints','SetTexture','SetJustifyH','SetJustifyV','SetAutoFocus','SetMaxLetters','SetNumeric','ClearFocus','SetOwner','SetHyperlink','AddLine','AddDoubleLine','RegisterEvent','UnregisterEvent','SetNormalTexture','SetBackdropColor','SetTextColor','SetStatusBarTexture','SetStatusBarColor','SetMinMaxValues','HighlightText'}) do Frame[k]=nop end
function Frame:SetSize(w,h) self.width=w; self.height=h end
function Frame:FontTemplate(font,size) self.themeFont=true;self.fontSize=size end
function Frame:GetName() return self.name end
function Frame:GetScale() return self.scale or 1 end
function Frame:GetAlpha() return self.alpha or 1 end
function Frame:IsMouseEnabled() return self.mouseEnabled end
function Frame:SetTexCoord(...) self.texCoord={...} end
function Frame:SetVertexColor(r,g,b,a) self.vertexColor={r,g,b,a} end
function Frame:SetTemplate(v) self.templateStyle=v end
function Frame:SetBackdropColor(r,g,b,a) self.color={r,g,b,a} end
function Frame:SetWordWrap(v) self.wordWrap=v end
function Frame:SetStatusBarColor(r,g,b) self.barColor={r,g,b} end
function Frame:SetValue(v)
 if STRICT_SCROLL and self.kind=='Slider' then
  v=math.max(self.sliderMin or 0,math.min(self.sliderMax or 100,v))
  local previous=self.value;self.value=v
  if previous~=v and self.scripts.OnValueChanged then self.scripts.OnValueChanged(self,v) end
 else self.value=v end
end
function Frame:SetMinMaxValues(lo,hi)
 self.sliderMin,self.sliderMax=lo,hi
 if STRICT_SCROLL and self.kind=='Slider' and self.value~=nil then self:SetValue(self.value) end
end
function Frame:SetFocus() self.focus=true end
function Frame:EnableKeyboard(v) self.keyboardEnabled=v end
function Frame:EnableMouse(v) self.mouseEnabled=v end
function Frame:SetMovable(v) self.movable=v end
function Frame:RegisterForDrag(...) self.dragButtons={...} end
function Frame:Enable() self.disabled=false end
function Frame:SetAlpha(value) self.alpha=value end
function Frame:SetTextColor(...) self.textColor={...} end
function Frame:Disable() self.disabled=true end
function Frame:SetWidth(w) self.width=w end
function Frame:SetHeight(h) self.height=h end
function Frame:GetWidth() return self.width or 100 end
function Frame:GetHeight() return self.height or 100 end
function Frame:SetScale(v) self.scale=v end
function Frame:SetParent(p) self.parent=p end
function Frame:GetParent() return self.parent end
function Frame:GetFrameStrata() return self.strata or 'MEDIUM' end
function Frame:SetFrameStrata(v) self.strata=v end
function Frame:SetFrameLevel(n) self.level=n end
function Frame:GetFrameLevel() return self.level or 1 end
function Frame:SetAttribute(k,v) self.attributes=self.attributes or {}; self.attributes[k]=v end
function Frame:StripTextures() self.texturesStripped=true end
function Frame:GetChildren() local t={}; for _,f in ipairs(FRAMES) do if f.parent==self and f.kind~='Texture' and f.kind~='FontString' then t[#t+1]=f end end; return unpack(t) end
function Frame:GetRegions() local t={}; for _,f in ipairs(FRAMES) do if f.parent==self and (f.kind=='Texture' or f.kind=='FontString') then t[#t+1]=f end end; return unpack(t) end
function Frame:SetPoint(...) self.point={...}; self.points=self.points or {}; self.points[#self.points+1]=self.point end
function Frame:SetAllPoints(f) self:ClearAllPoints(); self:SetPoint('TOPLEFT',f or self.parent,'TOPLEFT',0,0); self:SetPoint('BOTTOMRIGHT',f or self.parent,'BOTTOMRIGHT',0,0) end
function Frame:GetPoint(i) return unpack(i and self.points and self.points[i] or self.point or {'CENTER',UIParent,'CENTER',0,0}) end
function Frame:GetNumPoints() return #(self.points or {}) end
function Frame:ClearAllPoints() self.point=nil; self.points={} end
function Frame:SetJustifyH(v) self.justifyH=v end
function Frame:SetFontString(f) self.fontString=f end
function Frame:SetText(t) self.text=tostring(t); if self.fontString then self.fontString:SetText(t) end; if self.scripts.OnTextChanged then self.scripts.OnTextChanged(self,false) end end
function Frame:SetHyperlink(v) self.hyperlink=v end
function Frame:GetText() return self.text or '' end
function Frame:SetChecked(x) self.checked=x end
function Frame:GetChecked() return self.checked end
function Frame:RegisterEvent(event) self.registered=self.registered or {};self.registered[event]=true end
function Frame:UnregisterEvent(event) if self.registered then self.registered[event]=nil end end
function Frame:SetScript(k,f) self.scripts[k]=f end
function Frame:GetScript(k) return self.scripts[k] end
function Frame:HookScript(k,f) local prev=self.scripts[k]; self.scripts[k]=function(...) if prev then prev(...) end; f(...) end end
function Frame:Show() local was=self.shown; self.shown=true; if not was and self.scripts.OnShow then self.scripts.OnShow(self) end end
function Frame:Hide() local was=self.shown; self.shown=false; if was and self.scripts.OnHide then self.scripts.OnHide(self) end end
function Frame:IsShown() return self.shown end
function Frame:CreateFontString() return CreateFrame('FontString',nil,self) end
function Frame:CreateTexture() return CreateFrame('Texture',nil,self) end
function Frame:SetScrollChild(f) self.child=f end
function Frame:SetVerticalScroll(x) self.scroll=x end
function Frame:GetVerticalScroll() return self.scroll or 0 end
function Frame:GetItem() return 'Item1',link(1) end
function CreateFrame(kind,name,parent,template) local f=setmetatable({kind=kind,name=name,parent=parent,template=template,scripts={},shown=true,level=parent and parent:GetFrameLevel()+1 or 1},{__index=function(_,key) if STRICT_SCROLL and key=='SetVerticalScroll' and kind~='ScrollFrame' then return nil end; if kind=='EditBox' and (key=='Enable' or key=='Disable') then return nil end; return Frame[key] end}); if STRICT_SCROLL and template=='UIPanelScrollBarTemplate' then f.scripts.OnValueChanged=function(slider,v) slider:GetParent():SetVerticalScroll(v) end end; FRAMES[#FRAMES+1]=f; if name then _G[name]=f end; return f end
UIParent=CreateFrame('Frame'); UIParent:SetSize(1920,1080); GameTooltip=CreateFrame('Tooltip')
local Skins={HandleCloseButton=function(_,b) b.closeSkin=true end,HandleButton=nop,HandleEditBox=nop,HandleCheckBox=nop}
local E={Options={args={}},Media={Textures={ArrowUp='arrow'}},media={backdropcolor={.11,.12,.13},rgbvaluecolor={.2,.63,.9},bordercolor={.15,.16,.17},blankTex='blank',normTex='statusbar'}}
function E:NewModule() return {} end
function E:GetModule() return Skins end
function E:RegisterModule(name,fn) INIT=fn end
function E:Print(s) LASTMESSAGE=s end
function E:ToggleOptionsUI() CALLS.options=true end
ElvUI={E}
function LibStub(name) if name=='LibElvUIPlugin-1.0' then return {RegisterPlugin=function(_,name,fn) PLUGIN=fn end} end end
function drain()
 local n=0
 while next(MortoizesAuctions.jobs) do
  n=n+1; assert(n<100000,'scheduler did not converge')
  MortoizesAuctions:Tick(0.01); CLOCK=CLOCK+0.01
 end
 for _,r in ipairs(MortoizesAuctions.debugLog) do assert(r[2]~='job-error',r[3]) end
 return n
end
function advance(dt) CLOCK=CLOCK+dt; NOW=NOW+math.floor(dt) end
function readyPage()
 local a=MortoizesAuctions
 a:ScanTick(); a:Event('AUCTION_ITEM_LIST_UPDATE'); advance(0.3); a:ScanTick(); advance(0.2); a:ScanTick()
end
UIPanelWindows={AuctionFrame={width=840}}
AuctionFrame=CreateFrame('Frame','AuctionFrame',UIParent); AuctionFrame:Hide()
AuctionFrameBrowse=CreateFrame('Frame','AuctionFrameBrowse',AuctionFrame)
AuctionFrameAuctions=CreateFrame('Frame','AuctionFrameAuctions',AuctionFrame)
AuctionFrameTab1=CreateFrame('Button','AuctionFrameTab1',AuctionFrame)
AuctionFrame.backdrop=CreateFrame('Frame',nil,AuctionFrame)
AuctionFrame.art=AuctionFrame:CreateTexture()
function HideUIPanel(f) f:Hide() end
function SetAuctionsTabShowing(v) CALLS.sellTab=v end
function CloseAuctionHouse() CALLS.closed=(CALLS.closed or 0)+1 end
AuctionFrame:SetScript('OnShow',function() AuctionFrameBrowse:Show(); SetAuctionsTabShowing(false) end)
AuctionFrame:SetScript('OnHide',function() SetAuctionsTabShowing(false); CloseAuctionHouse() end)

function Frame:SetBackdropBorderColor(...) self.borderColor={...} end
