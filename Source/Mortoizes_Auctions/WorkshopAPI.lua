local A=MortoizesAuctions
local extensions,order={},{}
-- Register during ADDON_LOADED or later. IDs are stable across replacement registrations.
function A:RegisterWorkshopExtension(id,extension)
 if type(id)~='string' or not id:match('^[%w_.-]+$') or type(extension)~='table' or type(extension.label)~='string' then return false end
 if not extensions[id] then order[#order+1]=id;table.sort(order) end
 extensions[id]=extension
 local f=self.recipePicker
 if f and f.ready then f.sort:SetValue(f.sort.value);f.sortedRows=nil;self:RenderRecipePicker() end
 return true
end
function A:WorkshopExtensions()
 return ipairs(order)
end
function A:WorkshopExtension(id) return extensions[id] end
function A:CallWorkshopExtension(id,field,...)
 local callback=extensions[id] and extensions[id][field]
 if type(callback)=='function' then
  local ok,value=pcall(callback,...)
  if ok then return value end
 end
end
function A:WorkshopExtraText(field,...)
 local parts={}
 for _,id in ipairs(order) do
  local result=self:CallWorkshopExtension(id,field,...)
  if type(result)=='string' and result~='' then parts[#parts+1]=result end
 end
 return table.concat(parts,' ')
end
function A:WorkshopRowCallback(field,...)
 for _,id in ipairs(order) do self:CallWorkshopExtension(id,field,...) end
end
function A:WorkshopCharacters()
 local realm=GetRealmName()..'/';local names={}
 for owner in pairs(self.db.nativeRecipes or {}) do if owner:sub(1,#realm)==realm then names[#names+1]=owner end end
 table.sort(names);return names
end
function A:WorkshopCharacterRecipes(owner,profession)
 local native=(self.db.nativeRecipes or {})[owner]
 local rows={};if not native or owner:match('^(.-)/')~=GetRealmName() then return rows end
 for _,r in pairs(native.recipes) do
  if not profession or r.profession==profession then rows[#rows+1]=self:Copy(r) end
 end
 table.sort(rows,function(a,b) if a.name~=b.name then return a.name<b.name end;return tostring(a.id)<tostring(b.id) end)
 return rows
end
function A:WorkshopCharacterProfessions(owner)
 local found={}
 for _,r in ipairs(self:WorkshopCharacterRecipes(owner)) do found[r.profession]=true end
 return self:SortedKeys(found)
end
function A:WorkshopCrafters(key)
 self:IndexWorkshopCrafters()
 return self:SortedKeys(self.crafterIndex[tonumber(key)])
end
