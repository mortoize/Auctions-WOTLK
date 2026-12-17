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
local reader={topic='start',query=''}
local helpCache={}
local function language() return reader.language or A.db.settings.language end
local function translate(en,hu) return language()=='huHU' and hu or en end
local function pagesFor(lang)
 if not helpCache[lang] then helpCache[lang]=A:HelpSections(lang) end
 return helpCache[lang]
end
local function pages() return pagesFor(language()) end
local function matches(page)
 return reader.query=='' or (page.title..'\n'..page.body):lower():find(reader.query:lower(),1,true)~=nil
end
local function pageByID(id)
 for _,page in ipairs(pages()) do if page.id==id then return page end end
end
function A:HelpTopic()
 local current=pageByID(reader.topic)
 if current and matches(current) then return current.id end
 for _,page in ipairs(pages()) do if matches(page) then return page.id end end
 return 'noResults'
end
local function selectTopic()
 local dialog=E.Libs and E.Libs.AceConfigDialog
 if dialog and dialog.SelectGroup then MortoizeSelectGroup(dialog, 'ElvUI','mortoizesAuctions','help',A:HelpTopic()) end
 local registry=E.Libs and E.Libs.AceConfigRegistry
 if registry and registry.NotifyChange then registry:NotifyChange('ElvUI') end
end
function A:OpenHelp(topic)
 if topic then reader.topic=topic;reader.query='' end
 if InCombatLockdown and InCombatLockdown() then self.pendingHelp=true;return false end
 self.pendingHelp=nil
 local dialog=E.Libs and E.Libs.AceConfigDialog
 if not (dialog and dialog.OpenFrames and dialog.OpenFrames.ElvUI) and E.MortoizeOpenOptions then E:MortoizeOpenOptions() end
 self:InsertOptions();selectTopic();return true
end
local events=CreateFrame('Frame');events:RegisterEvent('PLAYER_REGEN_ENABLED')
events:SetScript('OnEvent',function() if A.pendingHelp then A:OpenHelp() end end)
function A:BuildHelpOptions()
 local groups={}
 local function chapter(id,order)
  local function current() return pageByID(id) end
  local args={
   language={type='select',order=1,width='normal',name=function() return translate('Language','Nyelv') end,
    values={huHU='Magyar',enUS='English'},sorting={'huHU','enUS'},get=language,
    set=function(_,v) reader.language=v;selectTopic() end},
   search={type='input',order=2,width='double',name=function() return translate('Search help','Keresés a súgóban') end,
    get=function() return reader.query end,set=function(_,v) reader.query=tostring(v or ''):sub(1,200);selectTopic() end},
   title={type='header',order=3,name=function()
    reader.topic=id;local page=current()
    return A:ColorText('gold',page and page.title or translate('No matching chapter','Nincs megfelelő fejezet'))
   end},
  }
  local maximum=0
  for _,lang in ipairs({'huHU','enUS'}) do
   for _,page in ipairs(pagesFor(lang)) do if page.id==id then
    local count=0;for text in (page.body..'\n\n'):gmatch('(.-)\n%s*\n') do if text:match('%S') then count=count+1 end end
    maximum=math.max(maximum,count)
   end end
  end
  for index=1,maximum do
   local paragraph=index
   args['paragraph'..index]={type='description',order=3+index,width='full',fontSize='medium',name=function()
    local page=current();local count=0
    for text in ((page and page.body or '')..'\n\n'):gmatch('(.-)\n%s*\n') do if text:match('%S') then
     count=count+1;if count==paragraph then return text end
    end end
    return ''
   end}
  end
  return {type='group',order=order,name=function() local page=current();return page and page.title or translate('No results','Nincs találat') end,
   hidden=function() local page=current();return page and not matches(page) or not page and A:HelpTopic()~='noResults' end,args=args}
 end
 for i,page in ipairs(pages()) do groups[page.id]=chapter(page.id,i) end
 groups.noResults=chapter('noResults',999)
 -- Native AceConfig merges tree levels. Selecting the Help parent does not
 -- automatically select its first chapter, so the parent needs reader content.
 for key,option in pairs(chapter('start',0).args) do groups['reader_'..key]=option end
 return {type='group',order=30,childGroups='tree',name=function() return translate('Help','Súgó') end,args=groups}
end

