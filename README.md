<div align="center">

# Mortoize's Auctions

[![CI](https://github.com/mortoize/Auctions-WOTLK/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/mortoize/Auctions-WOTLK/actions/workflows/ci.yml) [![RC release](https://img.shields.io/github/v/release/mortoize/Auctions-WOTLK?include_prereleases&sort=semver&label=release&style=flat)](https://github.com/mortoize/Auctions-WOTLK/releases) [![Original WoW 3.3.5a](https://img.shields.io/badge/WoW-3.3.5a-d7b56d?style=flat)](#install-and-update) [![Ten languages](https://img.shields.io/badge/languages-10-76b8e7?style=flat)](#documentation-and-languages)

[![GitHub issues](https://img.shields.io/github/issues/mortoize/Auctions-WOTLK?style=flat)](https://github.com/mortoize/Auctions-WOTLK/issues) [![Buy Me a Coffee](https://img.shields.io/badge/Buy_Me_a_Coffee-support-ffdd00?style=flat&logo=buymeacoffee&logoColor=000)](https://buymeacoffee.com/mortoize)

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/branding/logo-dark.png">
  <source media="(prefers-color-scheme: light)" srcset="docs/branding/logo-light.png">
  <img src="docs/branding/logo-light.png" alt="Mortoize&#x27;s Auctions logo" width="720">
</picture>

**Plan Auction House searches, shopping, profession supplies and posting from a focused workspace.**

[Download RC](https://github.com/mortoize/Auctions-WOTLK/releases/download/v0.2.3-RC5/Auctions-WOTLK-0.2.3-RC5.zip) · [Documentation](docs/README.md) · [Report an issue](https://github.com/mortoize/Auctions-WOTLK/issues) · [Support development](https://buymeacoffee.com/mortoize)

[Features](#features) · [Quick start](#quick-start) · [Install](#install-and-update) · [Languages](#documentation-and-languages) · [Help](#help-and-support)

</div>

## Features

- Search offers and review a readable results list.
- Maintain shopping lists and profession-supply goals.
- Inspect scan freshness and observed market history.
- Configure supported posting, pricing and disenchant rules.
- Keep purchase and posting operations under explicit player control.

## Quick start

1. Visit an Auction House and open the addon's Auction House workspace.
2. Review search results, quantities and the freshness of the observed prices.
3. Confirm the intended offer or posting operation through its controls.

## Install and update

**Original World of Warcraft 3.3.5a · build 12340 · Interface 30300 · Lua 5.1.**

<!-- installer-download:start -->
**Download the installable ZIP:** [Auctions-WOTLK-0.2.3-RC5.zip](https://github.com/mortoize/Auctions-WOTLK/releases/download/v0.2.3-RC5/Auctions-WOTLK-0.2.3-RC5.zip)

Current version: **0.2.3-RC5** — RC prerelease. [Release notes and SHA256 checksums](https://github.com/mortoize/Auctions-WOTLK/releases/tag/v0.2.3-RC5). Use this installer; GitHub's automatic **Source code (zip)** archive is the development checkout.
<!-- installer-download:end -->

Close WoW completely, extract every addon folder from the ZIP directly into `Interface/AddOns`, enable the addon and its dependencies, then restart the entire client. Keep your own WTF/SavedVariables when updating.

Required dependencies: **ElvUI**. Install their matching original-WotLK versions separately.

<details>
<summary>Included addon folders</summary>

- `Mortoizes_Auctions`

</details>

## Documentation and languages

[English](docs/enUS/README.md) · [Magyar](docs/huHU/README.md) · [Deutsch](docs/deDE/README.md) · [Français](docs/frFR/README.md) · [Español (España)](docs/esES/README.md) · [Español (Latinoamérica)](docs/esMX/README.md) · [Русский](docs/ruRU/README.md) · [한국어](docs/koKR/README.md) · [简体中文](docs/zhCN/README.md) · [繁體中文](docs/zhTW/README.md)

Read the [complete manual index](docs/README.md) for settings, examples and troubleshooting. Fresh installations follow the original client language; enGB uses enUS. A manual selection is saved. Hungarian keeps English WoW names and terminology. Additional language catalogs include machine translation; native-speaker review is welcome. CJK/Hangul content requires suitable in-game font coverage.

Open `/ec` → this addon → **Help** for the menu-based guide, language selector and search. The guide stays inside the native ElvUI configuration tree.

## Integrations

Required: ElvUI. Carbonite Revisited and the documented profession/Skillet hooks are optional. Closed Auction House windows and stale observations cannot provide a live market quote.

## Help and support

[Report a reproducible issue](https://github.com/mortoize/Auctions-WOTLK/issues) with the addon version, steps and a focused Lua error. See [SUPPORT.md](SUPPORT.md) and [CONTRIBUTING.md](CONTRIBUTING.md) for reporting and translation contributions.

If the addons help you, [Buy Me a Coffee](https://buymeacoffee.com/mortoize) supports their development. Donations are optional.

<details>
<summary>For developers: source layout and validation</summary>

Runtime sources are in `Source/`; portable test/build helpers are in `Development/`. See [TESTING.md](TESTING.md), [CHANGELOG.md](CHANGELOG.md) and [the visual identity assets](docs/branding/README.md).

CI checks original Lua 5.1, the explicit TOC/XML/asset manifest and selected behavioral regressions. Its badge shows workflow status; native rendering, combat/taint and server/raid acceptance are separate checks.

</details>

## Credits and licenses

Original Mortoize code, publication tooling and new artwork use MIT. Inherited code, data, fonts, media and bundled libraries retain their own terms. See [LICENSE](LICENSE) and [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).

### Local performance RC 0.2.3-RC6

This local candidate is not published to GitHub. Install every folder from the installer ZIP, including the optional `Mortoizes_Auctions_Documentation` folder. Help content loads on first reading; chapter names remain available in the ElvUI tree. All ten languages and saved choices are preserved. Keep existing WTF/SavedVariables. A full client restart discovers the added data folders. Offline checks do not replace native client acceptance.
