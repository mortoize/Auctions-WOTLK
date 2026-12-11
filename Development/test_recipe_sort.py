"""Public sorter semantics and callback/native getter order, no runtime timing assertions."""
import unittest
from recipe_sort_fixture import runtime

class RecipeSortTests(unittest.TestCase):
    def compare(self,body):
        results=[]
        for legacy in (True,False):
            v=runtime(legacy);v.execute(body);results.append(v.globals().Result)
        self.assertEqual(results[0],results[1])

    def test_strictly_sorted_book_desc_avoids_repeated_native_comparisons(self):
        v=runtime()
        v.execute("""
          local rows=SortedRows(1000);local before=ProjectRows(rows)
          local original=tostring;local calls=0
          tostring=function(value)calls=calls+1;return original(value)end
          local missing=A:SortWorkshopRows(rows,'book',true)
          tostring=original
          assert(calls<=2000,'Already sorted book repeated native comparisons')
          assert(missing==false and ProjectRows(rows)==before)
        """)

    def test_public_outputs_missing_return_and_callback_order_match_all_modes_and_directions(self):
        for mode in ('book','name','native','difficulty','required','quality','ext/probe'):
            for reverse in (False,True):
                with self.subTest(mode=mode,reverse=reverse):
                    self.compare(f"""
                      local rows=SortRows(30);rows[2].recipe.outputs[1][1]=999999
                      local trace={{}};local getItem=GetItemInfo
                      GetItemInfo=function(id,...)trace[#trace+1]='item/'..id;return getItem(id,...)end
                      A.CallWorkshopExtension=function(_,id,key,r)trace[#trace+1]=id..'/'..key..'/'..r.nativeIndex;return r.nativeIndex%3 end
                      local result={{n=select('#',A:SortWorkshopRows(rows,'{mode}',{str(reverse).lower()}))}}
                      result.missing=A:SortWorkshopRows(rows,'{mode}',{str(reverse).lower()})
                      Result=Canon({{ProjectRows(rows),result,trace}})
                    """)

    def test_equal_keys_preserve_original_unstable_native_tie_behavior(self):
        self.compare("""
          local rows=SortedRows(12)
          for i,r in ipairs(rows)do r.index='same';r.recipe.ordinal=i end
          local missing=A:SortWorkshopRows(rows,'book',true)
          Result=Canon({ProjectRows(rows),missing})
        """)

    def test_sparse_unsupported_mixed_and_nonfinite_inputs_keep_legacy_result_or_error(self):
        cases=(
          "rows[2]=nil",
          "rows[1].itemLevel=0/0",
          "rows[1].itemLevel=math.huge;rows[2].itemLevel=-math.huge",
          "rows[1].itemLevel='text';rows[2].itemLevel=-5",
          "rows[1].index=setmetatable({tag='idx'},{__tostring=function()KeyTrace[#KeyTrace+1]='custom';return 'custom'end})",
          "rows[1].itemLevel={};rows[2].itemLevel={}",
        )
        for change in cases:
            with self.subTest(change=change):
                self.compare("""
                  local rows=SortedRows(8);KeyTrace={}
                """+change+"""
                  local ok,result=pcall(A.SortWorkshopRows,A,rows,'book',true)
                  if not ok then
                   result=tostring(result):match('attempt to [^\\n]+')or(tostring(result):find('invalid order function',1,true)and'invalid-order')or'other'
                  end
                  Result=Canon({ok,result,ProjectRows(rows),KeyTrace})
                """)

    def test_empty_and_singleton_lists_keep_in_place_rows_and_single_boolean_return(self):
        for count in (0,1):
            with self.subTest(count=count):
                self.compare(f"""
                  local rows=SortedRows({count});local row=rows[1]
                  local out={{n=select('#',A:SortWorkshopRows(rows,'book',true)),value=A:SortWorkshopRows(rows,'book',true)}}
                  assert(rows[1]==row and out.n==1 and out.value==false)
                  Result=Canon({{ProjectRows(rows),out}})
                """)

    def test_changed_table_sort_owner_is_honored_for_already_sorted_book(self):
        v=runtime()
        v.execute("""
          local rows=SortedRows(100);local original=table.sort;local calls=0
          table.sort=function(...)assert(select('#',...)==2);calls=calls+1;return original(...)end
          local missing=A:SortWorkshopRows(rows,'book',true)
          table.sort=original
          assert(calls==1 and missing==false)
        """)

    def test_metatable_rows_and_protected_false_container_keep_legacy_field_reads(self):
        for protected in (False,True):
            with self.subTest(protected=protected):
                self.compare(f"""
                  local raw=SortedRows(8);local rows={{}};local trace={{}}
                  for i,data in ipairs(raw)do
                   local meta={{__index=function(_,key)trace[#trace+1]=i..'/'..key;return data[key]end}}
                   {'meta.__metatable=false' if protected else ''}
                   rows[i]=setmetatable({{}},meta)
                  end
                  A:SortWorkshopRows(rows,'book',true)
                  local before=Canon(trace)
                  Result=Canon({{ProjectRows(rows),before}})
                """)
        self.compare("""
          local rows=setmetatable(SortedRows(20),{__metatable=false})
          Result=Canon({A:SortWorkshopRows(rows,'book',true),ProjectRows(rows)})
        """)

    def test_full_picker_preserves_all_mode_views_and_native_extension_input_order(self):
        for mode in ('book','name','native','difficulty','required','quality','ext/probe'):
            with self.subTest(mode=mode):
                self.compare(f"""
                  MakeRecipes(100)
                  for i,r in ipairs(NATIVE_RECIPES.Cooking)do
                   if r.id then A.bookForRecipe[r.id]=200000+i;A.bookItemLevel[200000+i]=(i%3~=0)and(90+i%10)or nil end
                  end
                  A:CaptureKnownRecipes();A:ShowRecipePicker('185',true)
                  local f=A.recipePicker;f.sort.value='{mode}';f.sortedRows=nil
                  local trace={{}};local getItem=GetItemInfo
                  GetItemInfo=function(id,...)if Sorting then trace[#trace+1]='item/'..id end;return getItem(id,...)end
                  A.CallWorkshopExtension=function(_,id,key,r)
                   if id=='probe'and key=='sortKey'then trace[#trace+1]='ext/'..r.id;return r.id%7 end
                  end
                  local sort=A.SortWorkshopRows
                  A.SortWorkshopRows=function(self,...)Sorting=true;local result=sort(self,...);Sorting=false;return result end
                  f.catalog=A:RecipeCatalog();A:RenderRecipePicker()
                  Result=Canon({{catalog=f.catalog,filtered=f.filtered,selected=f.selectedIndex,profession=f.profession.value,rank=f.rank,cap=f.cap,status=f.status:GetText(),trace=trace}})
                """)

    def test_current_public_sort_wrapper_receives_original_ui_arguments_and_return(self):
        v=runtime()
        v.execute("""
          MakeRecipes(100);A:CaptureKnownRecipes()
          local original=A.SortWorkshopRows;local calls=0
          A.SortWorkshopRows=function(self,...)
           assert(select('#',...)==3);local rows,mode,reverse=...
           assert(type(rows)=='table'and mode=='book'and reverse==true)
           calls=calls+1;return original(self,...)
          end
          A:ShowRecipePicker('185',true);assert(calls==1 and A.recipePicker.waitingItemInfo==false)
        """)

    def test_completed_sort_does_not_retain_old_row_graph(self):
        v=runtime()
        v.execute("""
          local rows=SortedRows(1000);local weak=setmetatable({rows[1]},{__mode='v'})
          A:SortWorkshopRows(rows,'book',true);rows=nil
          collectgarbage('collect');collectgarbage('collect');assert(weak[1]==nil)
        """)

if __name__=='__main__':unittest.main()
