# omp-chat

A native chat for `omp` in Herdr, forked from herdr-chat 0.7.0: a launcher,
a streaming timeline, tool and approval cards, a composer, and a host that
speaks omp's RPC. The UI runs on this computer; `omp` may run here or on
another machine over SSH.

![omp-chat](preview.png)

## What you see

- **Launcher** (`omp-new-chat`, `ctrl-alt-shift-p`): omp, Claude Code,
  Codex and Antigravity — the ones Herdr reports installed — plus Terminal.
  Rows show a number and a letter; Enter takes the highlighted one.
- **+ menu** (`omp-plus`): a clone of Herdr's `new-menu` with an **omp chat**
  row (key `O`). It opens a chat for the active space: local, or on another
  machine's space a local tab whose `omp` runs there over SSH. The other rows
  are Terminal, the installed agents (TUIs), New space and New worktree.
- **Chat tab** (`omp-chat`): header with the provider and status; a timeline
  of user bubbles, streaming Markdown answers, thinking, tool cards with
  output and diffs, approvals and notices; a composer with model, effort and
  permission-mode chips; a queue for steer/follow-up messages.
- **Remote**: the same tab, with the model and session reported by the
  remote omp (e.g. `9Router Medium - medium`).

## How it behaves

- Enter sends; while the agent works, Enter steers and Alt+Enter queues a
  follow-up. Esc stops. Approvals answer with 1/2/3.
- `/` lists commands and skills; `@` mentions files; the pickers change
  model, effort and mode.
- The chat is a normal Herdr agent: it has a status, and `hc send`/`hc read`
  reach its host terminal.
- Remote chats pass `hostEnv` (`OMP_CHAT_REMOTE_ARGS`, `OMP_CHAT_REMOTE_CWD`,
  optional `OMP_CHAT_SSH`, `OMP_CHAT_REMOTE_BIN`); the vendored host spawns
  `ssh … -T "cd <cwd> && <omp> --mode rpc"`.
- When omp finishes, the host's settle probe returns the chat to idle
  (`isSettled`, `hasPendingAsyncWork`, `turn_end`).

## Built from

- `mods/omp-chat/`: a renamed fork of herdr-chat's `chat` mod (timeline,
  composer, cards, transport, keymap, icons).
- `mods/omp-new-chat/`: a renamed fork of its `new-chat` launcher, without
  the upstream release updater; `new-chat.space` also opens the active
  space's chat (the + menu's omp chat row).
- `mods/omp-plus/`: a clone of Herdr's shipped `new-menu` (0.1.21) via
  `mod.clone`, adding the omp chat row.
- `host/`: herdr-chat 0.7.0's release host (MIT), with
  `patches/host-omp-chat.patch` adding remote SSH and the settle fix.
- `install.sh`: copies the mods, unpacks the host, writes
  `mods/omp-chat/config.json`.
- Herdr functions: `hc`, `run`, `tab.new`, `openOverlay`, `readTextFile`,
  `appHome`, `knownAgents`, `shared`/`setShared`, `theme`.

## Watch out

- omp has no `--session <file>`: resuming after a host restart can fail.
- The viewer and diffs read local paths; remote images/files are not opened
  locally.
- The wire labels and shared keys keep the `herdr-chat.*` namespace.
- The host is built JS; update `patches/` when the vendored release changes.
- Windows support is inherited and experimental.

## Done when

- `sh install.sh`; `herdr-app check` passes for the mods.
- The launcher opens and a chat tab streams an answer.
- Point a + button at `omp-plus`: its omp chat row opens a local chat, and on
  a remote space's machine a local tab whose host spawns the SSH `omp`.
- A remote chat opens with `OMP_CHAT_REMOTE_ARGS` and reports the remote
  omp version; the tab returns to idle when the answer ends.
- `hc ls` shows the chat host with `herdr-chat.role=host`.
