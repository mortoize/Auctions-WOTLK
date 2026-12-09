-- Original 3.3.5a locale and EC adapter. No collector locale mutation.
local ADDON,NS=...
local L=_G["Mortoizes_Auctions_DocumentationLocale"]
local A=MortoizesAuctions
if not A then return end
L.legacySelection=function()return MortoizesAuctionsDB and MortoizesAuctionsDB.settings and MortoizesAuctionsDB.settings.language end
L.rootKey="mortoizesAuctions";L.helpKey="help"
L.standalone=false
L.title="|cff76b8e7Mortoize's|r |cffd7b56dAuctions|r"
A.DocumentationLocale=L
local function text(en,hu,language)return L:Text(en,hu,language)end
local function branch()return L:Language()=="huHU"and"hu"or"en"end
local function open(first,second)return L:OpenHelp(first==A and second or first)end
A.L=function(_,en,hu)return text(en,hu)end
L.canChange=function()return not(A.scan or A.trade or A.jobs and A.jobs.commit)end
L.changed=function()if ReloadUI then ReloadUI()end end
A.SetLanguage=function(_,value)
 if not L.canChange()then return false end
 if L:SetSelection(value)then return true end
 return false
end
A.OpenHelp=open
local function wrap(object,name)
 local old=object and object[name]
 if type(old)~="function"then return end
 object[name]=function(...)
  local function pack(...)return{n=select("#",...),...}end
  local result=pack(old(...));L:InstallOptions();return unpack(result,1,result.n)
 end
end
for _,name in ipairs({"InstallOptions","BuildOptions","InsertOptions","RebuildOptions","RegisterOptions"})do wrap(A,name)end
L:Start()
