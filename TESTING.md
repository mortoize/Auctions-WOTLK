# Testing

Python 3.13 and the Lupa Lua 5.1 backend are used for portable checks.

```text
python -m pip install -r requirements-ci.txt
python Development/publication.py dependencies
python Development/publication.py ci
```

CI checks explicit publication inputs, installer roots, original-client TOCs, XML closure, Lua 5.1 syntax, deterministic/immutable archives and the behavioral commands declared in release-manifest.json. Cross-addon inputs are pinned by commit. Dependencies are checked out beside this repository under their canonical addon names.

Historical/native suites may additionally need the original WotLK ElvUI/FrameXML, old archives or private external data; these inputs are not bundled. Native UI cursor/render, protected combat behavior, cold login and raid/FPS acceptance remain separate checks. The publication workflow does not claim these from mocks.

Public CI runs test_public_runtime.py: domain, profession, purchase and widget-model scenarios. The historical run_tests.py additionally requires local FrameXML, installed ElvUI, Skillet and old release fixtures; it is a separate native-body acceptance suite and is not reported as public CI coverage.

Local performance RC: `python -B -m unittest discover -s Development -p test_lazy_documentation.py` proves cold metadata-only help, ten-language content and package failure/combat states. Additional behavior suites are listed in release-manifest.json. No native render/FPS/taint/server acceptance is inferred.

## Required interoperability regressions and independent releases

`python Development/regression.py` runs affected installer-to-installer contracts first, then this product's declared regressions. `publication.py ci` uses the same runner before packaging. `--integration-only` runs only the affected integration baseline. Missing/failed/skipped/empty checks block; successful evidence is bound to the exact candidate addon/ZIP, selected peers and architecture. The publisher validates it before release-service access.

Compatibility depends on API/capability/data contracts, never equality of addon release labels. `integration-lock.json` hashes are reproducible test inputs, not runtime version requirements. Each release tests its own affected routes against the reviewed peer installers; unrelated addons are not fetched or required to pass their separate product regressions. Producers and consumers can be developed/released independently while incompatible protocol/schema changes still fail. The candidate's own root/dependency/SavedVariables scopes must match `integration-architecture.json`; historical peer TOCs need not equal a newer architecture snapshot.

`python Development/release_integration.py --all-contracts` audits the complete16-product reference cohort. `--cohort map.json` audits16 explicit local candidate ZIPs. Complete audits do not certify a single-addon release. External Cell changes are tested with the actual scoped source in their repair report; unrelated own releases do not depend on Cell release labels.

All16 own products and their internal modules/storage/communication/absence decisions are documented in the maintained `D:/WotLK/Addons/_Knowledge/ADDON_ARCHITECTURE.md` and the checked-in machine architecture. Changed contracts require updates to the affected product's contract snapshot, the canonical architecture and actual producer/consumer, partner absence and recovery tests. Explicit RUIS presentation adapters and MRC private paladin hand-back remain the only documented task takeovers; no implicit foreign SavedVariables writes.

Shared InspectData snapshots/metrics reach GRM without a second inspect or foreign native talent read. Fresh GUID/class/snapshot identity, complete/reliable active talents, inactive tuple preservation, stable gear, combat/native permissions/opt-in/note ACK still apply. Ready Check's response window is mandatory even with legacy settings. RaidFails packs use payload ABI1 plus full catalog validation, not matching RC numbers. Native raid/UI/font/caret/combat/taint/server ACK/FPS/Swatter acceptance remains separate from offline PASS.


PerformanceS34 B17 job prerequisite: test_job_progress.py uses the complete
portable actual TOC/native BAG_UPDATE -> SnapshotBags/visibility/profession
callbacks. AUCTIONS_TEST_SOURCE/AUCTIONS_TEST_ARCHIVE select exact main source
or installer; no installed-game/test script imports. Bags finish the active
coroutine, coalescing one latest followup; all other keyed jobs retain latest
selection replacement. Ready keys rotate across budget-limited resumes; new keys
added during a resume wait until next tick; existing ready keys retain latest
replacement at service. Native direct cancellation and
replacement/error ownership, callback type errors and weak cancellation are
covered. Existing full Tick prework/render/driver/native stock semantics remain.
The jobs time budget does not preempt a single resume or include earlier native
pricing/browser/scan/mail callbacks. Native recipecapture and GRM/DataStore
collector questions are separate open B17 parts; native StabilityMonitor and
raid/combat/ACK/render/latency acceptance remains separate from offline PASS.


PerformanceS35 extends test_job_progress.py with the actual active AH profession
view under a continuous bags stream. Profession work captures the bags owner at
first service, waits for that exact coroutine, and cannot be held by future dirty
batches. Existing ready work and native transaction-time synchronous stock/quote
guards remain. This is a separate B17 consumer closure; native recipecapture and
GRM/DataStore collector questions still require independent analysis/tests.


PerformanceS36 adds test_native_capture.py using the actual public full TOC,
native event frame, secure setter hooks and Core coroutine scheduler. It asserts
private atomic publication, all native recipe fields/caps/aliases/invalid rows,
filter/header/search/session/link/rank/row/getter/book identity and reentry,
close/error/cancellation lifetime, exact synchronous fallback and recipe book ->
catalog/materials/live CraftQueue. AUCTIONS_TEST_SOURCE/AUCTIONS_TEST_ARCHIVE
bind source or candidate ZIP. No installed game imports. Existing Reading catalog
entry supplies ten-language pending status; generated translations are unchanged.
Other direct manual capture callers and GRM/DataStore collector overlap remain
open B17 parts. Native final sort/render/call costs are measured separately in
the local evidence; no hard 2ms/native FPS/heap/latency claim.


