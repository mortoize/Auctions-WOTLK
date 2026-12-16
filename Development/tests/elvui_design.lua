local A=MortoizesAuctions;local E=ElvUI[1];local checks=0
local function check(v,label) assert(v,label);checks=checks+1 end
local opened,selected=0
E.Libs.AceConfigDialog={OpenFrames={},SelectGroup=function(_,...) selected={...} end}
function E:MortoizeOpenOptions() opened=opened+1;self.Libs.AceConfigDialog.OpenFrames.ElvUI={} end
A:InsertOptions();TEST_REGISTRY:ValidateOptionsTable(E.Options.args.mortoizesAuctions,'Auctions')
local help=E.Options.args.mortoizesAuctions.args.help
check(help.childGroups=='tree' and not help.args.topic,'chapter tree uses native EC groups')
check(A:OpenHelp('disenchant') and selected[4]=='disenchant' and opened==1,'help opens offline on requested chapter')
A:OpenHelp();check(opened==1,'repeated help does not toggle EC closed')
for _,language in ipairs({'huHU','enUS'}) do
 help.args.start.args.language.set(nil,language)
 for i,page in ipairs(A:HelpSections(language)) do
  local chapter=help.args[page.id];local args=chapter.args
  check(chapter.order==i and chapter.name()==page.title,'chapter translation and order')
  check(args.language and args.search and args.title and not args.topic,'reader controls stay with content')
  args.title.name();local paragraphs={}
  for j=1,50 do local p=args['paragraph'..j];if p then paragraphs[#paragraphs+1]=p.name() end end
  check(page.body:gsub('%s+','')==table.concat(paragraphs):gsub('%s+',''),'paragraphs retain complete help body: '..page.id)
 end
 help.args.disenchant.args.title.name();help.args.disenchant.args.search.set(nil,'Disenchant')
 check(not help.args.disenchant.hidden() and A:HelpTopic()=='disenchant','search includes body and retains matching chapter')
 help.args.disenchant.args.search.set(nil,'____no_help____')
 check(A:HelpTopic()=='noResults' and not help.args.noResults.hidden() and selected[4]=='noResults','empty search selects its own page')
 help.args.noResults.args.search.set(nil,'')
 check(help.args.noResults.hidden(),'clearing search restores chapters')
end
COMBAT=true;local before=opened
check(not A:OpenHelp('disenchant') and A.pendingHelp and opened==before,'combat defers native EC open')
COMBAT=false
for _,f in ipairs(FRAMES) do if f.registered and f.registered.PLAYER_REGEN_ENABLED and f.scripts.OnEvent then f.scripts.OnEvent(f,'PLAYER_REGEN_ENABLED') end end
check(not A.pendingHelp and selected[4]=='disenchant','combat exit preserves requested help chapter')
local dialog=E.Libs.AceConfigDialog;E.Libs.AceConfigDialog=nil
function E:MortoizeOpenOptions() opened=opened+1;self.Libs.AceConfigDialog=dialog end
check(A:OpenHelp('start'),'load-on-demand EC opens the reader')
local f=CreateFrame('Frame',nil,UIParent);A:UIFrame(f)
local b=A:CreateButton(f,'Test',8,-8,160,function() end)
check(f.template=='Default' and f.color[1]==E.media.backdropcolor[1],'frame uses actual fork template and profile colors')
check(b.isSkinned and b.fontString.nativeFont[1]=='Profile A' and E.texts[b.fontString],'button uses actual fork skin and font registry')
b.scripts.OnEnter(b);check(b.borderColor[1]==E.media.rgbvaluecolor[1],'native hover accent')
b.scripts.OnLeave(b);check(b.borderColor[1]==E.media.bordercolor[1],'native hover restores border')
check(b.fontString.justifyH=='CENTER' and b.fontString.wordWrap==false,'caption remains centered and single-line')
local label=f:CreateFontString();A:UIFont(label,14,'gold')
E.db.general.font='Profile B';E.db.general.fontSize=13;E.db.general.fontStyle='NONE';E:UpdateFontTemplates()
check(label.nativeFont[1]=='Profile B' and label.nativeFont[2]==16 and label.nativeFont[3]=='NONE','existing fonts follow profile updates')
check(label.textColor[1]==215/255 and label.textColor[3]==109/255,'brand gold survives font refresh')
b:Disable();check(b.alpha==.4,'disabled action visibly dimmed');b:Enable()
check(b.fontString.textColor[1]==E.media.textcolor[1],'enabled caption restores profile text color')
local edit=A.BrowseWidgets.edit(f,'Value',8,-45,150,'')
check(edit.backdrop and edit.backdrop.template=='Default','editbox uses actual fork skin')
-- The new entry sits in the existing profession presenter and leaves queue tools intact.
NATIVE_LEARNED={'Tailoring','Enchanting'}
NATIVE_RECIPES.Enchanting={{name='Enchantments',header=true},{id=7418,name='Minor Health',min=1,max=1,reagents={{10940,'Strange Dust',1}}}}
NATIVE_PROFESSION='Enchanting';A:CaptureKnownRecipes();A:ShowRecipePicker()
local picker=A.recipePicker
check(picker.profession.value=='Enchanting' and picker.disenchant:IsShown(),'enchanting presenter includes disenchant entry')
check(A.workshop and A.workshop.run and A.workshop.export and picker.import,'craft and shopping actions preserved')
check(picker.title.nativeFont[1]=='Profile B' and picker.title.textColor[1]==215/255,'profession presenter shares font and title role')
A:RegisterWorkshopExtension('design',{label='Design action',action=function() end});A:RenderRecipePicker()
check(not picker.disenchant:IsShown() and picker.actions:IsShown(),'extension action menu shares the footer without overlap')
local hasDE=false;for _,entry in ipairs(picker.actions:Entries()) do if entry[1]=='disenchant' then hasDE=true end end
check(hasDE,'extension menu retains disenchant entry')
NATIVE_PROFESSION='Tailoring';A:CaptureKnownRecipes();A:ShowRecipePicker()
check(picker==A.recipePicker and not picker.disenchant:IsShown(),'profession switch reuses presenter and hides unrelated action')
return checks
