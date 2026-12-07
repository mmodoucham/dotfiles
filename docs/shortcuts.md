# Configured shortcuts

Generated from tracked configuration. Run `make shortcuts` after changing bindings; `make check-shortcuts` detects drift.

AeroSpace `cmd-ctrl-alt` means CapsLock (Meh). tmux keys are case-sensitive: `s` and `S` are different. This lists explicit bindings, not application defaults or plugin-provided shortcuts.

## AeroSpace: main

| Keys | Action |
|------|--------|
| <code>cmd-ctrl-alt-a</code> | <code>workspace A</code> |
| <code>cmd-ctrl-alt-b</code> | <code>workspace B</code> |
| <code>cmd-ctrl-alt-m</code> | <code>workspace M</code> |
| <code>cmd-ctrl-alt-c</code> | <code>workspace C</code> |
| <code>cmd-ctrl-alt-d</code> | <code>workspace D</code> |
| <code>cmd-ctrl-alt-shift-a</code> | <code>move-node-to-workspace A ; workspace A</code> |
| <code>cmd-ctrl-alt-shift-b</code> | <code>move-node-to-workspace B ; workspace B</code> |
| <code>cmd-ctrl-alt-shift-m</code> | <code>move-node-to-workspace M ; workspace M</code> |
| <code>cmd-ctrl-alt-shift-c</code> | <code>move-node-to-workspace C ; workspace C</code> |
| <code>cmd-ctrl-alt-shift-d</code> | <code>move-node-to-workspace D ; workspace D</code> |
| <code>cmd-ctrl-alt-r</code> | <code>workspace R</code> |
| <code>cmd-ctrl-alt-shift-r</code> | <code>move-node-to-workspace R ; workspace R</code> |
| <code>cmd-ctrl-alt-slash</code> | <code>layout tiles horizontal vertical</code> |
| <code>cmd-ctrl-alt-comma</code> | <code>layout accordion horizontal vertical</code> |
| <code>cmd-ctrl-alt-h</code> | <code>focus left</code> |
| <code>cmd-ctrl-alt-j</code> | <code>focus down</code> |
| <code>cmd-ctrl-alt-k</code> | <code>focus up</code> |
| <code>cmd-ctrl-alt-l</code> | <code>focus right</code> |
| <code>cmd-ctrl-alt-shift-h</code> | <code>move left</code> |
| <code>cmd-ctrl-alt-shift-j</code> | <code>move down</code> |
| <code>cmd-ctrl-alt-shift-k</code> | <code>move up</code> |
| <code>cmd-ctrl-alt-shift-l</code> | <code>move right</code> |
| <code>cmd-ctrl-alt-f</code> | <code>macos-native-fullscreen</code> |
| <code>cmd-ctrl-alt-s</code> | <code>layout v_accordion</code> |
| <code>cmd-ctrl-alt-w</code> | <code>layout h_accordion</code> |
| <code>cmd-ctrl-alt-e</code> | <code>layout tiles horizontal vertical</code> |
| <code>cmd-ctrl-alt-shift-space</code> | <code>layout floating tiling</code> |
| <code>cmd-ctrl-alt-shift-minus</code> | <code>resize smart -50</code> |
| <code>cmd-ctrl-alt-shift-equal</code> | <code>resize smart +50</code> |
| <code>cmd-ctrl-alt-1</code> | <code>workspace 1</code> |
| <code>cmd-ctrl-alt-2</code> | <code>workspace 2</code> |
| <code>cmd-ctrl-alt-3</code> | <code>workspace 3</code> |
| <code>cmd-ctrl-alt-4</code> | <code>workspace 4</code> |
| <code>cmd-ctrl-alt-5</code> | <code>workspace 5</code> |
| <code>cmd-ctrl-alt-6</code> | <code>workspace 6</code> |
| <code>cmd-ctrl-alt-7</code> | <code>workspace 7</code> |
| <code>cmd-ctrl-alt-8</code> | <code>workspace 8</code> |
| <code>cmd-ctrl-alt-9</code> | <code>workspace 9</code> |
| <code>cmd-ctrl-alt-shift-1</code> | <code>move-node-to-workspace 1 ; workspace 1</code> |
| <code>cmd-ctrl-alt-shift-2</code> | <code>move-node-to-workspace 2 ; workspace 2</code> |
| <code>cmd-ctrl-alt-shift-3</code> | <code>move-node-to-workspace 3 ; workspace 3</code> |
| <code>cmd-ctrl-alt-shift-4</code> | <code>move-node-to-workspace 4 ; workspace 4</code> |
| <code>cmd-ctrl-alt-shift-5</code> | <code>move-node-to-workspace 5 ; workspace 5</code> |
| <code>cmd-ctrl-alt-shift-6</code> | <code>move-node-to-workspace 6 ; workspace 6</code> |
| <code>cmd-ctrl-alt-shift-7</code> | <code>move-node-to-workspace 7 ; workspace 7</code> |
| <code>cmd-ctrl-alt-shift-8</code> | <code>move-node-to-workspace 8 ; workspace 8</code> |
| <code>cmd-ctrl-alt-shift-9</code> | <code>move-node-to-workspace 9 ; workspace 9</code> |
| <code>cmd-ctrl-alt-tab</code> | <code>workspace-back-and-forth</code> |
| <code>cmd-ctrl-alt-shift-tab</code> | <code>move-workspace-to-monitor --wrap-around next</code> |
| <code>cmd-ctrl-alt-n</code> | <code>focus-monitor --wrap-around next</code> |
| <code>cmd-ctrl-alt-shift-semicolon</code> | <code>mode service</code> |