PerformanceS37 test_manual_recipe_capture.py exercises each actual own manual
button/open route: picker, workspace reopen, Rescan, guide Refresh and professions
Refresh. Private atomic native work updates current consumers and keeps later
route/manual-skill/hide changes; no old-view callback. Current work coalesces;
native close/source/reentry cancellation and unknown/missing/closed synchronous
fallback/default public return are retained. The original15 native and18 job
methods stay required. Explicit optional Skillet adapter/final render/collectors
and native StabilityMonitor remain separate; this closes own manual native
entry scheduling under known original native capabilities only.


PerformanceS38 test_skillet_capture.py compares complete own adapter books with
the frozen own S37 callback (tests/skillet_capture_before.lua), using a public
capability-shaped provider. Native/cold/3000stored/5000visited boundaries,
direct-ID precedence, ambiguous live pairs after insertion, incremental index,
profession/name/output/enchant partitions, invalid decode/yield/reagents,
metatable fallback, native COW invalidation and temporary index lifetime are
covered. AUCTIONS_TEST_SOURCE/AUCTIONS_TEST_ARCHIVE select actual source/ZIP.
This tests the own bridge contract; actual native Skillet runtime, final
sort/render and StabilityMonitor acceptance remain separate.


PerformanceS39 test_recipe_sort.py uses the complete public runtime and exact
frozen own S38 sorter/dependencies. Comparison work for strictly sorted book
rows, all seven modes/directions/missing-info/return/callback order, ties,
empty/singleton/sparse/mixed/nonfinite/object/metatable/protectedfalse inputs,
current table.sort/public wrapper behavior, full native picker and weak row
lifetime are covered. test_skillet_capture.py additionally proves protected
__metatable=false dynamic alias reads against the original frozen own adapter.
The first-catalog-sort-removal experiment was rejected because native getter
and external sortKey callback order changed. Actual public catalog unchanged.
Native StabilityMonitor/client/provider/CPU/heap/render acceptance is separate.

PerformanceS40 B18 pending admission prerequisite: test_pending_admission.py loads the actual full TOC via the existing source/ZIP selectors. It covers every NewEntry state at199/200, final appended state/reentrant Changed, real FinishTrade and PostAll callbacks, mail-yield/native trade completion, maintenance mail ownership/expiry/atomic summaries, Purge/InitStorage/db/ledger/length changes and old-graph collection, legacy protected-false/metatable/sparse/overridden iterator fallback, invalid fields error/serial behavior and instruction-bounded confirmed batches. Only owned ledger state transitions invalidate the private RAM counter; persistent data and all financial caps remain. Invoice candidate scans remain a separate B18 step, with native StabilityMonitor and raid/combat/server acceptance still pending.

PerformanceS41 B18 test_invoice_matching.py exercises the actual full TOC and exact source/ZIP Mail against the frozen owned S40 body. It verifies all-state/key/count/character buyer guards, seller price/minBid/remaining-stack/fees, ambiguous and high-water/replay behavior, native PostAll and appended entries, metadata absence/recovery/provider and yield boundaries, bound-iterator fallback under source handover, cap/recovery/errors, unsupported legacy/sparse/overcap/custom owners and cancelled graph collection. Every relevant GetItemInfo query remains live, including secure-marked post-hooks: issecurevariable proves taint status, not absence of hooks. The rejected positive-name-cache experiment and its failing regression are retained in local evidence. A real Lua51 C-query fixture (string.upper as first-return provider) proves exact coroutine-scoped call counts; it is not native WoW performance evidence. Candidate work instruction checks attach to the actual mail coroutine. Matching builds the coarse position index during the first real scan, retains all pending states and refreshes append-only tails; native mutable eligibility is read for every hit. No saved schema/protocol/financial owner change. Native CPU/heap/latency/auction/mail/combat/ACK acceptance is separate.

Fewer than8new invoice occurrences keep native direct traversal to avoid index setup on small jobs. Dense candidate buckets also use inline native traversal, with deferred tail indexing; sparse buckets keep ordered positions. Handover/append/PostAll cases deliberately use10occurrences and sparse ledgers, so they exercise the indexed branch. Protected-false dynamic price getters prove the unsupported-row fallback. Work counters/hooks attach to the mail coroutine, not just its dispatcher. Exact financial books, intermediate lookup context, callback order/count and metadata recovery remain primary.

Required compiler compatibility: the exact installer payload and inline XML scripts are checked by both pinned Lupa Lua 5.1 and LuaJIT 2.1 backends. Missing backends fail validation. Every LuaJIT function has a separate GC/numeric constant budget of 32768. Run `python -B -m unittest discover -s Development -p test_lua_compat.py` for the focused publisher regression. Native acceptance on both game clients remains separate.

## 0.2.6-RC1 development candidate

Bounded content-based numeric route-count decoding; original costs/stock/choices and errors preserved.

`python -X utf8 -B Development/test_luajit_runtime.py` checks actual runtime code against frozen previous behavior in real Lua5.1/LuaJIT, including optional module absence. `LUAJIT_KERNEL_ARCHIVE` selects actual installer bytes. Full publication CI remains required; no native WoW/FPS acceptance claimed.

## Hungarian localization review — 2026-12-26

Run `python -X utf8 -B -m unittest discover -s Development -p test_hungarian_review.py`. Both Lua 5.1 and LuaJIT backends are mandatory. The tests execute actual locale selection and presentation functions; native rendering/raid acceptance remains separate. Set `HU_LOCALIZATION_ARCHIVE` to the actual installer ZIP to verify its locale code against the reviewed source oracle. The compiler validates `docs/hungarian-review.json` before generating output; stale cache values and excluded data/native-alias bindings fail closed. Update reviewed values only after source, meaning and call-site review, never by copying a failing catalog into the oracle.
