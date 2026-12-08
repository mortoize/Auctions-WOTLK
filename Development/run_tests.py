from pathlib import Path
import hashlib, json, time
from lupa.lua51 import LuaRuntime

ROOT = Path(__file__).resolve().parent.parent
SOURCE = ROOT / 'Source' / 'Mortoizes_Auctions'
TESTS = ROOT / 'Development' / 'tests'

def runtime():
    lua = LuaRuntime(unpack_returned_tuples=True)
    lua.execute((TESTS / 'mock.lua').read_text(encoding='utf-8'))
    # These historical scenarios explicitly exercise Hungarian captions.
    # Native auto/default selection is tested by test_localization.py.
    lua.execute('MortoizeLocale_Mortoizes_Auctions="huHU"')
    def load_documentation(name):
        path=SOURCE.parent/str(name)/'GuideData.lua'
        if not path.is_file():return False,'MISSING'
        lua.execute(path.read_text('utf-8-sig'));return True
    lua.globals().LoadAddOn=load_documentation
    toc = (SOURCE / 'Mortoizes_Auctions.toc').read_text(encoding='utf-8')
    files = [s.strip() for s in toc.splitlines() if s.strip() and not s.startswith('#')]
    for filename in files:
        lua.execute((SOURCE / filename).read_text(encoding='utf-8'), name=filename)
    def load_farm_atlas():
        src = ROOT.parent/'ElvUI_CarboniteRevisited/Source/ElvUI_CarboniteRevisited'
        for part in ('Database/FarmSites.lua','Database/FishingAreas.lua','Gathering/FarmAtlas.lua','Gathering/FarmNavigation.lua'):
            lua.execute((src/part).read_text(encoding='utf-8'), name=part)
    lua.globals().LOAD_FARM_ATLAS = load_farm_atlas
    return lua, files