## AeroSpace: service

| Keys | Action |
|------|--------|
| <code>esc</code> | <code>reload-config ; mode main</code> |
| <code>r</code> | <code>flatten-workspace-tree ; mode main</code> |
| <code>f</code> | <code>layout floating tiling ; mode main</code> |
| <code>backspace</code> | <code>close-all-windows-but-current ; mode main</code> |
| <code>shift-backspace</code> | <code>close-all-windows-but-current ; close ; mode main</code> |
| <code>h</code> | <code>split horizontal ; mode main</code> |
| <code>v</code> | <code>split vertical ; mode main</code> |
| <code>alt-shift-h</code> | <code>join-with left ; mode main</code> |
| <code>alt-shift-j</code> | <code>join-with down ; mode main</code> |
| <code>alt-shift-k</code> | <code>join-with up ; mode main</code> |
| <code>alt-shift-l</code> | <code>join-with right ; mode main</code> |
| <code>c</code> | <code>exec-and-forget &quot;$HOME/.local/bin/project&quot; ; mode main</code> |
| <code>d</code> | <code>exec-and-forget open -a Obsidian ; exec-and-forget open -a Notion ; mode main</code> |
| <code>m</code> | <code>exec-and-forget open -a Discord ; exec-and-forget open -a WhatsApp ; exec-and-forget open -a &quot;Microsoft Teams&quot; ; exec-and-forget open -a &quot;Slack&quot; ; mode main</code> |
| <code>e</code> | <code>exec-and-forget open -a &quot;Adobe Photoshop 2026&quot; ; exec-and-forget open -a &quot;Adobe Premiere Pro 2026&quot; ; exec-and-forget open -a OBS ; mode main</code> |
| <code>t</code> | <code>exec-and-forget open -a Postman ; exec-and-forget open -a &quot;MongoDB Compass&quot; ; exec-and-forget open -a Docker ; mode main</code> |
| <code>down</code> | <code>volume down</code> |
| <code>up</code> | <code>volume up</code> |
| <code>shift-down</code> | <code>volume set 0 ; mode main</code> |

## tmux

