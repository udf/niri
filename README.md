# Meta

## Helper scripts for maintaining feature branches

Add them to a hidden dir in your tree with:

```sh
git worktree add .meta meta
echo ".meta" >> .git/info/exclude
```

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
