"""Actual storage/stock/price consumer, with existing and fresh profiles."""
import unittest
from lupa.lua51 import LuaRuntime as Lua51
from lupa.luajit21 import LuaRuntime as LuaJIT
import run_tests
class TooltipDetail(unittest.TestCase):
 def test_modes_keep_stock_sources_preferences_and_unknown_prices(self):
  original=run_tests.LuaRuntime
  try:
   for engine in [Lua51,LuaJIT]:
    run_tests.LuaRuntime=engine;v,_=run_tests.runtime()
    v.execute(r'''
     local A=MortoizesAuctions;INIT();drain()
     assert(A.db.settings.itemTooltipDetail=='compact')
     A.db.characters={[GetRealmName()..'/Mortoize']={bags={['100']=2},bank={['100']=3},bagsAt=100,bankAt=200},[GetRealmName()..'/Alt']={bags={['100']=4},bank={['100']=5},bagsAt=300,bankAt=400}}
     A.workshopStockCache=nil;A.db.settings.showRecipeStock=true
     local stock=A:WorkshopStock('100');local before=stock.all
     local text=A:WorkshopItemText('100',true)
     assert(text:find('6 /',1,true)and text:find('8',1,true))
     assert(not text:find('Mortoize •',1,true)and text:find('Műhely',1,true))
     A.db.settings.itemTooltipDetail='verbose';local detailed=A:WorkshopItemText('100',true)
     assert(detailed:find('Alt •',1,true)and detailed:find('Mortoize •',1,true))
     assert(A:WorkshopStock('100').all==before)
     A.db.settings.itemTooltipDetail='compact';A.db.settings.showRecipeStock=false
     assert(A:WorkshopItemText('100',true)=='')
     assert(A:WorkshopItemText('100',false):find('Alt •',1,true)) -- native detail view remains complete
     local first,second=A:CraftCostText({missing=2,total=0})
     assert(first:find('2',1,true)and second:find('ismeretlen',1,true))
     assert(not second:find('0g',1,true))
     MortoizesAuctionsDB={schema=1,settings={tooltip=false,workshopTooltips=false,showRecipeStock=false},characters={kept={name='Saved'}}}
     A:InitStorage();assert(A.db.settings.itemTooltipDetail=='verbose')
     assert(not A.db.settings.tooltip and not A.db.settings.workshopTooltips and not A.db.settings.showRecipeStock)
     assert(A.db.characters.kept.name=='Saved')
     A.db.settings.itemTooltipDetail='compact';A:InitStorage();assert(A.db.settings.itemTooltipDetail=='compact')
    ''')
  finally:run_tests.LuaRuntime=original
if __name__=='__main__':unittest.main()
