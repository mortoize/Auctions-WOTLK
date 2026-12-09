"""Reviewed HU terminology and bounded, addon-owned button captions (Lua 5.1)."""
import unittest
from test_localization import runtime

CASES = [(' | Reference data, not guaranteed realm loot.', ' | Referenciaadat; a realm lootja nem garantált.'), ('Acquisition complete; purchased items arrive by mail.', 'Beszerzés kész; a megvett itemek postán érkeznek.'), ('BAG ITEMS', 'ITEMEK A TÁSKÁKBAN'), ('Character-local rules. Preview is automatic; every disenchant requires a secure click. Bank items are moved to bags first. Craft queue reservations remain protected.', 'Karakterhelyi szabályok. Az előnézet automatikus; minden bontás secure kattintást igényel. A banki itemeket előbb táskába készítjük. A gyártósor foglalásai védettek.'), ('Cheapest per item', 'Legolcsóbb / item'), ('Choose the item to enchant', 'Válaszd ki az enchantolandó itemet'), ('Clear the item from your cursor first.', 'Előbb tedd le a kurzoron lévő itemet.'), ('Cooldown', 'Cooldown'), ('Copy selected item rule', 'Kijelölt item szabályának másolása'), ('Create a named group. Members are item IDs or exact variant keys separated by spaces. Copy the selected sell item rule into the group. Larger priority wins; ties use alphabetical group name.', 'Hozz létre névvel csoportot. Tagok: szóközzel elválasztott item-ID-k vagy változatkulcsok. Az eladásnál kijelölt item szabálya másolható a csoportra. Nagyobb prioritás nyer; egyezésnél névsorrend.'), ('Defense rating means an item stat. Item level and required character level are different.', 'A Defense rating itemstat. Az item level és a viseléshez szükséges karakterszint külön adat.'), ('Disenchant selected item', 'Kijelölt item bontása'), ('Exact item name', 'Pontos itemnév'), ('Extra / item', 'Többlet / item'), ('Extra / item allowed', 'Többlet / item'), ('Filter stored items', 'Tárolt itemek szűrése'), ('Finish the current spell first.', 'Előbb fejezd be az aktuális spellt.'), ('ITEM PRICING RULE — prices below are per item', 'ITEMÁRAZÁSI SZABÁLY — az alábbi árak darabonként értendők'), ('Invalid item ID / key', 'Érvénytelen item-ID / kulcs'), ('Invalid item, quantity or price.', 'Érvénytelen item, mennyiség vagy ár.'), ('Inventory and competitors stay visible together. Select an item to begin.', 'A táskakészlet és a konkurencia egyszerre látható. Kezdéshez válassz itemet.'), ('Item', 'Item'), ('Item                                                    Days            Reference (approx.)          Last minimum               Age / coverage', 'Item                                                   Nap             Referencia (közelítő)         Utolsó minimum             Kor / lefedettség'), ('Item #', 'Item #'), ('Item / days / approximate reference / last minimum / age and coverage', 'Item / nap / közelítő referencia / utolsó minimum / kor és lefedettség'), ('Item / operation                                        Qty             Price                        State                      Date', 'Item / művelet                                         Db              Ár                           Állapot                    Dátum'), ('Item / price % / previous reference / current minimum / age and coverage', 'Item / ár % / előző referencia / aktuális minimum / kor és lefedettség'), ('Item cannot be auctioned.', 'Az item nem aukcionálható.'), ('Item inserted. Press Enter or Search.', 'Item beillesztve. Enter vagy Keresés.'), ('Item link or ID', 'Item link vagy ID'), ('Item locked', 'Zárolt item'), ('Item name not cached yet.', 'Az itemnév még nincs a cache-ben.'), ('Item or recipe', 'Item vagy recept'), ('Item override removed.', 'Itemszabály felülírása törölve.'), ('Item quality', 'Item quality'), ('Item rule saved.', 'Itemszabály mentve.'), ('Item storage limit reached.', 'Elértük az itemadatok tárolási korlátját.'), ('Item type', 'Itemtípus'), ('Items', 'Itemek'), ('Link item', 'Item link'), ('Load an item and stop scanning first.', 'Előbb tölts be itemet és állítsd le a scant.'), ('Loading item…', 'Item betöltése…'), ('Max. item level (ilvl)', 'Max. item level (ilvl)'), ('Min. item level (ilvl)', 'Min. item level (ilvl)'), ('Mob drop', 'Mob drop'), ('Name / item link', 'Név / item link'), ('No available items to post.', 'Nincs feladható item.'), ('No competitor scan for the selected item yet.', 'A kijelölt itemről még nincs konkurenciascan.'), ('No disenchantable item meets your rules and protections.', 'Nincs a szabályoknak és védelmeknek megfelelő bontható item.'), ('No eligible item selected.', 'Nincs megfelelő kijelölt item.'), ('No item cost estimate', 'Nincs itemköltség-becslés'), ('No item selected', 'Nincs kijelölt item'), ('No known teaching item', 'Nincs ismert receptitem'), ('Not enough available items, or stack too large.', 'Nincs elég elérhető item, vagy túl nagy a stack.'), ('One click disenchants one item. The next item is selected automatically.', 'Egy kattintás egy bontás. A következő item kijelölése automatikus.'), ('Only this item', 'Csak ez az item'), ('Prepare the bank item into bags first.', 'Előbb készítsd a banki itemet a táskába.'), ('Protect equipment-set item IDs', 'Felszerelésszettek item-ID-inek védelme'), ('Quest', 'Quest'), ('Ready — Shift-click an item to fill the search', 'Készenlét — Shift-kattintás egy itemre: kereső kitöltése'), ('Recipe on cooldown', 'A recept CD-n van'), ('Remaining item is unavailable.', 'A maradék item nem elérhető.'), ('Save an item rule on Sell first.', 'Előbb ments itemszabályt az Eladás fülön.'), ('Save item rule', 'Itemszabály mentése'), ('Saving prices: %d / %d items', 'Ármentés: %d / %d item'), ('Search selected item', 'Kijelölt item keresése'), ('Select an item on the left', 'Válassz itemet balra'), ('Stop the search before loading an item.', 'Itembetöltés előtt állítsd le a keresést.'), ('The selected item changed. Review the refreshed selection.', 'A kijelölt item változott. Ellenőrizd a friss kijelölést.'), ('The spell did not start. Check the game error, then click again.', 'A spell nem indult el. Ellenőrizd a játék hibaüzenetét, majd kattints újra.'), ('Time bands are not exact expiry times. Cancelling does not prove the item has returned to your bags.', 'Az idősáv nem pontos lejárati idő. A visszavonás nem jelenti, hogy az item már visszakerült a táskádba.'), ('Unknown item; open its tooltip and retry.', 'Ismeretlen item; nyisd meg a tooltipjét és próbáld újra.'), ('Use inherited item rule', 'Örökölt itemszabály használata'), ('Waiting for item information.', 'Itemadatokra vár.')]
ALIASES = [(' | Referenciaadat, nem garantált realmhozam.', ' | Referenciaadat; a realm lootja nem garantált.', 'REFERENCE_DATA_NOT_GUARANTEED_REALM_LOOT_4BCB563E'), ('Beszerzés kész; a megvett tárgyak postán érkeznek.', 'Beszerzés kész; a megvett itemek postán érkeznek.', 'ACQUISITION_COMPLETE_PURCHASED_ITEMS_ARRIVE_BY_MAIL_B3CA99AA'), ('TÁSKATÁRGYAK', 'ITEMEK A TÁSKÁKBAN', 'BAG_ITEMS_A32D04C9'), ('Karakterhelyi szabályok. Az előnézet automatikus; minden bontás secure kattintást igényel. A banki tárgyakat előbb táskába készítjük. A gyártósor foglalásai védettek.', 'Karakterhelyi szabályok. Az előnézet automatikus; minden bontás secure kattintást igényel. A banki itemeket előbb táskába készítjük. A gyártósor foglalásai védettek.', 'CHARACTER_LOCAL_RULES_PREVIEW_IS_AUTOMATIC_EVERY_DIS_6A5E1E28'), ('Legolcsóbb / tárgy', 'Legolcsóbb / item', 'CHEAPEST_PER_ITEM_C79EF648'), ('Válaszd ki a módosítandó tárgyat', 'Válaszd ki az enchantolandó itemet', 'CHOOSE_THE_ITEM_TO_ENCHANT_EB385810'), ('Előbb tedd le a kurzoron lévő tárgyat.', 'Előbb tedd le a kurzoron lévő itemet.', 'CLEAR_THE_ITEM_FROM_YOUR_CURSOR_FIRST_1D23302A'), ('Kijelölt tárgy szabályának másolása', 'Kijelölt item szabályának másolása', 'COPY_SELECTED_ITEM_RULE_D2916162'), ('Hozz létre névvel csoportot. Tagok: szóközzel elválasztott tárgy-ID-k vagy változatkulcsok. Az eladásnál kijelölt tárgy szabálya másolható a csoportra. Nagyobb prioritás nyer; egyezésnél névsorrend.', 'Hozz létre névvel csoportot. Tagok: szóközzel elválasztott item-ID-k vagy változatkulcsok. Az eladásnál kijelölt item szabálya másolható a csoportra. Nagyobb prioritás nyer; egyezésnél névsorrend.', 'CREATE_A_NAMED_GROUP_MEMBERS_ARE_ITEM_IDS_OR_EXACT_V_44331CF0'), ('A Defense rating tárgystat. Az item level és a viseléshez szükséges karakterszint külön adat.', 'A Defense rating itemstat. Az item level és a viseléshez szükséges karakterszint külön adat.', 'DEFENSE_RATING_MEANS_AN_ITEM_STAT_ITEM_LEVEL_AND_REQ_B44F5746'), ('Kijelölt tárgy bontása', 'Kijelölt item bontása', 'DISENCHANT_SELECTED_ITEM_2F7F5D31'), ('Pontos tárgynév', 'Pontos itemnév', 'EXACT_ITEM_NAME_B191C3E1'), ('Többlet / tárgy', 'Többlet / item', 'EXTRA_ITEM_ALLOWED_34C203FC'), ('Többlet / tárgy', 'Többlet / item', 'EXTRA_ITEM_ALLOWED_34C203FC'), ('Tárolt tárgyak szűrése', 'Tárolt itemek szűrése', 'FILTER_STORED_ITEMS_242DF9AA'), ('Előbb fejezd be az aktuális varázslatot.', 'Előbb fejezd be az aktuális spellt.', 'FINISH_THE_CURRENT_SPELL_FIRST_8B190B9B'), ('TÁRGYÁRAZÁSI SZABÁLY — az alábbi árak darabonként értendők', 'ITEMÁRAZÁSI SZABÁLY — az alábbi árak darabonként értendők', 'ITEM_PRICING_RULE_PRICES_BELOW_ARE_PER_ITEM_00273E1A'), ('Érvénytelen tárgy-ID / kulcs', 'Érvénytelen item-ID / kulcs', 'INVALID_ITEM_ID_KEY_B03E9508'), ('Érvénytelen tárgy, mennyiség vagy ár.', 'Érvénytelen item, mennyiség vagy ár.', 'INVALID_ITEM_QUANTITY_OR_PRICE_FC5F4821'), ('A táskakészlet és a konkurencia egyszerre látható. Kezdéshez válassz tárgyat.', 'A táskakészlet és a konkurencia egyszerre látható. Kezdéshez válassz itemet.', 'INVENTORY_AND_COMPETITORS_STAY_VISIBLE_TOGETHER_SELE_0B8137C1'), ('Tárgy                                                   Nap             Referencia (közelítő)         Utolsó minimum             Kor / lefedettség', 'Item                                                   Nap             Referencia (közelítő)         Utolsó minimum             Kor / lefedettség', 'ITEM_DAYS_REFERENCE_APPROX_LAST_MINIMUM_AGE_COVERAGE_FD9F5B02'), ('Tárgy / nap / közelítő referencia / utolsó minimum / kor és lefedettség', 'Item / nap / közelítő referencia / utolsó minimum / kor és lefedettség', 'ITEM_DAYS_APPROXIMATE_REFERENCE_LAST_MINIMUM_AGE_AND_EA796C78'), ('Tárgy / művelet                                         Db              Ár                           Állapot                    Dátum', 'Item / művelet                                         Db              Ár                           Állapot                    Dátum', 'ITEM_OPERATION_QTY_PRICE_STATE_DATE_1476E5CC'), ('Tárgy / ár % / előző referencia / aktuális minimum / kor és lefedettség', 'Item / ár % / előző referencia / aktuális minimum / kor és lefedettség', 'ITEM_PRICE_PREVIOUS_REFERENCE_CURRENT_MINIMUM_AGE_AN_E1A6DF18'), ('A tárgy nem aukcionálható.', 'Az item nem aukcionálható.', 'ITEM_CANNOT_BE_AUCTIONED_A52472F3'), ('Tárgy beillesztve. Enter vagy Keresés.', 'Item beillesztve. Enter vagy Keresés.', 'ITEM_INSERTED_PRESS_ENTER_OR_SEARCH_68CF54EC'), ('Tárgylink vagy ID', 'Item link vagy ID', 'ITEM_LINK_OR_ID_825F5599'), ('Zárolt tárgy', 'Zárolt item', 'ITEM_LOCKED_75037E20'), ('A tárgynév még nincs a cache-ben.', 'Az itemnév még nincs a cache-ben.', 'ITEM_NAME_NOT_CACHED_YET_34A41C28'), ('Tárgy vagy recept', 'Item vagy recept', 'ITEM_OR_RECIPE_E55F9E04'), ('Tárgyszabály felülírása törölve.', 'Itemszabály felülírása törölve.', 'ITEM_OVERRIDE_REMOVED_C45BACFB'), ('Tárgyszabály mentve.', 'Itemszabály mentve.', 'ITEM_RULE_SAVED_BCD65ADF'), ('Elértük a tárgyadatok tárolási korlátját.', 'Elértük az itemadatok tárolási korlátját.', 'ITEM_STORAGE_LIMIT_REACHED_212BC681'), ('Tárgytípus', 'Itemtípus', 'ITEM_TYPE_5B71C546'), ('Tárgyak', 'Itemek', 'ITEMS_FB8E7A1A'), ('Tárgylink', 'Item link', 'LINK_ITEM_3436DBD7'), ('Előbb tölts be tárgyat és állítsd le a scant.', 'Előbb tölts be itemet és állítsd le a scant.', 'LOAD_AN_ITEM_AND_STOP_SCANNING_FIRST_DC8FF5F3'), ('Tárgy betöltése…', 'Item betöltése…', 'LOADING_ITEM_4366867F'), ('Név / tárgylink', 'Név / item link', 'NAME_ITEM_LINK_F049F85B'), ('Nincs feladható tárgy.', 'Nincs feladható item.', 'NO_AVAILABLE_ITEMS_TO_POST_184A3C1B'), ('A kijelölt tárgyról még nincs konkurenciascan.', 'A kijelölt itemről még nincs konkurenciascan.', 'NO_COMPETITOR_SCAN_FOR_THE_SELECTED_ITEM_YET_081A62E4'), ('Nincs a szabályoknak és védelmeknek megfelelő bontható tárgy.', 'Nincs a szabályoknak és védelmeknek megfelelő bontható item.', 'NO_DISENCHANTABLE_ITEM_MEETS_YOUR_RULES_AND_PROTECTI_3AA82ECF'), ('Nincs megfelelő kijelölt tárgy.', 'Nincs megfelelő kijelölt item.', 'NO_ELIGIBLE_ITEM_SELECTED_68DB28DC'), ('Nincs tárgyköltség-becslés', 'Nincs itemköltség-becslés', 'NO_ITEM_COST_ESTIMATE_13EEA230'), ('Nincs kijelölt tárgy', 'Nincs kijelölt item', 'NO_ITEM_SELECTED_2FB16DDB'), ('Nincs ismert recepttárgy', 'Nincs ismert receptitem', 'NO_KNOWN_TEACHING_ITEM_54647A86'), ('Nincs elég elérhető tárgy, vagy túl nagy a stack.', 'Nincs elég elérhető item, vagy túl nagy a stack.', 'NOT_ENOUGH_AVAILABLE_ITEMS_OR_STACK_TOO_LARGE_6059E435'), ('Egy kattintás egy bontás. A következő tárgy kijelölése automatikus.', 'Egy kattintás egy bontás. A következő item kijelölése automatikus.', 'ONE_CLICK_DISENCHANTS_ONE_ITEM_THE_NEXT_ITEM_IS_SELE_40C8653D'), ('Csak ez a tárgy', 'Csak ez az item', 'ONLY_THIS_ITEM_C188548C'), ('Előbb készítsd a banki tárgyat a táskába.', 'Előbb készítsd a banki itemet a táskába.', 'PREPARE_THE_BANK_ITEM_INTO_BAGS_FIRST_BC43F316'), ('Felszerelésszettek tárgy-ID-inek védelme', 'Felszerelésszettek item-ID-inek védelme', 'PROTECT_EQUIPMENT_SET_ITEM_IDS_4B11B812'), ('Készenlét — Shift-kattintás egy tárgyra: kereső kitöltése', 'Készenlét — Shift-kattintás egy itemre: kereső kitöltése', 'READY_SHIFT_CLICK_AN_ITEM_TO_FILL_THE_SEARCH_F5909427'), ('A recept újratöltődik', 'A recept CD-n van', 'RECIPE_ON_COOLDOWN_8733793D'), ('A maradék tárgy nem elérhető.', 'A maradék item nem elérhető.', 'REMAINING_ITEM_IS_UNAVAILABLE_8FBB7AA9'), ('Előbb ments tárgyszabályt az Eladás fülön.', 'Előbb ments itemszabályt az Eladás fülön.', 'SAVE_AN_ITEM_RULE_ON_SELL_FIRST_8070ACC2'), ('Tárgyszabály mentése', 'Itemszabály mentése', 'SAVE_ITEM_RULE_82CCAB43'), ('Ármentés: %d / %d tárgy', 'Ármentés: %d / %d item', 'SAVING_PRICES_D_D_ITEMS_40C82BEA'), ('Kijelölt tárgy keresése', 'Kijelölt item keresése', 'SEARCH_SELECTED_ITEM_33D55A08'), ('Válassz tárgyat balra', 'Válassz itemet balra', 'SELECT_AN_ITEM_ON_THE_LEFT_85EEE089'), ('Tárgybetöltés előtt állítsd le a keresést.', 'Itembetöltés előtt állítsd le a keresést.', 'STOP_THE_SEARCH_BEFORE_LOADING_AN_ITEM_F0815153'), ('A kijelölt tárgy változott. Ellenőrizd a friss kijelölést.', 'A kijelölt item változott. Ellenőrizd a friss kijelölést.', 'THE_SELECTED_ITEM_CHANGED_REVIEW_THE_REFRESHED_SELEC_8871BDCA'), ('A varázslat nem indult el. Ellenőrizd a játék hibaüzenetét, majd kattints újra.', 'A spell nem indult el. Ellenőrizd a játék hibaüzenetét, majd kattints újra.', 'THE_SPELL_DID_NOT_START_CHECK_THE_GAME_ERROR_THEN_CL_D46FCD8A'), ('Az idősáv nem pontos lejárati idő. A visszavonás nem jelenti, hogy a tárgy már visszakerült a táskádba.', 'Az idősáv nem pontos lejárati idő. A visszavonás nem jelenti, hogy az item már visszakerült a táskádba.', 'TIME_BANDS_ARE_NOT_EXACT_EXPIRY_TIMES_CANCELLING_DOE_ABC8F471'), ('Ismeretlen tárgy; nyisd meg a tooltipjét és próbáld újra.', 'Ismeretlen item; nyisd meg a tooltipjét és próbáld újra.', 'UNKNOWN_ITEM_OPEN_ITS_TOOLTIP_AND_RETRY_E3B9EA68'), ('Örökölt tárgyszabály használata', 'Örökölt itemszabály használata', 'USE_INHERITED_ITEM_RULE_0CA6DDB4'), ('Tárgyadatokra vár.', 'Itemadatokra vár.', 'WAITING_FOR_ITEM_INFORMATION_D13EEE70')]
HAS_BUTTON_LAYOUT = True

