# AniList Tracker For DMS

Base Dank Material Shell plugin for AniList that shows:

- public user stats
- a native DMS popout
- active manga reading queue for followed manga
- optional notifications when tracked episodes air
- grouped upcoming anime by day with larger cover cards
- a native DMS settings page for username and widget tuning
- upcoming followed anime episodes from the user's AniList list

This is a base scaffold intended for iterative refinement inside Dank Material Shell.

## Screenshots

| Pop Up UI |
| :--- |
| <img alt="Pop-Up-UI" src=".github/images/1.png" /> |

| Pill UI |
| :--- |
| <img alt="Pill-UI" src=".github/images/2.png" /> |

## Files

- [plugin.json](./plugin.json): DMS plugin manifest
- [Widget.qml](./Widget.qml): DMS widget + popout entry
- [Settings.qml](./Settings.qml): DMS settings page
- [modules/anilist/AnilistService.qml](./modules/anilist/AnilistService.qml): AniList GraphQL data layer
- [modules/anilist/format.js](./modules/anilist/format.js): formatting helpers
- [shell.qml](./shell.qml): standalone Quickshell preview scaffold from the first iteration

## Install Into DMS

Copy this folder into your DMS plugins directory as `anilistTracker`:

1. Clone this repository into your DMS extensions/plugins folder:
```bash
   git clone https://github.com:SpreadSheets600/DMS-Anilsit-Tracker.git
```

2. Copy the files to the DMS plugin folder
```bash
cp -r Anilist-DMS ~/.config/DankMaterialShell/plugins/anilistTracker
```

Then open:

1. `DMS Settings`
2. `Plugins`
3. `AniList Tracker`

Set your AniList username there.

## Settings Provided

- time format
- popout width
- bar pill mode
- popout height
- AniList username
- refresh interval
- anime item limit
- manga item limit
- upcoming day range
- manga queue visibility
- aired-episode notifications

| Settings UI |
| :--- |
| <img alt="Settings-UI" src=".github/images/3.png" /> |



## Data Sources

This base uses AniList GraphQL and DMS/Quickshell plugin APIs.

- AniList API docs: https://anilist.gitbook.io/anilist-apiv2-docs
- Quickshell docs: https://quickshell.org/docs/master/

## Next iteration ideas

- per-entry actions for browser or desktop launch
- OAuth support for private AniList lists
- notifications for near-airing episodes
- richer filtering for status types
- denser compact popout mode
