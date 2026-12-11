# omp-chat

A native chat GUI for `omp` inside
[Herdr](https://herdr.dev): timeline, streaming markdown, tool cards,
approvals and a composer — while the agent process stays `omp`.

Forked from [herdr-chat](https://github.com/ChmaraX/herdr-chat) 0.7.0 (MIT).
The UI is `omp-chat`, `omp-new-chat` and `omp-plus`; the bundled host is
herdr-chat's release with two patches (see `patches/`).

![omp-chat](preview.png)

## Install

Git Bash on Windows, `sh` on macOS/Linux:

```sh
git clone https://github.com/aadiityaak/omp-chat
cd omp-chat
sh install.sh
```

It copies `mods/omp-chat`, `mods/omp-new-chat` and `mods/omp-plus` into
`~/.config/herdr-app/mods/`, unpacks the host to
`~/.local/share/omp-chat/host/`, and writes
`~/.config/herdr-app/mods/omp-chat/config.json` (node, hc, omp, build).

Then wire it into your layout (root):

```json
"floating": [
  {
    "id": "omp-new-chat-commands",
    "edge": "bottom",
    "align": "start",
    "content": { "mod": "omp-new-chat", "props": { "role": "commands" } }
  }
]
```

and a key in `keys.json`:

```json
"global": { "ctrl-alt-shift-p": "mod.open:omp-new-chat" }
```

`ctrl-alt-shift-p` opens the launcher: **omp**, Claude Code, Codex,
Antigravity (the ones Herdr reports installed) and Terminal.

For a shorter path, point your tab bar's **+** button at the `omp-plus` menu:

```js
openOverlay({ mod: "omp-plus", kind: "popup", width: 250, height: 552 })
```

Its **omp chat** row (key `O`) opens a chat for the active space: locally it
is a normal chat; on another machine's space the tab stays here and `omp`
runs there over SSH. The other rows are Terminal, the installed agents
(started as TUIs), New space and New worktree. Chat tabs open in the focused
space; a remote space's chat opens in a local space.

## Remote omp over SSH

The chat UI and host stay on this computer; `omp` runs on another machine:

```json
{
  "chat": "c-…",
  "provider": "pi",
  "cwd": "C:/Users/YOU",
  "hostEnv": {
    "OMP_CHAT_REMOTE_ARGS": "-i|C:/Users/YOU/.ssh/key|-o|StrictHostKeyChecking=accept-new|-p|22|user@host",
    "OMP_CHAT_REMOTE_CWD": "/root/project"
  }
}
```

Optional: `OMP_CHAT_SSH` (ssh executable, default
`C:\Windows\System32\OpenSSH\ssh.exe`) and `OMP_CHAT_REMOTE_BIN` (remote
`omp`, default `/usr/local/bin/omp`).

The host spawns `ssh … -T "cd <cwd> && <omp> --mode rpc"` and speaks omp's
RPC protocol over the SSH stdio. The remote needs `omp`; no host install is
needed there.

The chat tab and its host stay on this computer; `omp` runs on the other
machine. `omp-plus`'s **omp chat** builds `hostEnv` from `hc machine ls` for
the space's machine, or your own tooling can pass it directly.

## Configuration

- `mods/omp-chat/config.json` — written by the installer (host, node, hc,
  paths, version, build). `config.example.json` shows the shape.
- `data/omp-chat/settings.json` — the person's settings. `pi`, `claude`,
  `codex`, `agy` accept `{command, args, env, tui}`; `updates` is not used by
  this fork.
- Chat state, logs and the registry live under `data/omp-chat/`.
- Internal wire labels and shared keys keep the `herdr-chat.*` namespace, so
  the bundled host stays compatible with upstream.

## Limits

- `omp` does not support the `--session <file>` flag; reopening a chat after
  its host restarts can fail. New chats work.
- The file viewer/diffs read local paths; tool output and text from a remote
  agent still stream into the timeline, but remote images/paths are not
  opened locally.
- Continue-as-chat and sub-agent rows are inherited from herdr-chat and are
  not adapted for remote machines.
- Windows support is inherited/experimental.
- The host is a built JS release, not source; keep `patches/` in sync if you
  update the vendored host.

## License

MIT. `omp-chat` is a fork of `herdr-chat` © 2026 Adam Chmara; see `LICENSE`
and `NOTICE`.
