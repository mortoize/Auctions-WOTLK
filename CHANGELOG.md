## 0.2.9 — 2027-01-02

- Stable release based on 0.2.9-RC1. Includes the tested addon behavior with updated version metadata and installation links.

## 0.2.8-RC1 - 2026-12-17

## 0.2.9-RC1 — 2026-12-26

- Repair audited Hungarian authoring text; preserve original English game names, technical tokens and user/native data.
- Verify actual locale routes in Lua 5.1 and LuaJIT; reject stale reviewed translations and invalid extraction bindings where a catalog is used.
- Native rendering and live raid/server acceptance remain separate.

- Adapt EC navigation and topic pages to ElvUI 7; retain setting owners and operational controls.
- Reviewed core: 2026.12.17-Mortoize-RC4; capability-based fallback. Native acceptance pending.

## 0.2.7-RC1

ElvUI7 cohort adapters and compatibility documentation. Ingame acceptance pending.

## 0.2.5-RC3 - 2026-12-14

Adds mandatory Lua 5.1 and LuaJIT 2.1 compiler checks for installer Lua and inline XML scripts, with separate per-function constant budgets and required compiler backends. Existing gameplay behavior, data ownership and runtime compatibility contracts are preserved. This release carries the accepted compatibility task's build safeguards; no new native raid/server or quantitative performance acceptance is claimed.

## 0.2.5-RC2 - 2026-12-11

Indexes native pending-ledger admission and request-local invoice matching while preserving all pending states, append/yield freshness, transaction ownership and the complete buyer/seller result. Native GetItemInfo calls remain unchanged; dense/unsupported input retains the original scan path. RC release of the previously installed performance candidate PerformanceS41_20261211_1. The user reports that all installed changes look good in game after the S53 deployment. Quantitative native performance and full raid/combat/server acceptance are separate; no blanket FPS or CPU improvement is claimed.

## 0.2.5-RC1 - 2026-12-11

Keeps active bag jobs progressing fairly, publishes native recipe captures atomically, reuses current-view manual requests, indexes optional Skillet aliases and skips redundant sorting of strictly ordered supported book rows. Public synchronous fallbacks, native view controls and transaction-time stock checks remain intact. RC release of the previously installed performance candidate PerformanceS39_20261211_1. The user reports a game test without errors. Quantitative native performance and full raid/combat/server acceptance are separate; no blanket FPS or CPU improvement is claimed.

## 0.2.4 - 2026-12-09

Stable release of the latest maintained 0.2.3-RC8 candidate, with audited documentation and installer metadata. Original-WotLK APIs, storage ownership, protocols and optional capability contracts are preserved; addon release labels may differ. Required interoperability and product regressions are rerun for this release. Native server/raid/render acceptance is documented separately.

## 0.2.3-RC8 (local candidate)

Unified product display colors in configuration, runtime headings and addon labels; preserve original names, locales and profile fonts.

Validation: portable Lua 5.1 and product CI; native-client rendering remains separate.

## 0.2.3-RC7 — 2026-12-09 (local RC)

Hungarian terminology and help corrections; preserve English WoW terms and multilingual aliases. Bound addon-owned button captions without changing the profile font. Existing gameplay/data/protocol contracts remain unchanged. Offline checks and native-client acceptance are separate.

## 0.2.3-RC6 - 2026-12-07 (local, unpublished)



Cold startup retains help chapter metadata; complete help bodies load on first read from an optional addon. All ten languages, saved choices, search and EC help remain supported. Message tables instantiate only on first access per locale. Keep all installer folders together.

## 0.2.3-RC3 — local locale display fix

## 0.2.3-RC5 — 2026-12-07

README and visual identity RC for original WoW 3.3.5a.

- Product-specific gold/blue logo and wordmark, with light/dark artwork and local PNG/SVG assets.
- Centered README header with live CI, prerelease version, client, language, issue and support badges.
- Short features and quick start, direct installer links, ten-language manual navigation and collapsible folder/developer details.
- Existing original screenshots, accepted emblems and upstream credits are retained. The complete logo assets accompany the installable documentation.

