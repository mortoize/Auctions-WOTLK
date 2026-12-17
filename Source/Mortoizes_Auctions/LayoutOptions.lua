-- Route only this addon's ElvUI pages through the optional owned adapter.
local function MortoizeSelectGroup(dialog, app, ...)
 local engine = ElvUI and ElvUI[1]
 if app == 'ElvUI' and engine and engine.Mortoize and type(engine.Mortoize.SelectOptionsPath) == 'function' and type(engine.MortoizeOpenOptions) == 'function' then
  return engine:MortoizeOpenOptions({...})
 end
 return dialog:SelectGroup(app, ...)
end
-- End owned options route adapter.
local A=MortoizesAuctions
local E=ElvUI[1]
function A:OpenAuctionsOptions(page)
 if InCombatLockdown() then return end
 local dialog=E.Libs and E.Libs.AceConfigDialog
 if not (dialog and dialog.OpenFrames and dialog.OpenFrames.ElvUI) and E.MortoizeOpenOptions then E:MortoizeOpenOptions() end
 dialog=E.Libs and E.Libs.AceConfigDialog
 if dialog and dialog.SelectGroup then MortoizeSelectGroup(dialog, 'ElvUI','mortoizesAuctions',page or 'layout') end
end
function A:BuildLayoutOptions()
 local args={
  intro={type='description',order=0,width='full',name=self:L('One launcher: Left recipes; Right guide; Middle or Shift+Left Disenchant; Ctrl+Left help; Alt+Left these options. Multiple modifiers do nothing. ElvUI profiles store positions. Carbonite owns a collected button’s position.','Egy gyorsgomb: bal receptek; jobb útmutató; középső vagy Shift+bal Disenchant; Ctrl+bal súgó; Alt+bal ezek a beállítások. Több módosítóbillentyű együtt nem indít műveletet. A pozíciókat az ElvUI profilja tárolja. Begyűjtött gombnál a Carbonite kezeli az elhelyezést.')},
  launcherEnabled={type='toggle',order=1,width='full',name=self:L('Show shared minimap launcher','Közös minimapgyorsgomb mutatása'),get=function() return A.db.settings.launcherEnabled~=false end,set=function(_,v) A.db.settings.launcherEnabled=v;A:SyncLauncherPosition() end},
  companionAuto={type='toggle',order=2,width='full',name=self:L('Attach tools beside the auction house','Eszközök csatolása az aukciós ház mellé'),get=function() return A.db.settings.companionAuto~=false end,set=function(_,v)
   A:SetCompanionAuto(v)
  end},
  note={type='description',order=3,width='full',name=self:L('One attached tool at a time. Right side first, then left; on a narrow screen it floats in front without shrinking text. The chain button attaches or detaches; right-click it to move with ElvUI. Closing an AH-opened companion closes its presentation; a launcher-opened or detached tool remains independent.','Egyszerre egy csatolt eszköz. Elsőként jobbra, majd balra kerül; keskeny képernyőn előtérben lebeg, betűkicsinyítés nélkül. A láncgomb csatol vagy leválaszt; jobb kattintására ElvUI mozgató nyílik. Az AH-ból nyitott kísérő az AH-val bezárul; a gyorsgombból nyitott vagy leválasztott eszköz önálló marad.')},
 }
 local labels={{'auction','Auction house','Aukciós ház'},{'launcher','Shared launcher','Közös gyorsgomb'},{'recipes','Recipe browser','Receptböngésző'},{'guide','Profession guide','Szakmaútmutató'},{'disenchant','Disenchant','Disenchant'}}
 for i,row in ipairs(labels) do
  local key=row[1]
  local group={type='group',inline=true,order=10+i,name=self:L(row[2],row[3]),args={}}
  local function unavailable() return InCombatLockdown() or (key=='launcher' and A:LauncherDocked()) end
  group.args.move={type='execute',order=1,name=self:L('Move','Mozgatás'),disabled=unavailable,func=function()
   if key~='auction' and key~='launcher' then A:OpenTool(key,'launcher');A:DetachTool(key,true) else A:MovePosition(key) end
  end}
  group.args.center={type='execute',order=2,name=self:L('Center','Középre'),disabled=unavailable,func=function()
   if key~='auction' and key~='launcher' then A:OpenTool(key,'launcher');A:DetachTool(key) end
   A:CenterPosition(key)
  end}
  group.args.reset={type='execute',order=3,name=self:L('Reset position','Pozíció visszaállítása'),disabled=unavailable,func=function()
   if key~='auction' and key~='launcher' then A:OpenTool(key,'launcher');A:DetachTool(key) end
   A:ResetPosition(key)
  end}
  if key~='auction' and key~='launcher' then group.args.attach={type='execute',order=4,name=self:L('Attach','Csatolás'),disabled=unavailable,func=function() A:SetToolAttached(key,true) end} end
  args[key]=group
 end
 return {type='group',order=27,name=self:L('Launcher and windows','Gyorsgomb és ablakok'),args=args}
end
