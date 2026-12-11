"""Actual public UI runtime plus exact own pre-fastpath sorter dependencies."""
from pathlib import Path
from native_capture_fixture import runtime as base_runtime
D=Path(__file__).parent
def runtime(legacy=False):
    v=base_runtime()
    if legacy:v.execute((D/'tests/recipe_sort_before.lua').read_text('utf-8-sig'))
    v.execute("""
      function SortRows(n)
       local rows={}
       for i=1,n do
        rows[i]={index=string.format('%05d',i),name='Row '..((n-i)%5),itemLevel=(i%4~=0)and(i%7)or nil,
         recipe={difficulty=({'optimal','medium','easy','trivial'})[i%4+1],nativeIndex=n-i,outputs={{900000+i,1,1}}}}
       end
       return rows
      end
      function SortedRows(n)
       local rows={}
       for i=1,n do rows[i]={index=string.format('%05d',i),name='Same',itemLevel=100,recipe={}}end
       return rows
      end
      function ProjectRows(rows)
       local out={};for i=1,#rows do local r=rows[i];out[i]=r and {index=r.index,name=r.name,itemLevel=r.itemLevel,recipe=r.recipe}or false end
       return Canon(out)
      end
    """)
    return v