This is an RC prerelease. This revision changes documentation, artwork and release-version metadata; gameplay behavior, saved-data schemas and integration ownership are unchanged. Existing localization and searchable EC help are retained. No additional native-client acceptance or live installation is claimed.


## 0.2.3-RC4 — 2026-12-07

Documentation and localization RC for original WoW 3.3.5a.

- Ten selectable UI/help languages: enUS, deDE, frFR, esES, esMX, ruRU, koKR, zhCN, zhTW and huHU; enGB uses enUS. New installations follow the client language and manual choices persist.
- Complete Markdown manuals and chapter-based help inside the native ElvUI /ec tree, with a language selector and cross-chapter search.
- Language names follow the selected UI language and include stable locale codes. This avoids foreign-script-only labels in the selector.
- Addon identities remain unchanged in every language. Hungarian retains English WoW names and established game terminology.
- Buy Me a Coffee support link in the documentation and generated in-game guide: https://buymeacoffee.com/mortoize.
- Existing character/guild data, native client locale, user font settings and integration ownership are preserved. No new automatic financial action is introduced.

This remains an RC prerelease. Additional language catalogs contain machine translation and welcome native-speaker review. Asian-language content requires appropriate font coverage; readable language labels alone do not provide CJK/Hangul glyphs. Native renderer/combat/server acceptance is separate from offline CI. Close WoW, back up your own SavedVariables, install every addon folder from the ZIP, and restart the entire client. Do not copy someone else's WTF files.


Language names follow the selected UI language and include ASCII locale IDs. Addon names and colored version headers retain their original English identity in every locale. No font/profile, GetLocale, protocol or SavedVariables change.

## 0.2.3-RC2 — local documentation packaging

Bundle all public root Markdown referenced by the manual. Repository source/license links remain usable from the installer. Previous unpublished candidate archives are retained. Runtime behavior is unchanged.

# Changelog

## 0.2.3-RC1 — local, unpublished

- Added all original WotLK client locales plus Hungarian, automatic client matching and manual selection.
- Added complete multilingual Markdown guides and EC chapter/search readers.
- Kept native data, player text, original dependencies and English WoW terminology in Hungarian.
- Offline verification and local packages only; no GitHub publication or live deployment.

## 0.2.2-RC3 — 2026-12-06

Publication packaging release: documented source, explicit installer manifest, component notices, portable regression checks and automatic prereleases. Existing gameplay behavior and saved-data ownership are preserved.

# Changelog

## 0.2.2-RC2 — 2026-12-03

RC2 release coordination; runtime behavior remains the validated predecessor behavior. Package: `Mortoizes_Auctions_v0.2.2-RC2.zip`. Validation and release proof: `_Knowledge/RC2Repairs_20261203/REPORT_HU.md` in the canonical collection. This RC2 package is not automatically deployed. Earlier dated reports below retain their original scope.

## 0.2.1-RC1 — 2026-11-30

RC1 promotion after the user reported successful client testing of 0.2.0-beta60. New patch version and package; runtime behavior unchanged. Version identifiers and current release documentation updated. No live deployment; previous versioned archives preserved.

## 2026-11-29 — 0.2.0-beta59



- Fix the first recipe-browser opening from the auction house: UIRect handles a frame without an anchor by returning a centered rectangle using its scaled dimensions, before the native mover, saved profile or companion layout places it.

- Preserve existing coordinates and scale-aware anchor reconstruction when client layout is still pending. Saved ElvUI positions, attachment/detachment and profession lifecycle keep their existing behavior.

- Correct native test primitives to return undefined geometry for unplaced frames. Reproduce the exact UIMovers.lua:29 stack directly from the unchanged beta58 ZIP and add 96 cold-open/geometry checks, included in source and finished-ZIP validation. No live deployment or client rendering validation.



## 2026-11-29 — 0.2.0-beta58



- Start each item selection from its native auction sell-slot maximum, capped only by available stock after reserve. Remove the legacy rule.stack=20 cap from the default proposal, including ammunition with a 1000-item native maximum.

- Keep manual edits until the next selection, explicit Singles mode, custom quantity posting, remainder prices and all existing protections. Preserve legacy stack settings without applying them as the initial cap when native data is available.

