# BB's Hit List

[![Join our Discord](https://img.shields.io/badge/Discord-Join%20our%20Discord-5865F2?style=for-the-badge&logo=discord&logoColor=white)](https://discord.gg/2e2tkJx5k5)
[![Get it on CurseForge](https://img.shields.io/badge/CurseForge-BB%27s%20Hit%20List-F16436?style=for-the-badge&logo=curseforge&logoColor=white)](https://www.curseforge.com/wow/addons/bbs-hit-list)
[![Latest release](https://img.shields.io/github/v/release/GREYsaurus/BBsHitList?style=for-the-badge&label=Latest)](https://github.com/GREYsaurus/BBsHitList/releases/latest)

**Join our Discord: [discord.gg/2e2tkJx5k5](https://discord.gg/2e2tkJx5k5)** for bug reports,
ideas, help and release notes. It's the Grey's Addons server, shared with BB's Tour Guide,
Buff-o-Matic and Easy Pet Moves.
In game: the blurple **Discord** button in the checklist's title bar, or `/bbhl discord`.

A lightweight checklist of rare mobs for WoW: Forever. Lists rares by zone, tracks which
ones you've killed (detected automatically or marked by hand), and sets TomTom waypoints.
It doesn't put pins or markers on the world map or minimap. Its only map element is an
optional minimap button.

## Installing

Install it in one of these ways:

- **CurseForge (recommended):** install **BB's Hit List** with the CurseForge app, or
  download it from its [CurseForge page](https://www.curseforge.com/wow/addons/bbs-hit-list).
  The app keeps it up to date.
- **GitHub:** download the zip from the
  [latest release](https://github.com/GREYsaurus/BBsHitList/releases/latest) and extract it
  into your WoW: Forever `Interface\AddOns` folder. You should end up with
  `AddOns\BBsHitList\BBsHitList.toc`.

Then restart the game. After an update that only changes `.lua` files, `/reload` is enough.
New images or `.toc` changes need a full restart.

## Bugs, ideas and help

- **Discord:** [discord.gg/2e2tkJx5k5](https://discord.gg/2e2tkJx5k5) is the main place for
  bug reports (#bug-reports), ideas (#suggestions), questions (#help) and release notes
  (#announcements). Pick the **BB's Hit List** tag on your post.
- **Reporting a bug:** name the rare and its zone (hover its row to see the NPC ID), say what
  went wrong, and whether Questie is installed. For a missing rare, target it, type
  `/bbhl discovered` and paste the line it prints. Paste any Lua error in full.
- A [GitHub issue](https://github.com/GREYsaurus/BBsHitList/issues) or a CurseForge comment
  works too.
- The first time you log in with this version, a window announces the Discord once. After
  that, the link is on the **Discord** button in the title bar and in `/bbhl discord`. If
  BB's Tour Guide is installed, this window doesn't appear, because BB's Tour Guide already
  shows one for the same server.

## Minimap button

The button shows the BB's Hit List logo in a red ring on the minimap edge. Hover it to see your kill count.

- Left-click opens or closes the checklist.
- Right-click turns **Hide killed** on or off.
- Drag it to move it around the minimap edge.
- `/bbhl minimap` hides it or shows it again.

## Playing with a controller

Open the checklist with a controller in any of these ways:

- **Bind a button:** go to **Key Bindings → AddOns → BB's Hit List** and assign a button to
  **Open / close the checklist**.
- **Minimap button:** point the soft cursor at it and press A.
- **Chat:** type `/bbhl`.

When you're using Forever's controller UI, the window turns on controller controls
automatically. The selected row is highlighted with an accent bar, its tooltip appears
beside the window, and a button guide shows along the bottom.

| Button | Action |
|---|---|
| D-pad up / down | Move the selection (hold to scroll) |
| D-pad left / right | Collapse / expand the selected zone |
| LB / RB | Jump to the previous / next zone |
| A | Zone: collapse or expand. Rare: set a waypoint |
| X | Mark as killed / unmark |
| Y | Hide killed on/off |
| Back (View) | Current zone on/off |
| B | Close the window (or leave the search box) |

On a PlayStation controller, A = Cross, B = Circle, X = Square, Y = Triangle,
LB/RB = L1/R1, and Back = Share/Create.

- The sticks keep working while the window is open, so you can still move. Pointing the
  soft cursor at a row selects it. Pressing A on **Hide killed**, **Current zone**,
  **Discord** or the **×** clicks that button.
- **In combat** the window gives your buttons back to your abilities, and the button
  guide reads "Controller controls are paused during combat". They come back when
  combat ends. If the game won't release them in time, the window closes instead.
- Buttons the checklist doesn't use are passed through to the game wherever the client
  allows it.

## Dependencies (all optional)

- **Questie** + **QuestieDB** (recommended). Rare data is read from them at runtime. Without
  them you get a smaller built-in list (`Data.lua`) and the window header reads
  "Questie not found – using built-in list".
- **TomTom** (recommended). Left-clicking a rare sets a TomTom waypoint. Without TomTom,
  the click prints the coordinates to chat instead.

## Commands

| Command | What it does |
|---|---|
| `/bbhl` or `/hitlist` | Toggle the window (Escape also closes it) |
| `/bbhl rescan` | Rescan the Questie database |
| `/bbhl discovered` | List rares you found in-game that aren't in the data, as ready-to-paste Data.lua lines |
| `/bbhl questsnap` | Save a snapshot of completed quest IDs |
| `/bbhl questdiff` | Print quest IDs completed since the snapshot |
| `/bbhl reset` | Reset the window position and size |
| `/bbhl minimap` | Show or hide the minimap button |
| `/bbhl discord` | Show the Discord invite link, ready to copy |
| `/bbhl help` | Show the command list |

## Using the window

Open it with `/bbhl`, `/hitlist`, the minimap button, or a key binding
(**Key Bindings → AddOns → BB's Hit List**). Drag the title bar to move it and
the bottom-right corner to resize it. Escape closes it.

### Layout

- **Header:** the title, a blurple **Discord** button, your total kills (e.g. `12 / 400 killed`), and a close button.
- **Toolbar:** a search box, plus the **Hide killed** and **Current zone** toggles.
  A toggle is highlighted while it's on.
- **Status line:** where the data came from, e.g. `Questie 12.16.0 / QuestieDB 1.1.7 · 400 rares`,
  or `Questie not found – using built-in list`.
- **Columns:** Rare · Level · Type · Coords · Killed.

### Zones

- Rares are grouped by zone. Each zone header shows killed / total for that zone.
- **The zone you're in is always listed first** and marked "· you are here". The list
  re-sorts when you change zones. Inside a city or sub-zone, the surrounding zone counts.
- The other zones are sorted by level, using each zone's lowest-level rare. Rares within a
  zone are sorted by level.
- Click a zone header to collapse or expand it. Searching shows every matching zone
  expanded.

### Rows

- **Coords** shows the first known spawn. Hover the row to see all of them.
- **Killed** shows the local date and time of your kill. Killed rows are dimmed and get a
  check mark. A bright check means the kill was detected automatically; a dim check means
  you marked it by hand.
- A small dot after a name means the rare was discovered in-game and isn't in the data
  source.
- **Left-click** a rare to set a TomTom waypoint. If you're in that rare's zone, it picks
  the nearest spawn; otherwise it uses the first one.
- **Right-click** a rare for **Mark as killed (before install)**, **Unmark**, and
  **Set waypoint**.
- **Hover** a rare to see its level, type, zone, NPC ID, all known spawns, kill time, and
  whether the kill was detected or marked by hand.

### Filters

- **Search** matches rare names and zone names.
- **Hide killed** hides rares you've killed.
- **Current zone** shows only rares with a spawn on the map you're on.

## Kill detection

Kills are recorded automatically, and each kill prints a short line to chat. There are two
ways the addon notices a kill:

- **Combat log** (when the client allows addons to read it). A kill counts when you or
  someone in your party or raid gets the killing blow on a listed rare. It also counts if the
  rare dies within three minutes of you or your pet damaging it.
- **Your target** (always on). If you or your pet were on a listed rare's threat list, and
  it's then seen dead and not tagged by someone else, it counts as your kill. This works
  through your target, focus and mouseover, so keep the rare targeted while you kill it.

Some WoW: Forever clients don't let addons read the combat log. In that case the addon
relies on the target method alone. It prints this note once, the first time you log in:
"Combat log isn't available on this client; kills are detected from your target instead."

If a kill is missed, right-click the rare and choose **Mark as killed (before install)**.
It works for any kill, not just ones from before you installed the addon.

## How data works

- On first login with Questie, the addon waits for Questie to finish loading
  (`Questie.API.RegisterOnReady`). Then it scans QuestieDB's NPCs for rank Rare (4) or
  Rare Elite (2), spreading the work over frames. The result is cached in
  `BBsHitListDB`. It only rescans when the Questie or QuestieDB version changes, or when
  you run `/bbhl rescan`.
- Kills are stored per character in `BBsHitListCharDB`, keyed by NPC ID. They survive
  switching between Questie data and the built-in list.
- When you target or mouse over a rare that isn't on the list, it's announced in chat,
  saved, and added to the checklist as "discovered".

## Adding rares to Data.lua

1. Target the rare in-game (it's auto-discovered), then run `/bbhl discovered`.
2. Copy the printed line into `Data.lua`, inside `ns.FallbackData = { ... }`:

   ```lua
   { npcID = 1234, name = "Some Rare", minLevel = 30, maxLevel = 30, classification = "rare", zone = "Duskwood", uiMapID = 1431, spawns = { { 45.2, 61.8 } }, verified = false },
   ```

   - `classification`: `"rare"` or `"rareelite"`
   - `spawns`: one or more `{ x, y }` pairs, coordinates 0–100
   - `verified`: set it to `true` once you've confirmed the details
3. `/reload`.

The built-in list's NPC IDs, names, levels and ranks were checked against QuestieDB.
Its coordinates are approximate (one representative point per rare).

## Files

| File | Contents |
|---|---|
| `BBsHitList.toc` | Addon metadata, optional dependencies, saved variables |
| `Core.lua` | Saved variables, kill detection, discovered rares, waypoints, slash commands |
| `QuestieSource.lua` | The only file that reads Questie / QuestieDB: scanning and caching |
| `Data.lua` | Built-in fallback rare list |
| `UI.lua` | The checklist window, rows, tooltips, filters, right-click menu |
| `Gamepad.lua` | Controller navigation for the checklist window |
| `MinimapButton.lua` | The minimap button |
| `Discord.lua` | The Discord button, link window and one-time announcement |
| `Bindings.xml` | The "Open / close the checklist" key binding |
| `Media\logo.tga`, `Media\logo_round.tga` | Addon-list / title-bar icon and the round minimap icon |
| `LICENSE` | The MIT license |
| `.github\workflows\release.yml`, `.pkgmeta` | Release automation (not included in the addon zip) |
| `.github\workflows\discord.yml`, `tools\discord_release_post.py` | The Discord release announcement (not in the zip) |
| `discord\` | The announcement webhook's icon (not in the zip) |

## Releasing a new version

Releases are automated with [BigWigs' packager](https://github.com/BigWigsMods/packager):

1. Change `## Version:` in `BBsHitList.toc` to the new number (e.g. `1.0.4`) and commit it.
2. Make a matching tag whose message holds the release notes, one bullet per `-m`, and push
   it:

   ```
   git tag -a v1.0.4 -m "Version 1.0.4" -m "- First change" -m "- Second change"
   git push origin main v1.0.4
   ```

GitHub Actions then builds the zip with a changelog generated from the commit messages. It
creates the GitHub release and uploads the same zip to CurseForge (project `1841506`, set by
`## X-Curse-Project-ID` in the `.toc`). The CurseForge upload uses the repository secret
`CF_API_KEY`, a CurseForge API token.

After that, the release is posted in the Discord's `#announcements` channel as
**BB's Hit List**, with the crosshair icon from `discord\`. It pings the BB's Hit List role,
and its "What's new" is the tag message's bullets. Without them, it lists the commit
subjects instead. The post needs the
`DISCORD_ANNOUNCE_WEBHOOK` secret and the `DISCORD_ROLE_ID` variable. A webhook can't publish
to servers that follow the channel, so click **Publish** on the post in Discord. To post a
release again: **Actions › Announce on Discord › Run workflow**, with its tag.

## License

MIT. Use it, copy it, share it, change it. See [LICENSE](LICENSE).
