# Licensing and attribution

Existing source headers, author credits, license texts and provenance documents remain authoritative for their respective files. This migration does not assign a blanket license to the project or relicense third-party material. Dependencies listed in the README are separate projects unless their files are explicitly bundled.

## Existing license files

- [Mortoizes_Auctions/THIRD_PARTY_AZEROTHCORE_LICENSE.txt](https://github.com/mortoize/Auctions-WOTLK/blob/main/Source/Mortoizes_Auctions/THIRD_PARTY_AZEROTHCORE_LICENSE.txt)

Retain these notices and any file-specific attribution when redistributing the corresponding source or assets.

The beta49 profession-goal import cross-checks numeric recipe spell IDs and learning ranks with the locally installed AckisRecipeList v2.01 profession database (Ackis and contributors). The native craft queue and trainer interface are implemented in Auctions.

The beta53 `DisenchantData.lua` contains generated item eligibility and loot metadata from AzerothCore's `item_template` and `disenchant_loot_template`, revision `a4b1f8a040fa82782b34578bc37293f215d0e908`, under the retained GPL v2 terms. `DISENCHANT_SOURCES.json` records the exact source location, hashes and scope. `Development/import_disenchant.py` reproduces the compressed reference from these pinned SQL inputs. This is reference metadata, not a claim about a particular private realm's loot probabilities.

## Publication scope

The root MIT grant covers original Mortoize work only. Existing component headers, author credits and supplied license texts remain authoritative for their files. Separate runtime dependencies are not claimed as Mortoize code.

Component notice files:
- [Source/Mortoizes_Auctions/THIRD_PARTY_AZEROTHCORE_LICENSE.txt](https://github.com/mortoize/Auctions-WOTLK/blob/main/Source/Mortoizes_Auctions/THIRD_PARTY_AZEROTHCORE_LICENSE.txt)
