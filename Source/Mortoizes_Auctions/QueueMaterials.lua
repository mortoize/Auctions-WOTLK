local A=MortoizesAuctions
function A:QueueIncoming(key)
 local char=self.db.characters[self:Character()] or {}
 return self:ListIncoming(key)+((char.professionPending or {})[key] or 0)
end
function A:QueueStock(char)
 local stock=self:Copy(char.bags or {})
 for key,n in pairs(char.bank or {}) do stock[key]=(stock[key] or 0)+n end
 if char==self.db.characters[self:Character()] then
  local keys=self:Copy(char.professionPending or {})
  for key in pairs(char.listIncoming or {}) do keys[key]=true end
  for key in pairs(keys) do stock[key]=(stock[key] or 0)+self:QueueIncoming(key) end
 end
 return stock
end
-- Reserve stock once across the complete queue; explicit earlier outputs can supply later jobs.
function A:PlanQueueMaterials(queue,recipes,stock,expand,append)
 local free,required,producers,generated={},{},{},{}
 local visits=0
 for id,r in pairs(recipes) do
  local out=r.outputs and r.outputs[1]
  if type(id)=='number' and out and out[2]>0 then
   local key=r.profession..'/'..out[1];local old=producers[key]
   if not old or id<old.id then producers[key]=r end
  end
 end
 local function requireItem(id,name,count)
  local row=required[id]
  if not row then row={key=tostring(id),link='item:'..id,name=name,quantity=0,cap=0,scope='bags'};required[id]=row end
  row.quantity=row.quantity+count
 end
 local held={}
 local function plan(r,count,path,addSteps,depth)
  visits=visits+1
  if visits>20000 or depth>40 then return false end
  path[r.id]=true
  for _,v in ipairs(r.reagents or {}) do
   local id=v[1];local need=v[2]*count
   local take=math.min(free[id] or 0,need)
   free[id]=(free[id] or 0)-take;need=need-take
   local producer=expand and producers[r.profession..'/'..id]
   if producer and not path[producer.id] and need>0 then
    local key=tostring(id)
    if held[id]==nil then held[id]=(stock or {})[key] or 0 end
    local use=math.min(need,held[id]);held[id]=held[id]-use
    if use>0 then requireItem(id,v[3],use);need=need-use end
    if need>0 then
     local crafts=math.ceil(need/producer.outputs[1][2])
     if not plan(producer,crafts,path,addSteps,depth+1) then return false end
     free[id]=free[id]-need;need=0
    end
   end
   if need>0 then requireItem(id,v[3],need) end
  end
  path[r.id]=nil
  for _,out in ipairs(r.outputs or {}) do free[out[1]]=(free[out[1]] or 0)+out[2]*count end
  if addSteps then
   while count>0 do
    local batch=math.min(count,2000)
    generated[#generated+1]={id=r.id,count=batch};count=count-batch
    if #generated+#queue>500 then return false end
   end
  end
  return true
 end
 for _,entry in ipairs(queue) do
  local r=recipes[entry.id]
  if not r or not self:Integer(entry.count,1,2000) or not plan(r,entry.count,{},false,0) then return end
 end
 if append and not plan(recipes[append.id],append.count,{},true,0) then return end
 local entries={};for _,v in pairs(required) do entries[#entries+1]=v end
 table.sort(entries,function(a,b) return a.key<b.key end)
 return entries,generated
end
function A:QueueShoppingEntries(queue)
 local char=self.db.characters[self:Character()] or {}
 local entries=self:PlanQueueMaterials(queue,self:OwnRecipes(),self:QueueStock(char),self.db.settings.queueComponents~=false)
 if not entries or #entries>self.limits.listItems then return nil end
 for _,entry in ipairs(entries) do
  if entry.quantity>2000 then return nil end
  entry.scope='bank';entry.fromRecipeList=true;entry.queueDemand=true
 end
 return entries
end
function A:RefreshQueueShoppingList(list)
 if not list.queueSkill then return true end
 if list.importOwner~=self:Character() then return false end
 local char=self.db.characters[self:Character()] or {}
 local queue=(char.craftQueues or {})[list.queueSkill] or {}
 local entries=self:QueueShoppingEntries(queue)
 if not entries then return false end
 local old={};for _,row in ipairs(list) do old[row.key]=row end
 for i,entry in ipairs(entries) do
  local prior=old[entry.key]
  if prior then entry.scope=prior.scope;entry.cap=prior.cap end
  list[i]=entry
 end
 for i=#list,#entries+1,-1 do list[i]=nil end
 return true
end
function A:QueueMaximum(route,id)
 local available=self:AvailableCrafts(route,id)
 for _,entry in ipairs(self:CraftQueue(route)) do
  if entry.id==id then available=available-entry.count end
 end
 return math.max(0,available)
end
function A:QueueWorkshopRecipe(route,id,count,bulk)
 count=self:Integer(count,1,bulk and 1000000 or 2000)
 local r=self:RecipeByID(id)
 if not route or not count or type(id)~='number' or not r or r.profession~=(route.baseProfession or route.name) then return false end
 if self.db.settings.queueComponents==false and count<=2000 then return self:QueueCraft(route,id,count) end
 self:SnapshotBags(false)
 local q=self:CraftQueue(route)
 local _,added=self:PlanQueueMaterials(q,self:OwnRecipes(),self:QueueStock(self.db.characters[self:Character()]),self.db.settings.queueComponents~=false,{id=id,count=count})
 if not added then self:Notify(self:L('Queue limit reached or recipe unavailable.','A sor megtelt vagy hiányzik egy recept.'));return false end
 for _,entry in ipairs(added) do q[#q+1]=entry end
 self:QueueChanged();return true
end