def main():
    start = time.perf_counter()
    new_stats = {}
    new_checks = 0
    for name in ('offer_reuse', 'planner_reduction', 'disenchant', 'disenchant_launchers', 'sell_all', 'sell_max_stack'):
        targeted, _ = runtime()
        result = dict(targeted.execute((TESTS/(name+'.lua')).read_text(encoding='utf-8'), name=name+'.lua'))
        new_checks += result.pop('checks')
        new_stats[name] = result
    from test_disenchant_click import verify as verify_de_click
    click_result = verify_de_click()
    new_checks += click_result.pop('checks')
    new_stats['disenchant_click'] = click_result
    from test_help_dialog import verify as verify_help_dialog
    help_dialog_checks = verify_help_dialog()
    new_checks += help_dialog_checks
    new_stats['native_help_dialog_checks'] = help_dialog_checks
    from test_workspace import verify as verify_workspace
    workspace_result = verify_workspace()
    new_checks += workspace_result.pop('checks')
    new_stats['workspace'] = workspace_result
    from test_input_focus import verify as verify_input_focus
    input_focus_result = verify_input_focus()
    new_checks += input_focus_result.pop('checks')
    new_stats['input_focus'] = input_focus_result
    from test_elvui_design import verify as verify_elvui
    elvui = verify_elvui()
    new_checks += elvui.pop('checks')
    from verify_offer_baseline import verify as verify_baseline
    performance = verify_baseline()
    tooltip, _ = runtime()
    tooltip_checks = tooltip.execute((TESTS / 'tooltip_cache.lua').read_text(encoding='utf-8'), name='tooltip_cache.lua')
    craft, _ = runtime()
    craft_checks = craft.execute((TESTS / 'craft_cost.lua').read_text(encoding='utf-8'), name='craft_cost.lua')
    tail, _ = runtime()
    tail_checks = tail.execute((TESTS / 'market_tail.lua').read_text(encoding='utf-8'), name='market_tail.lua')
    lua, files = runtime()
    checks = new_checks + tooltip_checks + craft_checks + tail_checks + lua.execute((TESTS / 'spec.lua').read_text(encoding='utf-8'), name='spec.lua')
    goals, _ = runtime()
    goal_checks = goals.execute((TESTS/'profession_goals.lua').read_text(encoding='utf-8'), name='profession_goals.lua')
    checks += goal_checks
    workshop, _ = runtime()
    workshop.execute((TESTS/'native_recipe_fixture.lua').read_text(encoding='utf8'))
    workshop_checks = workshop.execute((TESTS/'workshop.lua').read_text(encoding='utf8'), name='workshop.lua')
    checks += workshop_checks
    presentation_checks = 0
    for language in ('enUS','huHU'):
        presentation, _ = runtime()
        presentation.execute((TESTS/'native_recipe_fixture.lua').read_text(encoding='utf8'))
        presentation.globals().TEST_LANGUAGE = language
        presentation_checks += presentation.execute((TESTS/'profession_presentation.lua').read_text(encoding='utf8'), name='profession_presentation.lua')
    checks += presentation_checks
    parity, _ = runtime()
    parity.execute((TESTS/'native_recipe_fixture.lua').read_text(encoding='utf8'))
    parity_checks = parity.execute((TESTS/'skillet_parity.lua').read_text(encoding='utf8'), name='skillet_parity.lua')
    checks += parity_checks
    fixes, _ = runtime()
    fixes.execute((TESTS/'native_recipe_fixture.lua').read_text(encoding='utf-8'))
    checks += fixes.execute((TESTS/'list_browse_farming.lua').read_text(encoding='utf-8'), name='list_browse_farming.lua')
    edge, _ = runtime()
    checks += edge.execute((TESTS / 'edge.lua').read_text(encoding='utf-8'), name='edge.lua')
    host, _ = runtime()
    checks += host.execute((TESTS / 'auction_host.lua').read_text(encoding='utf-8'), name='auction_host.lua')
    browser, _ = runtime()
    checks += browser.execute((TESTS / 'browser.lua').read_text(encoding='utf-8'), name='browser.lua')
    comparisons, _ = runtime()
    checks += comparisons.execute((TESTS/'browse_comparisons.lua').read_text(encoding='utf-8'), name='browse_comparisons.lua')
    sorter, _ = runtime()
    sort_stats = dict(sorter.execute((TESTS/'browse_sort.lua').read_text(encoding='utf-8'), name='browse_sort.lua'))
    checks += sort_stats.pop('checks')
    fast, _ = runtime()
    checks += fast.execute((TESTS / 'fast_scan.lua').read_text(encoding='utf-8'), name='fast_scan.lua')
    usability, _ = runtime()
    checks += usability.execute((TESTS / 'usability.lua').read_text(encoding='utf-8'), name='usability.lua')
    widgets, _ = runtime()
    checks += widgets.execute((TESTS / 'widgets_pricing.lua').read_text(encoding='utf-8'), name='widgets_pricing.lua')
    for language in ('huHU', 'enUS'):
        localized, _ = runtime()
        localized.globals().LANGUAGE = language
        checks += localized.execute((TESTS / 'levels_strategy_language.lua').read_text(encoding='utf-8'), name='levels_strategy_language.lua')
    commerce, _ = runtime()
    checks += commerce.execute((TESTS / 'commerce_professions.lua').read_text(encoding='utf-8'), name='commerce_professions.lua')
    workflow, _ = runtime()
    checks += workflow.execute((TESTS / 'profession_workflow.lua').read_text(encoding='utf-8'), name='profession_workflow.lua')
    shopping, _ = runtime()
    checks += shopping.execute((TESTS / 'profession_route_shopping.lua').read_text(encoding='utf-8'), name='profession_route_shopping.lua')
    detours, _ = runtime()
    checks += detours.execute((TESTS / 'route_detours.lua').read_text(encoding='utf-8'), name='route_detours.lua')
    components, _ = runtime()
    component_checks = components.execute((TESTS / 'route_components.lua').read_text(encoding='utf-8'), name='route_components.lua')
    checks += component_checks
    guide, _ = runtime()
    checks += guide.execute((TESTS / 'profession_guide.lua').read_text(encoding='utf-8'), name='profession_guide.lua')
    bridge, _ = runtime()
    carbonite_source=(ROOT.parent/'ElvUI_CarboniteRevisited/Source/ElvUI_CarboniteRevisited/Legacy/Engine.lua').read_text('latin1')
    def load_carbonite_methods():
        bridge.execute('tinsert=table.insert; tremove=table.remove')
        for method in ('GWP','STXY','CTO'):
            begin=carbonite_source.index('function Nx.Map:'+method+'(')
            end=carbonite_source.index('\nfunction ',begin+1)
            bridge.execute(carbonite_source[begin:end],name='CarboniteNative'+method)
    bridge.globals().LOAD_CARBONITE_METHODS=load_carbonite_methods
    checks += bridge.execute((TESTS / 'carbonite_bridge.lua').read_text(encoding='utf-8'), name='carbonite_bridge.lua')
    sell_bid, _ = runtime()
    checks += sell_bid.execute((TESTS / 'sell_bid_discount.lua').read_text(encoding='utf-8'), name='sell_bid_discount.lua')
    sell_quantity, _ = runtime()
    checks += sell_quantity.execute((TESTS / 'sell_quantity.lua').read_text(encoding='utf-8'), name='sell_quantity.lua')
    actions, _ = runtime()
    checks += actions.execute((TESTS / 'direct_actions.lua').read_text(encoding='utf-8'), name='direct_actions.lua')
    clicks, _ = runtime()
    checks += clicks.execute((TESTS / 'purchase_clicks.lua').read_text(encoding='utf-8'), name='purchase_clicks.lua')
    skips, _ = runtime()
    checks += skips.execute((TESTS / 'purchase_skips.lua').read_text(encoding='utf-8'), name='purchase_skips.lua')
    quantities, _ = runtime()
    checks += quantities.execute((TESTS / 'purchase_quantity_guard.lua').read_text(encoding='utf-8'), name='purchase_quantity_guard.lua')
    completion, _ = runtime()
    checks += completion.execute((TESTS / 'purchase_completion.lua').read_text(encoding='utf-8'), name='purchase_completion.lua')
    market_sell, _ = runtime()
    checks += market_sell.execute((TESTS / 'sell_switch_market.lua').read_text(encoding='utf-8'), name='sell_switch_market.lua')
    auto_lists, _ = runtime()
    checks += auto_lists.execute((TESTS / 'list_autoprice_filter_clear.lua').read_text(encoding='utf-8'), name='list_autoprice_filter_clear.lua')
    skillet, _ = runtime()
    skillet.execute((TESTS/'native_recipe_fixture.lua').read_text(encoding='utf-8'))
    skillet_path = Path('E:/world of warcraft 3.3.5a hd/Interface/AddOns/Skillet/SkilletQueue.lua')
    if not skillet_path.is_file():
        skillet_path = ROOT.parent.parent/'BACKUP/Skillet/SkilletQueue.lua'
    skillet_bytes = skillet_path.read_bytes()
    skillet_digest = hashlib.sha256(skillet_bytes).hexdigest()
    skillet_reference = json.loads((ROOT/'Development/SKILLET_SOURCE.json').read_text(encoding='utf-8'))
    assert skillet_digest == skillet_reference['files']['SkilletQueue.lua'], 'Skillet queue fixture differs from the audited 1.13/r167 source'
    skillet_source = skillet_bytes.decode('utf-8-sig')
    def load_skillet_queue_methods():
        for method in ('GetAllQueues','GetQueues','GetPlayerQueues'):
            begin=skillet_source.index('function Skillet:'+method+'(')
            end=skillet_source.index('\nend',begin)+4
            skillet.execute(skillet_source[begin:end],name='SkilletNative'+method)
    skillet.globals().LOAD_SKILLET_QUEUE_METHODS=load_skillet_queue_methods
    checks += skillet.execute((TESTS / 'skillet_bridge.lua').read_text(encoding='utf-8'), name='skillet_bridge.lua')
    recipes, _ = runtime()
    recipes.execute((TESTS/'native_recipe_fixture.lua').read_text(encoding='utf-8'))
    checks += recipes.execute((TESTS / 'recipes.lua').read_text(encoding='utf-8'), name='recipes.lua')
    for language in ('enUS','huHU'):
        picker, _ = runtime()
        picker.execute((TESTS/'native_recipe_fixture.lua').read_text(encoding='utf-8'))
        picker.globals().LANGUAGE = language
        checks += picker.execute((TESTS/'recipe_levels.lua').read_text(encoding='utf-8'), name='recipe_levels.lua')
    recipe_controls, _ = runtime()
    recipe_controls.execute((TESTS/'native_recipe_fixture.lua').read_text(encoding='utf-8'))
    checks += recipe_controls.execute((TESTS/'recipe_list_controls.lua').read_text(encoding='utf-8'), name='recipe_list_controls.lua')
    list_prices, _ = runtime()
    checks += list_prices.execute((TESTS / 'list_prices.lua').read_text(encoding='utf-8'), name='list_prices.lua')
    stress, _ = runtime()
    stats = dict(stress.execute((TESTS / 'stress.lua').read_text(encoding='utf-8'), name='stress.lua'))
    checks += stats.pop('checks')
    from verify_professions import verify
    profession_checks = verify()
    from verify_profession_goals import verify as verify_goals
    goal_catalog = verify_goals()
    from verify_vendor_coordinates import verify as verify_vendor_coordinates
    coordinate_audit = verify_vendor_coordinates()
    report = {'profession_presentation_checks':presentation_checks, 'skillet_parity_checks':parity_checks, 'workshop_checks':workshop_checks, 'goal_catalog': goal_catalog, 'profession_goal_checks': goal_checks, 'route_component_checks': component_checks, 'vendor_coordinate_checks': coordinate_audit['checked_spawns'],'profession_list_parity_checks': profession_checks, 'version': lua.eval('MortoizesAuctions.version'), 'runtime': lua.eval('_VERSION'), 'checks': checks,
              'toc_files_loaded': files, 'duration_seconds': round(time.perf_counter()-start, 3),
              'stress': stats, 'browse_sort': sort_stats, 'new_regressions': new_stats, 'elvui_native': elvui,
              'performance_comparison': performance, 'skillet_queue_fixture': {'path':str(skillet_path),'sha256':skillet_digest},
              'result': 'PASS', 'live_client_tested': False}
    (ROOT / 'Development' / 'TEST_RESULTS.json').write_text(json.dumps(report, indent=2)+'\n', encoding='utf-8')
    print(json.dumps(report, indent=2))

if __name__ == '__main__':
    main()
