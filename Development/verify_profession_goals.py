"""Check selectable recipes, independent reference coverage and partial-route probabilities."""
from pathlib import Path
import re

from import_professions import counts
from run_tests import runtime

REFERENCE = Path('E:/world of warcraft 3.3.5a hd/Interface/AddOns/AckisRecipeList/Database')
REFERENCE_SKILLS = {'Alchemy':171,'Blacksmithing':164,'Cooking':185,'Enchanting':333,'Engineering':202,
                    'FirstAid':129,'Inscription':773,'Jewelcrafting':755,'Leatherworking':165,
                    'Smelting':186,'Tailoring':197}


def verify():
    lua, _ = runtime()
    lua.execute('INIT();drain()')
    addon = lua.globals().MortoizesAuctions
    catalog = {}
    compared = set()
    for _, route in addon.professionData.routes.items():
        choices = addon.GoalRecipes(addon, route)
        for spell, recipe in choices.items():
            assert recipe.id == spell and recipe.name and 0 <= recipe.requires <= 450
            catalog.setdefault(route.skillLineId,set()).add(spell)
        for group in (route.steps, route.alternativeRecipes):
            for _, step in group.items():
                spell = step.spell
                if not spell:
                    continue
                for first in {step.start, (step.start + step['end'])//2}:
                    last = min(step['end'], first+8)
                    if first >= last:
                        continue
                    for segments in (1,5):
                        key = (spell.id, first, last, segments)
                        if key in compared:
                            continue
                        oracle = counts(spell.y, spell.g, spell.gray, first, last, segments)
                        result = [addon.GoalCraftCount(addon,spell,first,last,segments,m) for m in ('expected','stocked')]
                        assert result == list(map(int,oracle.split(':'))), (key, result, oracle)
                        compared.add(key)
    reference = None
    if REFERENCE.is_dir():
        reference = 0
        for name, skill in REFERENCE_SKILLS.items():
            src = (REFERENCE/(name+'.lua')).read_text('utf-8-sig')
            ids = set(map(int,re.findall(r'^\s*AddRecipe\((\d+)',src,re.M)))
            assert ids and ids == catalog[skill], (name, sorted(ids ^ catalog[skill]))
            reference += len(ids)
    return {'selectable_profession_entries':sum(map(len,catalog.values())), 'skill_lines':len(catalog),
            'ackis_reference_recipes':reference, 'partial_craft_comparisons':len(compared)*2}
