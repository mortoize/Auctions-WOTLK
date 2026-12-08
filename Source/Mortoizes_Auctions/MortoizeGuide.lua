-- Generated help index. Body strings are in the optional documentation addon.
local L=_G["Mortoizes_Auctions_DocumentationLocale"]
L.guide={order={"installation","start","search","buy","professions","sell","scan","data","trouble","skillet","disenchant","localization"},locales={}}
L.guideDataAddon="Mortoizes_Auctions_Documentation"
L.guideState="not-ready"
function L:EnsureGuide()
 if self.guideDataReady then self.guideState="ready";return true end
 if self.guideState=="loading"or self.guideState=="error"then return false end
 if InCombatLockdown and InCombatLockdown()then return false end
 self.guideState="loading"
 local ok,reason
 if LoadAddOn then
  local success,value,err=pcall(LoadAddOn,self.guideDataAddon)
  ok=success and value;reason=success and err or value
 end
 if ok and self.guideDataReady then self.guideState="ready";self.guideError=nil;return true end
 self.guideState="error";self.guideError=tostring(reason or"MISSING");return false
end
local function page(code,id,title)
 return setmetatable({title=title},{__index=function(t,key)
  if key~="text"then return end
  if not L:EnsureGuide()then
   return (L.TextID and L:TextID("HELP")or"Help")..": "..L.guideDataAddon.." ("..tostring(L.guideError or"combat")..")"
  end
  local selected=L.guideBodies[code]or{}
  local value=selected[id]or(L.guideBodies.enUS or{})[id]or""
  rawset(t,"text",value);return value
 end})
