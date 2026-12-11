"""Exact old/new native aliases, ambiguous live order, insertion and owner bounds."""
import unittest
from skillet_capture_fixture import runtime

class SkilletCaptureTests(unittest.TestCase):
    def compare(self,setup,checks=''):
        values=[]
        for legacy in (True,False):
            v=runtime(legacy);v.execute(setup)
            v.execute('Book=CaptureProvider()');v.execute(checks)
            values.append(v.globals().Book)
        self.assertEqual(values[0],values[1])

    def test_native_alias_and_cold_books_match_frozen_adapter_at_provider_limits(self):
        for native,count in ((True,1),(True,500),(True,3000),(False,3000),(True,5000),(False,5001)):
            with self.subTest(native=native,count=count):
                self.compare(f'FillProvider({count},{str(native).lower()})',f"""
                  assert(A:Count(A:OwnRecipes())==math.min({count},3000))
                  assert(DecodeCalls==math.min({count},5000))
                """)

    def test_direct_spell_id_precedes_ambiguous_name_and_output_aliases(self):
        self.compare("""
          local book={[900]={id=900,name='Direct original',profession='Tailoring',link='item:999',reagents={},outputs={}},
           [901]={id=901,name='Duplicate',profession='Cooking',link='enchant:901',reagents={},outputs={}}}
          A.db.nativeRecipes={[A:Character()]={at=NOW,recipes=book}}
          AddProvider(1,'Duplicate',nil,900)
        ""","""
          local rows=A:OwnRecipes()
          assert(rows[900].name=='Direct original' and rows[900].difficulty=='optimal' and not rows[901].difficulty)
          assert(A:Count(rows)==2)
        """)

    def test_ambiguous_aliases_keep_original_live_pairs_choice_after_insertions(self):
        self.compare("""
          local rows={}
          for i=1,12 do rows['duplicate/'..i]={id='duplicate/'..i,name='Duplicate',profession='Cooking',link='item:25000',reagents={},outputs={}}end
          A.db.nativeRecipes={[A:Character()]={at=NOW,recipes=rows}}
          for i=1,30 do AddProvider(i)end
          AddProvider(31,'Duplicate',25000)
        ""","""
          local winners=0
          for _,r in pairs(A:OwnRecipes())do if r.name=='Duplicate'and r.difficulty then winners=winners+1 end end
          assert(winners==1 and A:Count(A:OwnRecipes())==42)
        """)

    def test_new_recipe_enters_temporary_index_before_next_alias_lookup(self):
        self.compare("""
          AddProvider(1,'Shared enchant',nil,900001)
          AddProvider(2,'Shared enchant',nil,900002)
        ""","""
          assert(A:Count(A:OwnRecipes())==1)
          assert(A:RecipeByID(900001)and not A:RecipeByID(900002))
        """)

    def test_profession_name_output_and_enchant_identity_partitions_do_not_collide(self):
        self.compare("""
          AddProvider(1,'Same / name',25001)
          AddProvider(2,'Same / name',25002)
          AddProvider(3,'Same / name',nil,900003)
          AddProvider(4,'Same / name',nil,900004)
          AddProvider(5,string.rep('Long',60),25005)
          Skillet.db.server.recipes[UnitName('player')].Tailoring={'tailor'}
          ProviderRows.tailor={name='Same / name',link=link(25001),nummade=1,difficulty='medium'}
          Skillet.db.server.recipes[UnitName('player')].Alchemy={'unknown'}
          ProviderRows.unknown={name='Unknown profession',link=link(25007),nummade=1}
        ""","""
          assert(A:Count(A:OwnRecipes())==5)
          assert(not A:OwnRecipes()['skillet:Alchemy:Unknown profession:25007'])
        """)

    def test_invalid_decodes_reagents_yields_and_missing_provider_keep_existing_book(self):
        self.compare("""
          FillProvider(3,true)
          EncodedRows[#EncodedRows+1]='throws';EncodedRows[#EncodedRows+1]='missing'
          local invalid=AddProvider(4);invalid[1].needed=0
          local invalidYield=AddProvider(5);invalidYield.nummade=0
          local tooMany=AddProvider(6);tooMany[9]=tooMany[1]
        ""","assert(A:Count(A:OwnRecipes())==3)")
        v=runtime();v.execute("""
          A:CaptureKnownRecipes();local before=Canon(A.db.nativeRecipes)
          Skillet=nil;A:CaptureSkilletRecipes();assert(Canon(A.db.nativeRecipes)==before)
        """)

    def test_metatable_records_keep_legacy_alias_lookup(self):
        self.compare("""
          local row=setmetatable({},{__index={id=900,name='Native Food 1',profession='Cooking',link='item:20001',reagents={},outputs={}}})
          A.db.nativeRecipes={[A:Character()]={at=NOW,recipes={[900]=row}}}
          AddProvider(1)
        ""","assert(A:RecipeByID(900).difficulty=='optimal' and A:Count(A:OwnRecipes())==1)")
        self.compare("""
          NameReads=0
          local row=setmetatable({},{__index=function(_,key)
           if key=='name'then NameReads=NameReads+1;return NameReads==1 and 'Native Food 1'or'Changed name'end
           return ({id=900,profession='Cooking',link='item:20001'})[key]
          end})
          A.db.nativeRecipes={[A:Character()]={at=NOW,recipes={[900]=row}}}
          AddProvider(1)
        ""","assert(A:RecipeByID(900).difficulty=='optimal' and A:Count(A:OwnRecipes())==1)")

    def test_real_skillet_metadata_writer_cancels_private_native_draft(self):
        v=runtime()
        v.execute("""
          A:CaptureKnownRecipes();for _,r in pairs(A:OwnRecipes())do r.difficulty=nil end
          A:RequestKnownRecipes();TickCapture();assert(A.jobs.nativeRecipes)
          AddProvider(1);A:CaptureSkilletRecipes()
          assert(not A.jobs.nativeRecipes and A:RecipeByID(800001).skillSource=='Skillet')
          local expected=Canon(A.db.nativeRecipes)
          TickCapture();assert(Canon(A.db.nativeRecipes)==expected)
          PumpCapture();DrainCapture();assert(A:RecipeByID(800001).difficulty=='optimal')
        """)

    def test_protected_false_metatable_keeps_legacy_dynamic_alias_reads(self):
        self.compare("""
          NameReads=0
          local row=setmetatable({},{__metatable=false,__index=function(_,key)
           if key=='name'then NameReads=NameReads+1;return NameReads==1 and 'Native Food 1'or'Changed name'end
           return ({id=900,profession='Cooking',link='item:20001'})[key]
          end})
          A.db.nativeRecipes={[A:Character()]={at=NOW,recipes={[900]=row}}}
          AddProvider(1)
        ""","assert(A:RecipeByID(900).difficulty=='optimal' and A:Count(A:OwnRecipes())==1)")

    def test_temporary_index_does_not_retain_completed_lookup_graphs(self):
        v=runtime()
        v.execute("""
          FillProvider(1000,true);CaptureProvider();collectgarbage('collect')
          local before=collectgarbage('count')
          for i=1,20 do A:CaptureSkilletRecipes()end
          collectgarbage('collect');collectgarbage('collect')
          assert(collectgarbage('count')-before<128,'Temporary lookup graphs leaked across captures')
          local rows=A:OwnRecipes();local weak=setmetatable({rows[800001]},{__mode='v'})
          rows=nil;A.db.nativeRecipes=nil
          collectgarbage('collect');collectgarbage('collect')
          assert(weak[1]==nil,'A completed lookup retained a released character recipe book')
        """)

if __name__=='__main__':unittest.main()
