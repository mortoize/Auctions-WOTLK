-- Frozen own PerformanceS38 sorter and its exact local dependencies.
local A=MortoizesAuctions
local W=A.BrowseWidgets
local defaults={showVendorSupplies=true,showBankSupplies=false,showAHSupplies=false,vendorAutobuy=false,
 followReagents=true,queueComponents=true,workshopTooltips=true,showCraftCounts=false,showBankAltCounts=false,showRequiredLevel=false,showDifficultyText=false,
 showRecipeNotes=true,showRecipeCrafters=true,showRecipeStock=true,showRecipeTooltip=true,workshopScale=100,workshopOpacity=100}
for k,v in pairs(defaults) do A.defaults[k]=v end
local difficulty={trivial=0,easy=1,medium=2,optimal=3}
local function output(recipe)
 local item=recipe and recipe.outputs and recipe.outputs[1]
 return item and item[1]
end
function A:SortWorkshopRows(rows,mode,reverse)
 local values={};local missing=false
 for _,row in ipairs(rows) do
  local r=row.recipe
  if mode:sub(1,4)=='ext/' then
   local value=self:CallWorkshopExtension(mode:sub(5),'sortKey',r)
   if type(value)=='string' or (type(value)=='number' and value==value) then values[row]=value end
  elseif mode=='name' then values[row]=row.name:lower()
  elseif mode=='difficulty' then values[row]=difficulty[r.difficulty]
  elseif mode=='native' then values[row]=r.nativeIndex
  elseif mode=='required' or mode=='quality' then
   local id=output(r)
   if id and GetItemInfo then
    local _,_,quality,_,required=GetItemInfo(id)
    if mode=='required' then values[row]=required else values[row]=quality end
    if quality==nil then missing=true end
   end
  else values[row]=row.itemLevel end
 end
 table.sort(rows,function(a,b)
  local x,y=values[a],values[b]
  if x~=y then
   if x==nil then return false elseif y==nil then return true end
   if type(x)~=type(y) then return type(x)<type(y) end
   if reverse then return x>y end
   return x<y
  end
  if a.name~=b.name then return a.name<b.name end
  return tostring(a.index)<tostring(b.index)
 end)
 return missing
end