end
L.guide.locales["enUS"]={
 ["installation"]=page("enUS","installation","Installation and updates"),
 ["start"]=page("enUS","start","Getting started"),
 ["search"]=page("enUS","search","Search and offer list"),
 ["buy"]=page("enUS","buy","Buying and shopping lists"),
 ["professions"]=page("enUS","professions","Professions, crafting and supplies"),
 ["sell"]=page("enUS","sell","Posting and pricing rules"),
 ["scan"]=page("enUS","scan","Scanning and price freshness"),
 ["data"]=page("enUS","data","History, inventory and saved data"),
 ["trouble"]=page("enUS","trouble","Troubleshooting"),
 ["skillet"]=page("enUS","skillet","Optional integrations"),
 ["disenchant"]=page("enUS","disenchant","Disenchant and rule editor"),
 ["localization"]=page("enUS","localization","Languages and the EC guide"),
}
L.guide.locales["huHU"]={
 ["installation"]=page("huHU","installation","Telepítés és frissítés"),
 ["start"]=page("huHU","start","Kezdés és gyors elérés"),
 ["search"]=page("huHU","search","Keresés és ajánlatlista"),
 ["buy"]=page("huHU","buy","Vásárlás és bevásárlólisták"),
 ["professions"]=page("huHU","professions","Szakmapanel, gyártás és beszerzés"),
 ["sell"]=page("huHU","sell","Eladás és árszabályok"),
 ["scan"]=page("huHU","scan","Árkeresés, teljes scan és frissesség"),
 ["data"]=page("huHU","data","Ártörténet, készlet és mentett adatok"),
 ["trouble"]=page("huHU","trouble","Hibakeresés és állapotjelzések"),
 ["skillet"]=page("huHU","skillet","Skillet és egyéb együttműködések"),
 ["disenchant"]=page("huHU","disenchant","Bontás és szabályszerkesztő"),
 ["localization"]=page("huHU","localization","Nyelvek és az EC súgó"),
}
L.guide.locales["deDE"]={
 ["installation"]=page("deDE","installation","Installation und Aktualisierungen"),
 ["start"]=page("deDE","start","Angefangen haben"),
 ["search"]=page("deDE","search","Such- und Angebotsliste"),
 ["buy"]=page("deDE","buy","Kauf- und Einkaufslisten"),
 ["professions"]=page("deDE","professions","Berufe, Handwerk und Zubehör"),
 ["sell"]=page("deDE","sell","Post- und Preisregeln"),
 ["scan"]=page("deDE","scan","Scannen und Preisfrische"),
 ["data"]=page("deDE","data","Historie, Inventar und gespeicherte Daten"),
 ["trouble"]=page("deDE","trouble","Fehlerbehebung"),
 ["skillet"]=page("deDE","skillet","Optionale Integrationen"),
 ["disenchant"]=page("deDE","disenchant","Disenchant und Regel Editor"),
 ["localization"]=page("deDE","localization","Sprachen und der EG-Leitfaden"),
}
L.guide.locales["frFR"]={
 ["installation"]=page("frFR","installation","Installation et mises à jour"),
 ["start"]=page("frFR","start","Commencer"),
 ["search"]=page("frFR","search","Liste de recherche et d'offre"),
 ["buy"]=page("frFR","buy","Listes d'achats et de courses"),
 ["professions"]=page("frFR","professions","Professions, artisanat et fournitures"),
 ["sell"]=page("frFR","sell","Règles d'affichage et de tarification"),
 ["scan"]=page("frFR","scan","Numérisation et fraîcheur des prix"),
 ["data"]=page("frFR","data","Historique, inventaire et données enregistrées"),
 ["trouble"]=page("frFR","trouble","Dépannage"),
 ["skillet"]=page("frFR","skillet","Intégrations facultatives"),
 ["disenchant"]=page("frFR","disenchant","Désenchantement et éditeur de règles"),
 ["localization"]=page("frFR","localization","Les langues et le guide de la CE"),
}
L.guide.locales["esES"]={
 ["installation"]=page("esES","installation","Instalación y actualizaciones"),
 ["start"]=page("esES","start","Comenzar"),
 ["search"]=page("esES","search","Búsqueda y lista de ofertas"),
 ["buy"]=page("esES","buy","Compras y listas de compras"),
 ["professions"]=page("esES","professions","Profesiones, artesanía y suministros"),
 ["sell"]=page("esES","sell","Normas de publicación y fijación de precios"),
 ["scan"]=page("esES","scan","Escaneo y frescura de precios"),
 ["data"]=page("esES","data","Historia, inventario y datos guardados"),
 ["trouble"]=page("esES","trouble","Solución de problemas"),
 ["skillet"]=page("esES","skillet","Integraciones opcionales"),
 ["disenchant"]=page("esES","disenchant","Desencantador y editor de reglas"),
 ["localization"]=page("esES","localization","Idiomas y guía de la CE"),
}
L.guide.locales["esMX"]={
 ["installation"]=page("esMX","installation","Instalación y actualizaciones"),
 ["start"]=page("esMX","start","Comenzar"),
 ["search"]=page("esMX","search","Búsqueda y lista de ofertas"),
 ["buy"]=page("esMX","buy","Compras y listas de compras"),
 ["professions"]=page("esMX","professions","Profesiones, artesanía y suministros"),
 ["sell"]=page("esMX","sell","Normas de publicación y fijación de precios"),
 ["scan"]=page("esMX","scan","Escaneo y frescura de precios"),
 ["data"]=page("esMX","data","Historia, inventario y datos guardados"),
 ["trouble"]=page("esMX","trouble","Solución de problemas"),
 ["skillet"]=page("esMX","skillet","Integraciones opcionales"),
 ["disenchant"]=page("esMX","disenchant","Desencantador y editor de reglas"),
 ["localization"]=page("esMX","localization","Idiomas y guía de la CE"),
}
L.guide.locales["ruRU"]={
 ["installation"]=page("ruRU","installation","Установка и обновления"),
 ["start"]=page("ruRU","start","Начало работы"),
 ["search"]=page("ruRU","search","Поиск и список предложений"),
 ["buy"]=page("ruRU","buy","Списки покупок и покупок"),
 ["professions"]=page("ruRU","professions","Профессии, крафт и припасы"),
 ["sell"]=page("ruRU","sell","Опубликование и правила ценообразования"),
 ["scan"]=page("ruRU","scan","Сканирование и ценовая свежесть"),
 ["data"]=page("ruRU","data","История, инвентаризация и сохраненные данные"),
 ["trouble"]=page("ruRU","trouble","устранение неполадок"),
 ["skillet"]=page("ruRU","skillet","Факультативные интеграции"),
 ["disenchant"]=page("ruRU","disenchant","Разочарование и редактор правил"),
 ["localization"]=page("ruRU","localization","Языки и руководство ЕС"),
}
L.guide.locales["koKR"]={
 ["installation"]=page("koKR","installation","설치 및 업데이트"),
 ["start"]=page("koKR","start","시작하기"),
 ["search"]=page("koKR","search","검색 및 제안 목록"),
 ["buy"]=page("koKR","buy","구매 및 쇼핑 목록"),
 ["professions"]=page("koKR","professions","직업, 기술 및 공급"),
 ["sell"]=page("koKR","sell","게시물 및 가격 규칙"),
 ["scan"]=page("koKR","scan","스캔 및 가격 신선도"),
 ["data"]=page("koKR","data","역사, 재고 및 저장된 자료"),
 ["trouble"]=page("koKR","trouble","관련 링크"),
 ["skillet"]=page("koKR","skillet","옵션 통합"),
 ["disenchant"]=page("koKR","disenchant","Disenchant 및 규칙 편집기"),
 ["localization"]=page("koKR","localization","언어 및 EC 가이드"),
}
L.guide.locales["zhCN"]={
 ["installation"]=page("zhCN","installation","安装和更新"),
 ["start"]=page("zhCN","start","开始"),
 ["search"]=page("zhCN","search","搜索和提供列表"),
 ["buy"]=page("zhCN","buy","购买和购物清单"),
 ["professions"]=page("zhCN","professions","职业、工艺和用品"),
 ["sell"]=page("zhCN","sell","公布和定价规则"),
 ["scan"]=page("zhCN","scan","扫描和价格新鲜度"),
 ["data"]=page("zhCN","data","历史、清单和保存的数据"),
 ["trouble"]=page("zhCN","trouble","解决问题"),
 ["skillet"]=page("zhCN","skillet","可选融合"),
 ["disenchant"]=page("zhCN","disenchant","失望和规则编辑器"),
 ["localization"]=page("zhCN","localization","语文和欧共体指南"),
}
L.guide.locales["zhTW"]={
 ["installation"]=page("zhTW","installation","安裝和更新"),
 ["start"]=page("zhTW","start","開始"),
 ["search"]=page("zhTW","search","搜尋和提供列表"),
 ["buy"]=page("zhTW","buy","購買和購物清單"),
 ["professions"]=page("zhTW","professions","職業、工藝和用品"),
 ["sell"]=page("zhTW","sell","公佈和定價規則"),
 ["scan"]=page("zhTW","scan","掃描和價格新鮮度"),
 ["data"]=page("zhTW","data","歷史、清單和儲存的資料"),
 ["trouble"]=page("zhTW","trouble","解決問題"),
 ["skillet"]=page("zhTW","skillet","可選融合"),
 ["disenchant"]=page("zhTW","disenchant","失望和規則編輯器"),
 ["localization"]=page("zhTW","localization","語文和歐共體指南"),
}
