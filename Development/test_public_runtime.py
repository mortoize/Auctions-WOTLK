"""Portable domain/widget scenarios; native FrameXML suites remain local acceptance."""
import unittest
from run_tests import runtime,TESTS

class PublicRuntimeTests(unittest.TestCase):
    def test_portable_auction_profession_and_ui_scenarios(self):
        scenarios=("offer_reuse planner_reduction disenchant disenchant_launchers sell_all sell_max_stack tooltip_cache craft_cost market_tail spec profession_goals workshop profession_presentation skillet_parity list_browse_farming edge auction_host browser browse_comparisons browse_sort fast_scan usability widgets_pricing levels_strategy_language commerce_professions profession_workflow profession_route_shopping route_detours route_components profession_guide sell_bid_discount sell_quantity direct_actions purchase_clicks purchase_skips purchase_quantity_guard purchase_completion sell_switch_market list_autoprice_filter_clear recipes recipe_levels recipe_list_controls list_prices stress").split()
        for name in scenarios:
            for language in (("enUS","huHU") if name in {"profession_presentation","levels_strategy_language","recipe_levels"} else ("enUS",)):
                with self.subTest(scenario=name,language=language):
                    vm,_=runtime();vm.execute((TESTS/'native_recipe_fixture.lua').read_text('utf-8'))
                    vm.globals().TEST_LANGUAGE=language;vm.globals().LANGUAGE=language
                    result=vm.execute((TESTS/(name+'.lua')).read_text('utf-8'),name=name)
                    checks=result if isinstance(result,(int,float)) else result['checks']
                    self.assertGreater(checks,0,name)

if __name__=='__main__':unittest.main()