- Reproduce beta57's 3456-item/1000-cap case from the released ZIP: 173 auctions at 20. Add 49 regressions covering 3x1000+456, native-vs-cache priority, small stock, reserve, stock growth, manual/single switches, cap values 1/5/20/200/1000 and actual native batch arguments.



## 2026-11-29 — 0.2.0-beta57



- Apply one common input-focus style across both runtime edit factories and all Auctions EC input/range definitions, including multiline editors and slider number boxes. Configure the native caret's 0.5-second blink where supported; use profile fonts and a persistent `76b8e7` active border.

- Restore the actual original/latest profile color and alpha on blur, keyboard/mouse disable, hide and pooled reuse. Keep native backgrounds below input, multiline borders around the viewport, and native text/cursor/selection/Enter/Escape behavior.

- Isolate EC styles in dedicated native-widget pools. Compose item-link/skill focus callbacks with common hooks; retain read-only/all-stock quantity locks and existing UI actions.

- Add 200 native-widget/model checks covering 43 runtime editors, 18 EC text definitions (3 multiline) and 15 numeric ranges; repeat from the finished ZIP. Full existing regressions retained. No live deployment or native C render/taint verification.



## 2026-11-29 — 0.2.0-beta56



- Add the native ElvUI **Post all** checkbox to Sell, enabled on every new item selection. Compute stack/auction counts from all available stock after the saved reserve. Keep Stacks/Singles and custom quantity posting.

- Include a partial final stack with proportional bid/buyout and a complete deposit preview. Split over 1000 auctions into bounded native batches. Freeze the clicked quantity and retain uniform ledger entries for correct invoice stack sizes.

- Require native acknowledgment and matching bag consumption before continuing. Reload only the exact item variant, recheck reserve/deposit/cursor, and support Stop, AH/combat/foreign-action interruption, temporary item locks and no-retry timeouts. Preserve manual price basis and explicit bid behavior.

- Add end-to-end all-stock, remainder, reserve, pricing, cancellation and failure regressions, retain manual posting tests, and update HU/EN EC help. No live installation or client validation.



## 2026-11-29 — 0.2.0-beta55



- Replace three minimap frames with one original transparent auction-hammer texture in the shared gold/blue style. Left recipes, Right guide, Middle/Shift+Left Disenchant, Ctrl+Left help, Alt+Left layout options; combined modifiers and drag clicks are inert.

- Add native ElvUI profile position anchors, focused move controls, centering/reset and an inert closed-AH preview. Preserve Blizzard AH lifetime, native sell state and saved placement across panel-manager reflow. Respect Carbonite dock ownership and restore the native launcher anchor on release.

- Share one attached companion slot across recipes, guide and Disenchant. Prefer right/left with scale-aware spacing, then foreground placement without forced font shrink. Chain buttons detach/reattach and expose independent movers. Presentation replacement preserves profession, queue, selection and pending disenchant; explicit close remains distinct. Combat deferral invalidates requests when their AH/profession closes.

- Retain the optional native ElvUI bag-header Disenchant button with an independent toggle and migrate legacy placement preferences. Keep all commands, craft/trainer/shopping, bank/vendor and secure Disenchant flows. Rewrite affected HU/EN help chapters and add the EC layout page.

- Exercise complete installed Movers.lua/Config.lua and original 3.3.5 UIParent.lua with primitive widgets, alongside existing regressions and ZIP verification. No live install or game-client validation.



## 2026-11-27 — 0.2.0-beta54



- Only show technically disenchantable items meeting the character's skill, active rules and protections. Exclude unrelated materials, gems, unknown items and unavailable sources.

- Prepare the secure spell and exact bag-slot target before clicking; revalidate before inherited OnClick and clear after PostClick. Show busy/native-error/no-start states. Automatically select and reveal the next item after confirmed cast and loot, without automatic casts.

- Add a separate disenchant minimap shortcut and optional ElvUI bag-header button. Offer minimap, bag, both and hidden placement; restore native search geometry and retain fallback access when bags are unavailable.

- Put Delete rule beside the rule selector, allow deleting the last rule and safely recreate a disabled rule from an empty list.

