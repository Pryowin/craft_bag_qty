# Craft Bag Monitor

An Elder Scrolls Online addon that monitors craft bag material quantities and reports when they fall below per-category thresholds.

## Requirements

- [LibAddonMenu-2.0](https://www.esoui.com/downloads/info7-LibAddonMenu.html) (install via Minion or manually)

## Installation

1. Install LibAddonMenu-2.0 if you have not already.
2. Copy the `CraftBagMonitor` folder into your ESO AddOns directory:
   - **Windows:** `Documents/Elder Scrolls Online/live/AddOns/`
   - **Mac:** `Documents/Elder Scrolls Online/live/AddOns/`
3. Enable **Craft Bag Monitor** and **LibAddonMenu-2.0** on the character select AddOns screen.

## Settings

Open **Settings → Add-ons → Craft Bag Monitor** to configure each material category:

| Category | What it covers |
|---|---|
| Cloth | Clothier cloth raw and refined materials |
| Leather | Clothier leather raw and refined materials |
| Blacksmith Metals | Blacksmithing raw and refined metals |
| Jewelry Metals | Jewelry crafting raw, refined, and dust |
| Wood | Woodworking raw and refined materials |
| Runes | Enchanting potency, essence, and aspect runes |
| Alchemy Mats | Reagents, potion bases, and poison bases |
| Provisioning Mats | Cooking ingredients |
| Trait Materials | Weapon and armor traits, plus basic jewelry traits (Health, Stamina, Magicka) |
| Nirnhoned | Nirnhoned trait materials |
| Jewelry Traits (non-basic) | Jewelry traits other than Health, Stamina, and Magicka |
| Style Mats (Standard) | Base-game racial style materials (9 races) |
| Style Mats (Other) | All other style materials |

For each category you can:

- **Enable or disable** monitoring
- Set a **warning threshold** (default: 100)

Settings are saved **per account** (shared across all characters on the account).

## Slash Command

```
/craftqty
```

Lists all monitored materials in the craft bag that are below their category threshold. Output appears in the chat window, grouped by category.

## Example Output

```
[Craft Bag Monitor] Found 3 material(s) below threshold:
[Craft Bag Monitor] Blacksmith Metals:
[Craft Bag Monitor]   Iron Ingots: 45 (threshold: 100)
[Craft Bag Monitor] Runes:
[Craft Bag Monitor]   Jora: 12 (threshold: 50)
```
