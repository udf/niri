# Meta

## Helper scripts for maintaining feature branches

Add them to a hidden dir in your tree with:

```sh
git worktree add .meta meta
echo ".meta" >> .git/info/exclude
```

## Scripts

Run them in order after updating or changing feature branches:

- `01-sync-main.sh [MAIN_REF]`: resets `main` to `upstream/main` (or a given ref, e.g. to pin an older release), then rebases `base` onto it and force-pushes both.
- `02-rebase-features.sh [UPSTREAM_REF]`: rebases all local `feat/*` branches onto `base`, ancestors first so stacked branches replay cleanly, and force-pushes each. Stops on conflicts; resolve, continue, then rerun.
- `03-rebuild-personal.sh`: resets `personal` to `base` and merges every `feat/*` branch into it sequentially (one at a time, since duplicated patches between stacked branches only merge one merge at a time), then tags and pushes the result.

## Updating/creating feature branches

Upstream branches are updated or created with:

```sh
git fetch upstream -f pull/{PR_NUMBER}/head:feat/branch-name-here
```

Stacked branches are supported (a `feat/*` branch based on another `feat/*` branch). After updating a parent branch, rebase its children onto the new parent before running the scripts.

## Branches

### main

Mirror of `upstream/main`, kept in sync by `01-sync-main.sh`.

### base

main + some dev changes, used as the base for all feature branches.

### personal

`base` with every `feat/*` branch merged in sequentially, rebuilt and tagged by `03-rebuild-personal.sh`. This is the branch to build/test from.

## Feature branches

### `feat/add-column-alignment-actions`

[niri#4417](https://github.com/niri-wm/niri/pull/4417): `align-column-left`/`align-column-right` actions

### `feat/overview-active-output`

[niri#4297](https://github.com/niri-wm/niri/pull/4297): `all-outputs` property (default `true`) for `toggle-overview`/`open-overview` to scope niri's Overview to the active output.

### `feat/ignore-output-when-switching`

`hidden-from-switching` output flag; excludes an output from directional/cyclic monitor-switching actions.

### `feat/more-sane-floating-cursor-warping`

Don't warp cursor on window open/close or when switching focus↔tiling.

### `feat/no-persist-window-alignment`

Make `align-window` (from `feat/add-column-alignment-actions`) align the window without persisting an alignment preference for the column.

### `feat/recent-windows-active-output`

Restrict the recent-windows (MRU) UI to render only on the active output.

### `feat/screenshot-ui-passthrough`

`screenshot-ui-passthrough` output flag; screenshot UI only drawn where the selection is.

### `feat/write-to-socket-action`

`write-to-socket "<address>" "<message>"` bind action that writes to a Unix socket.