- Rewrite all ten HU/EN help chapters. Populate the Help tree parent so it is readable without first selecting a leaf. Test actual AceConfigDialog-ElvUI rendering and reproduce the released empty-parent defect.



## 2026-11-27 — 0.2.0-beta53



- Reuse and revalidate the current native offer page for purchases and shopping queues. Restore compatible query/page hints before neighboring pages and exhaustive fallback. Keep list invalidation separate from purchase acknowledgment; wait for confirmed identical occurrences to disappear before reuse.

- Reduce purchase planning to the cheapest necessary occurrences of each stack size, preserve source-order ties and use bounded cooperative work slices.

- Add a character-local disenchant preview, quality/type/level/binding/bag/bank rules, explicit allow/never lists, keep quantities, equipment-set and craft-queue protection. Require a secure click for each cast; coordinate bank transfers with queue supplies and accept only observed own material loot.

- Share native ElvUI skins, profile fonts and gold/blue roles across auction and profession controls. Embed the HU/EN searchable chapter-tree help in ElvUI configuration.

- Preserve recipe navigation, skill goals, queue shopping, bank/merchant supplies, optional integrations, bid/posting behavior and saved data. Native client and Warmane performance/taint checks remain pending.



## 2026-11-25 — 0.2.0-beta52



- Allow dragging the recipe browser while a profession is open. Both the profession and minimap entry points restore its last drop position, including after returning from settings.



## 2026-11-25 — 0.2.0-beta51



- Route supported profession openings to the Auctions panel before Blizzard or Skillet presents a window. Preserve linked profession views, native close handling and standalone cached browsing.

- Use the ElvUI profile font, backdrop and accent, native close texture and a skill progress bar. Back and queue controls have localized text labels.

- Split the workshop settings into four tabs. Each setting has its own row. Opening options suspends the workshop until configuration closes or the profession session ends.



## 2026-11-25 — 0.2.0-beta50



- Added recipe sorting, product and reagent notes, recipe navigation with history, chat links and inventory breakdowns. Added rendering and sorting extensions for the Auctions workshop.

- Added component reservation, queue-all, clear and live queue shopping targets. Auction quotes and purchase clicks revalidate queued demand.

- Added realm-wide queue shortages, bag-confirmed bank withdrawals and merchant purchases, and optional Bagnon Forever inventory display.



## 2026-11-25 — 0.2.0-beta49



Added the native profession workshop, manual and goal-driven crafting, two minimap launchers, compact guide and trainer purchasing. Repaired profession switching in the goal picker and excluded technical spells such as Arcane Dust.



## 2026-11-25 — 0.2.0-beta48



Added per-character skill and recipe goals for profession shopping, capped route estimates, teaching-item sourcing and live purchase invalidation. The recipe selector covers 14 Wrath profession skill lines. Switched farm and profession navigation to the Carbonite Revisited beta3 owner API and corrected two Argent Tournament spawns.



## 2026-11-24 — Development source migration



- Established the GitHub-ready source repository from the current `0.2.0-beta47` working tree.

- Added repository documentation, Git ignore/attribute rules and editor defaults.

- Preserved runtime source bytes, assets, original release notes and existing attribution.

- No addon release or runtime change was made by this migration.



Earlier release history remains in the original documentation under `Source/`.



## 2026-11-24 — Tests included



Moved existing development tests and helpers beside Source, retained compatibility paths, documented prerequisites and excluded large local-only research inputs from Git.


## 0.2.0-beta60 — 2026-11-30

Collection audit repairs and install-only runtime packaging. Data ownership and prior archives preserved; see the collection repair report for exact behavior and verification.

## 0.2.6-RC1 development candidate

Bounded content-based numeric route-count decoding; original costs/stock/choices and errors preserved.

`python -X utf8 -B Development/test_luajit_runtime.py` checks actual runtime code against frozen previous behavior in real Lua5.1/LuaJIT, including optional module absence. `LUAJIT_KERNEL_ARCHIVE` selects actual installer bytes. Full publication CI remains required; no native WoW/FPS acceptance claimed.


## 0.2.6-RC2

Accepted first-pass Lua 5.1/LuaJIT behavior is unchanged. Refresh installer download links and accepted-state release metadata; previous immutable RC package is retained.