| Keys | Action |
|------|--------|
| <code>Prefix (C-s) + C-s</code> | <code>send-prefix</code> |
| <code>Prefix (C-s) + r</code> | <code>source-file &#x27;~/.config/tmux/tmux.conf;&#x27; display &#x27;Tmux Config Reloaded!&#x27;</code> |
| <code>C-h</code> | <code>if-shell &#x27;$is_vim&#x27; &#x27;send-keys C-h&#x27; &#x27;select-pane -L&#x27;</code> |
| <code>C-j</code> | <code>if-shell &#x27;$is_vim&#x27; &#x27;send-keys C-j&#x27; &#x27;select-pane -D&#x27;</code> |
| <code>C-k</code> | <code>if-shell &#x27;$is_vim&#x27; &#x27;send-keys C-k&#x27; &#x27;select-pane -U&#x27;</code> |
| <code>C-l</code> | <code>if-shell &#x27;$is_vim&#x27; &#x27;send-keys C-l&#x27; &#x27;select-pane -R&#x27;</code> |
| <code>Prefix (C-s) + h</code> | <code>select-pane -L</code> |
| <code>Prefix (C-s) + j</code> | <code>select-pane -D</code> |
| <code>Prefix (C-s) + k</code> | <code>select-pane -U</code> |
| <code>Prefix (C-s) + l</code> | <code>select-pane -R</code> |
| <code>Prefix (C-s) + v</code> | <code>split-window -h -c &#x27;#{pane_current_path}&#x27;</code> |
| <code>Prefix (C-s) + s</code> | <code>split-window -v -c &#x27;#{pane_current_path}&#x27;</code> |
| <code>M-h</code> | <code>resize-pane -L 5</code> |
| <code>M-j</code> | <code>resize-pane -D 5</code> |
| <code>M-k</code> | <code>resize-pane -U 5</code> |
| <code>M-l</code> | <code>resize-pane -R 5</code> |
| <code>Prefix (C-s) + c</code> | <code>new-window -c &#x27;#{pane_current_path}&#x27;</code> |
| <code>Prefix (C-s) + S</code> | <code>choose-tree -sZ</code> |
| <code>Prefix (C-s) + X</code> | <code>confirm-before -p &#x27;Kill session #S? (y/n)&#x27; &#x27;run-shell &#x27;&quot;&#x27;&quot;&#x27;tmux switch-client -n \; kill-session -t &quot;#S&quot;&#x27;&quot;&#x27;&quot;&#x27;&#x27;</code> |
| <code>Prefix (C-s) + f</code> | <code>display-popup -E -w 60% -h 60% &#x27;~/.local/bin/project&#x27;</code> |
| <code>Prefix (C-s) + T</code> | <code>display-popup -E -w 60% -h 70% &#x27;~/.local/bin/project&#x27;</code> |
| <code>Prefix (C-s) + `</code> | <code>display-popup -E -w 80% -h 70% -d &#x27;#{pane_current_path}&#x27;</code> |
| <code>Prefix (C-s) + g</code> | <code>display-popup -E -w 85% -h 85% -d &#x27;#{pane_current_path}&#x27; claude</code> |
| <code>Prefix (C-s) + G</code> | <code>display-popup -E -w 85% -h 85% -d &#x27;#{pane_current_path}&#x27; &#x27;claude --continue&#x27;</code> |

## Zed: Workspace

| Keys | Action |
|------|--------|
| <code>cmd-shift-r</code> | <code>command_palette::Toggle</code> |
| <code>cmd-alt-t</code> | <code>task::Spawn</code> |

## Hammerspoon app toggles

| Keys | Action |
|------|--------|
| <code>CapsLock + Shift + return</code> | <code>Toggle Ghostty</code> |
| <code>CapsLock + Shift + \</code> | <code>Toggle Arc</code> |
| <code>CapsLock + Shift + o</code> | <code>Toggle Obsidian</code> |
| <code>CapsLock + Shift + s</code> | <code>Toggle Slack</code> |
| <code>CapsLock + Shift + z</code> | <code>Toggle Zed</code> |
