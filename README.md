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

## Server-side host: attach from any PC

The chat itself can live on a server, so the conversation carries on from any
computer: the host, `omp` and its sessions stay there, and a PC only attaches.
No Herdr install is needed on the server — node 20+, `omp`, and this repo's
`host/`.

On the server, start a host per chat with a pinned WebSocket port (it listens on
`127.0.0.1` only, so nothing is exposed):

```sh
HERDR_CHAT_WS_PORT=9123 \
node /srv/omp-chat/host/bin/herdr-chat-host.mjs serve \
  --chat c-server1 --cwd /srv/project \
  --state-dir "$HOME/.config/herdr-app/data/omp-chat" \
  --provider pi --pi "$(command -v omp)"
```

`HERDR_CHAT_WS_PORT` is what makes the chat attachable: without it the port is
ephemeral. Keep the process alive (systemd, tmux); `--state-dir` is where its
registry (port, pid, token) goes.

On each PC, forward that port with the same local number, so the registry's
`wsPort` is the tunnel's:

```sh
autossh -M 0 -N -L 9123:127.0.0.1:9123 user@server
```

Open the space (or a terminal) of that machine in Herdr; the launcher
(`ctrl-alt-shift-p`) then has a **Remote chats…** row (`R`), as does the
`new-chat.remote` command. It lists the chats whose hosts still run there (`ls`
+ registry reads over herdr-core's `exec`/`on`, i.e. the machine's SSH login);
Enter opens a local tab attached to the chosen chat.

- `props.remote` on the chat tab is `{machine, stateDir?}`; the chat never starts,
  hides, parks, restarts or updates a host locally, and closing its tab ends
  nothing on the server.
- `settings.json`'s `remote.stateDir` names the server's `--state-dir` when it
  isn't the default `$HOME/.config/herdr-app/data/omp-chat`.
- `props.remote.url` on a registry (`ws://`/`wss://`) is honoured for a tunnel
  that forwards to a different local port; plain `wsPort` assumes loopback.
- One pinned port per chat's host, and the tunnel must be up before the tab
  connects (the banner says so).

The token in the server's registry is the password for that chat: the SSH login
guarding the port is the real boundary, so treat it like the agent's shell
(which is what it drives). File mentions and the viewer read this computer's
paths, as for the SSH chat above.

## Images

The image button beside Send opens the system file picker; paste an image with
Ctrl+V (⌘V on macOS), or drop a file on the chat. Each pick becomes a chip in
the composer and travels with the message. PNG, JPEG, GIF and WebP, at most 20
images, 5 MiB each and 20 MiB in total; larger pictures are scaled to 2000 px.
A direct message can be an image alone. The chat keeps its own copy under
`data/omp-chat/attachments/<chat>/`, so the source file can move or be deleted.
The agent must accept image input; a remote SSH chat works the same way, since
the host reads the file here and sends its bytes over the link.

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
