local A=MortoizesAuctions;local E=ElvUI[1];local checks=0
local function check(v,why) assert(v,why);checks=checks+1 end
E.Libs={AceConfigRegistry=HELP_REGISTRY,AceConfigDialog=HELP_DIALOG}
E.Options.type='group';E.Options.name='ElvUI'
A:InsertOptions();HELP_REGISTRY:RegisterOptionsTable('ElvUI',E.Options)
local frame=HELP_GUI:Create('Frame');HELP_DIALOG.OpenFrames.ElvUI=frame
local function read(path)
 HELP_LABELS={};local group=HELP_GUI:Create('SimpleGroup')
 HELP_DIALOG:FeedGroup('ElvUI',E.Options,group,frame,path)
 local text={};for _,label in ipairs(HELP_LABELS) do if label.kind=='Label' and type(label.text)=='string' then text[#text+1]=label.text end end
 return table.concat(text,'\n')
end
local parent=read({'mortoizesAuctions','help'})
check(#parent>500,'Selecting the Help tree parent must display a complete starting page')
for _,language in ipairs({'huHU','enUS'}) do
 local help=E.Options.args.mortoizesAuctions.args.help
 help.args.start.args.language.set(nil,language)
 for _,page in ipairs(A:HelpSections(language)) do
  local text=read({'mortoizesAuctions','help',page.id})
  check(#text>500,'Native dialog renders an empty chapter: '..page.id)
 end
end
local cfg=A:DEConfig();cfg.rules={}
local rules=read({'mortoizesAuctions','disenchant'})
check(#rules>100,'Native EC rule page stays readable after deleting the last rule')
for _,language in ipairs({'enUS','huHU'}) do
 MortoizeLocale_Mortoizes_Auctions=language;A:InsertOptions()
 check(#read({'mortoizesAuctions','layout'})>250,'Native EC layout page renders gesture and attachment guidance')
end
return checks
