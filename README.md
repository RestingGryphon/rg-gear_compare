# RG's Simple Gear Compare

A lightweight gear upgrade helper for **WoW Classic Forever** that compares **bag items, Auction House listings, and quest rewards** against what you're wearing — using **class and spec stat weights** — and marks the **highest vendor sell price** quest reward when none is an upgrade.

## Features

- **Class & spec stat weights:** built-in profiles for all 9 Classic classes (auto-detects your spec from talent points, or pick a specific spec under **Options → AddOns → RG's Simple Suite → Simple Gear Compare**).
- **Armor & level aware:** skips unusable armor types (e.g. won't suggest Plate to a Cloth caster or Mail before level 40).
- **Smart 2-slot comparison:** compares rings, trinkets, and dual-wield weapons against the **weaker** equipped slot.
- **Tooltip indicators:** crisp green **`▲ Upgrade (+%)`** or red **`▼ Downgrade (-%)`** line on bags, Auction House, vendors, loot, and chat links.
- **Bag upgrade arrows:** subtle green **`▲`** corner badge on upgrades inside your bags (supports both the combined backpack and classic bags).
- **Quest reward helper:**
  - Highlights the **best upgrade** reward with **`▲ +XX%`**.
  - If **no** reward is an upgrade, automatically marks the one with the **highest vendor sell price** (**`$ 12s 50c`**)!

## Commands

- `/rgc` (or `/gearcompare`) — Open Settings (**Options → AddOns → RG's Simple Suite → Simple Gear Compare**)

## Installation

1. **Recommended:** Run **RG's Addon Sync** (`rg-addon_sync`) to install and automatically keep the full **RG's Simple Suite** up to date.
2. **Manual:** Download this repository as a ZIP, rename the folder to `rg-gear_compare`, and place it inside:
   ```
   World of Warcraft\_forever_\Interface\AddOns\
   ```
3. Restart WoW (or type `/reload` in chat).

## Part of RG's Simple Suite

Lightweight, single-purpose addons by **Resting Gryphon** that collapse neatly under **Options → AddOns → RG's Simple Suite**.

## License

MIT — Copyright (c) 2026 Resting Gryphon
