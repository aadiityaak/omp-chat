#!/bin/sh
# omp-chat installer: Git Bash on Windows, sh on macOS/Linux.
# Copies the mods, unpacks the vendored host and writes mods/omp-chat/config.json.
set -eu
here=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
APP="${HERDR_APP_HOME:-$HOME/.config/herdr-app}"
DATA="$APP/data/omp-chat"
HOST="${OMP_CHAT_HOME:-$HOME/.local/share/omp-chat}/host"

say() { printf 'omp-chat: %s\n' "$*"; }
die() { printf 'omp-chat: %s\n' "$*" >&2; exit 1; }

[ -d "$APP" ] || die "no Herdr app home at $APP (start Herdr once, or set HERDR_APP_HOME)"
command -v node >/dev/null 2>&1 || die "node 20+ is not on PATH"
command -v hc >/dev/null 2>&1 || die "hc (herdr-core) is not on PATH"

NODE=$(command -v node)
HC=$(command -v hc)
case "$(uname -s)" in
  MINGW*|MSYS*|CYGWIN*)
    PI=$(command -v omp.exe 2>/dev/null || command -v omp 2>/dev/null || true)
    [ -n "$PI" ] || { [ ! -x "$HOME/.bun/bin/omp.exe" ] || PI="$HOME/.bun/bin/omp.exe"; }
    CLAUDE=$(command -v claude.cmd 2>/dev/null || true)
    [ -n "$CLAUDE" ] || { [ ! -f "$HOME/AppData/Roaming/npm/claude.cmd" ] || CLAUDE="$HOME/AppData/Roaming/npm/claude.cmd"; }
    ;;
  *)
    PI=$(command -v omp 2>/dev/null || true)
    CLAUDE=$(command -v claude 2>/dev/null || true)
    ;;
esac

native() {
  case "$(uname -s)" in
    MINGW*|MSYS*|CYGWIN*) cygpath -m "$1" ;;
    *) printf '%s' "$1" ;;
  esac
}

mkdir -p "$APP/mods" "$DATA" "$(dirname "$HOST")"
for m in omp-chat omp-new-chat omp-plus; do
  rm -rf "$APP/mods/$m"
  cp -R "$here/mods/$m" "$APP/mods/$m"
done
rm -rf "$HOST"
mkdir -p "$HOST"
cp -R "$here/host/." "$HOST/"

BUILD=$("$NODE" "$HOST/bin/herdr-chat-host.mjs" build |
  "$NODE" -e 'let s="";process.stdin.on("data",d=>s+=d).on("end",()=>process.stdout.write(JSON.parse(s).build))')
VERSION=$("$NODE" -e 'process.stdout.write(require(process.argv[1]).version)' "$HOST/package.json")

"$NODE" -e '
const fs = require("fs");
const [p, host, node, hc, pi, claude, version, build] = process.argv.slice(1);
const cfg = { host, node, hc, version, build, installedAt: Date.now() };
if (pi) cfg.pi = pi;
if (claude) cfg.claude = claude;
fs.writeFileSync(p, JSON.stringify(cfg, null, 2) + "\n");
' "$APP/mods/omp-chat/config.json" \
  "$(native "$HOST/bin/herdr-chat-host.mjs")" \
  "$(native "$NODE")" "$(native "$HC")" \
  "$(native "${PI:-}")" "$(native "${CLAUDE:-}")" \
  "$VERSION" "$BUILD"

if [ ! -f "$DATA/settings.json" ]; then
  "$NODE" -e '
const fs = require("fs");
const [p, pi] = process.argv.slice(1);
fs.writeFileSync(p, JSON.stringify(pi ? { pi: { command: pi } } : {}, null, 2) + "\n");
' "$DATA/settings.json" "$(native "${PI:-}")"
fi

say "installed mods/omp-chat, mods/omp-new-chat and mods/omp-plus"
say "host in $HOST"
say ""
say "Add to your layout root:"
say '  "floating": [{ "id": "omp-new-chat-commands", "edge": "bottom", "align": "start", "content": { "mod": "omp-new-chat", "props": { "role": "commands" } } }]'
say "Add to keys.json global:"
say '  "ctrl-alt-shift-p": "mod.open:omp-new-chat"'
say ""
say "Optional: open the + menu from your tab bar's + button:"
say '  openOverlay({ mod: "omp-plus", kind: "popup", width: 250, height: 552 })'
say "  its omp chat row opens a chat for the active space (local, or over SSH on another machine)."
say ""
say "Remote omp over SSH: pass per-chat hostEnv"
say "  OMP_CHAT_REMOTE_ARGS=-i|~/.ssh/key|-p|22|user@host"
say "  OMP_CHAT_REMOTE_CWD=/path/on/the/server"
say "  optional: OMP_CHAT_SSH, OMP_CHAT_REMOTE_BIN"
say ""
say "Chats hosted on a server (README \"Server-side host\"): run the host there with a pinned port"
say "  HERDR_CHAT_WS_PORT=9123 node /srv/omp-chat/bin/herdr-chat-host.mjs serve --chat c-... --cwd ... \\"
say "    --state-dir \"\$HOME/.config/herdr-app/data/omp-chat\" --provider pi --pi \$(command -v omp)"
say "  then, on this PC: ssh -N -L 9123:127.0.0.1:9123 user@server"
say "  the launcher (or new-chat.remote) lists them under Remote chats…"