def client():
    v=runtime('huHU')
    if v.globals().L is None:v.globals().L=v.globals().A.Locale
    return v

class TerminologyLayoutTests(unittest.TestCase):
    def test_corrected_source_labels_keep_multilingual_aliases(self):
        v=client();g=v.globals()
        for i,(before,after,key) in enumerate(ALIASES):
            with self.subTest(case=i):
                g.before=before;g.after=after;g.key=key
                for code in ('huHU','enUS','deDE','frFR','ruRU','zhCN'):
                    g.code=code
                    self.assertEqual(v.eval('L:Source(after,code)'),v.eval('L:TextID(key,code)'))
                    self.assertEqual(v.eval('L:Source(before,code)'),v.eval('L:Source(after,code)'))

    def test_game_terms_ignore_obsolete_inline_hungarian(self):
        v=client()
        for i,term in enumerate(('Guild','Main','Alt','Class','Spec','Spell','Talent','Glyph','Quest','Loot','Cooldown','Premade','Healer','Tank','Strength','Armor Penetration')):
            with self.subTest(case=i):
                v.globals().term=term
                self.assertEqual(v.eval('L:Text(term,"Elavult magyarítás")'),term)

    def test_reviewed_hungarian_reaches_legacy_and_catalog_paths(self):
        v=client();g=v.globals()
        for i,(english,expected) in enumerate(CASES):
            with self.subTest(case=i):
                g.english=english;g.expected=expected
                self.assertEqual(v.eval('L:Text(english,"obsolete translation")'),expected)
                self.assertEqual(v.eval('L:TextID(L.englishIndex[english])'),expected)
                self.assertEqual(v.eval('L:Source(english)'),expected)

    def test_unreviewed_manual_text_and_non_hungarian_locale_keep_their_contract(self):
        v=client();g=v.globals()
        self.assertEqual(v.eval('L:Text("Uncatalogued local caption","Egyedi felirat")'),'Egyedi felirat')
        for i,(english,_) in enumerate(CASES):
            with self.subTest(case=i):
                g.english=english
                for code in ('enUS','deDE','frFR','ruRU','zhCN'):
                    g.code=code
                    self.assertEqual(v.eval('L:Text(english,"obsolete translation",code)'),v.eval('L:TextID(L.englishIndex[english],code)'))
        self.assertEqual(v.eval('GetLocale()'),'huHU')

    def layout(self):
        v=client()
        self.assertIsNotNone(v.globals().L.FitButton,'Caption layout API must exist')
        v.execute('''
        function widget(width)
         local b={width=width,scripts={}}
         local f={points={},text="Very long Hungarian caption",font="profile font",size=15,wrap=true}
         function f:ClearAllPoints()self.points={}end
         function f:SetPoint(point,parent,relative,x,y)self.points[point]={parent=parent,x=x,y=y}end
         function f:SetWordWrap(value)self.wrap=value end
         function f:SetNonSpaceWrap(value)self.nonspace=value end
         function f:SetJustifyV(value)self.vertical=value end
         function f:GetText()return self.text end
         function f:GetStringWidth()return #self.text*8 end
         function f:GetWidth()
          local left=self.points.LEFT;local right=self.points.RIGHT
          if left and right then return right.parent.width+right.x-left.x end
          return #self.text*8
         end
         function b:GetFontString()return f end
         function b:GetScript(event)return self.scripts[event]end
         function b:SetScript(event,handler)self.scripts[event]=handler end
         function b:IsProtected()return self.protected end
         b.label=f;return b
        end
        GameTooltip={visible=false}
        function GameTooltip:SetOwner(owner)self.owner=owner end
        function GameTooltip:GetOwner()return self.owner end
        function GameTooltip:SetText(text)self.text=text end
        function GameTooltip:Show()self.visible=true end
        function GameTooltip:Hide()self.visible=false end
        ''')
        return v

    def test_caption_bounds_follow_resize_without_changing_text_or_profile_font(self):
        v=self.layout();v.execute('b=widget(100);L:FitButton(b)')
        self.assertEqual(v.eval('b.label:GetWidth()'),92)
        v.execute('b.width=52')
        self.assertEqual(v.eval('b.label:GetWidth()'),44)
        self.assertEqual(v.eval('b.label.text'),'Very long Hungarian caption')
        self.assertEqual(v.eval('b.label.font'),'profile font')
        self.assertEqual(v.eval('b.label.size'),15)
        self.assertFalse(v.eval('b.label.wrap'));self.assertFalse(v.eval('b.label.nonspace'))
        v.execute('b.width=400')
        self.assertEqual(v.eval('b.label:GetWidth()'),392)

    def test_clipped_caption_tooltip_preserves_existing_handlers_and_owner(self):
        v=self.layout();v.execute('b=widget(80);L:FitButton(b);b.scripts.OnEnter(b)')
        self.assertTrue(v.eval('GameTooltip.visible'))
        self.assertEqual(v.eval('GameTooltip.text'),'Very long Hungarian caption')
        v.execute('other={};GameTooltip.owner=other;b.scripts.OnLeave(b)')
        self.assertTrue(v.eval('GameTooltip.visible'))
        v.execute('GameTooltip.owner=b;b.scripts.OnLeave(b)')
        self.assertFalse(v.eval('GameTooltip.visible'))
        v.execute('b.width=400;b.scripts.OnEnter(b)')
        self.assertFalse(v.eval('GameTooltip.visible'))
        v.execute('''
        b.scripts.OnEnter=nil;b.scripts.OnLeave=nil
        L:FitButton(b);enter=b.scripts.OnEnter;leave=b.scripts.OnLeave
        L:FitButton(b)
        assert(b.scripts.OnEnter==enter and b.scripts.OnLeave==leave)
        c=widget(80);handler=function()end;c.scripts.OnEnter=handler
        L:FitButton(c);assert(c.scripts.OnEnter==handler and c.scripts.OnLeave==nil)
        ''')

    def test_protected_and_label_free_buttons_are_untouched(self):
        v=self.layout();v.execute('''
        b=widget(80);b.protected=true;L:FitButton(b)
        assert(next(b.label.points)==nil and next(b.scripts)==nil and b.label.wrap)
        c={GetFontString=function()end};L:FitButton(c);L:FitButton(nil)
        ''')

if __name__=='__main__':unittest.main()
