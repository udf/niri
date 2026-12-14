# Meta

## Helper scripts for maintaining feature branches

Add them to a hidden dir in your tree with:

```sh
git worktree add .meta meta
echo ".meta" >> .git/info/exclude
```

## Feature branches

### `feat/virtual-outputs`

[niri#3800](https://github.com/niri-wm/niri/pull/3800): virtual outputs via IPC (`create-virtual-output`) or config (`create-virtual` keyword).

### `feat/add-column-alignment-actions`

[niri#3033](https://github.com/niri-wm/niri/pull/3033): `align-column-left`/`align-column-right` actions; floating windows aren't handled.

### `feat/overview-active-output`

[niri#4297](https://github.com/niri-wm/niri/pull/4297): `all-outputs` property (default `true`) for `toggle-overview`/`open-overview` to scope niri's Overview to the active output.

### `feat/ignore-output-when-switching`

`hidden-from-switching` output flag; excludes an output from directional/cyclic monitor-switching actions.

### `feat/more-sane-floating-cursor-warping`

Don't warp cursor on window open/close or when switching focus↔tiling.

### `feat/screenshot-ui-passthrough`

`screenshot-ui-passthrough` output flag; screenshot UI only drawn where the selection is.

### `feat/write-to-socket-action`

`write-to-socket "<address>" "<message>"` bind action that writes to a Unix socket.
