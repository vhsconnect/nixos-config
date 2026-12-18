{ pkgs }:
pkgs.writeShellApplication {
  name = "agent-sessions";
  runtimeInputs = [
    pkgs.jq
    pkgs.coreutils
    pkgs.gnused
    pkgs.gnugrep
  ];
  text = ''
    claude_flake="github:numtide/llm-agents.nix#claude-code"
    sessions_dir="''${CLAUDE_CONFIG_DIR:-$HOME/.claude}/sessions"
    save_dir="''${XDG_STATE_HOME:-$HOME/.local/state}/agent-sessions"
    save_file="$save_dir/sessions.json"
    uuid_re='^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'

    die() {
      echo "agent-sessions: $*" >&2
      exit 1
    }

    proc_start() {
      sed 's/.*) //' "/proc/$1/stat" 2>/dev/null | cut -d' ' -f20
    }

    # Claude leaves <pid>.json behind when it crashes and pids get reused,
    # so a session only counts as live when the process start time matches.
    live_sessions() {
      local file pid started
      for file in "$sessions_dir"/*.json; do
        [ -e "$file" ] || continue
        pid=$(jq -r '.pid // empty' "$file" 2>/dev/null) || continue
        [[ "$pid" =~ ^[0-9]+$ ]] || continue
        started=$(proc_start "$pid") || continue
        [ -n "$started" ] || continue
        [ "$started" = "$(jq -r '.procStart // empty' "$file")" ] || continue
        jq -c --arg re "$uuid_re" \
          'select(.kind == "interactive" and (.sessionId | test($re))) | {sessionId, cwd, name, tmux}' \
          "$file" 2>/dev/null || continue
      done | jq -s '
        unique_by(.sessionId)
        | sort_by((.tmux // "") | (capture("^(?<s>[^:]*):@(?<w>[0-9]+)") // {s: "", w: "0"}) | [.s, (.w | tonumber)])
      '
    }

    save() {
      local sessions count
      sessions=$(live_sessions)
      count=$(jq length <<<"$sessions")
      [ "$count" -gt 0 ] || die "no running claude sessions, leaving $save_file untouched"
      mkdir -p "$save_dir"
      if [ -f "$save_file" ]; then
        cp "$save_file" "$save_file.prev"
      fi
      jq . <<<"$sessions" >"$save_file.tmp"
      mv "$save_file.tmp" "$save_file"
      jq -r '.[] | "\(.sessionId)  \(.tmux // "-")  \(.name // "")"' "$save_file"
      echo "saved $count sessions to $save_file"
    }

    wait_for_prompt() {
      for _ in $(seq 50); do
        if tmux capture-pane -p -t "$1" | grep -q '[^[:space:]]'; then
          return 0
        fi
        sleep 0.2
      done
    }

    restore() {
      [ -f "$save_file" ] || die "nothing saved yet, run: agent-sessions save"
      command -v tmux >/dev/null || die "tmux is not on PATH"

      echo "fetching $claude_flake"
      nix build --no-link "$claude_flake" || die "could not build $claude_flake"

      local running entries entry sid cwd name target pane first=""
      running=$(live_sessions | jq -r '.[].sessionId')
      mapfile -t entries < <(jq -c '.[]' "$save_file")

      for entry in "''${entries[@]}"; do
        sid=$(jq -r '.sessionId' <<<"$entry")
        cwd=$(jq -r '.cwd' <<<"$entry")
        name=$(jq -r '(.name // .sessionId) | .[0:30]' <<<"$entry")
        target=$(jq -r '(.tmux // "") | split(":")[0] | if . == "" then "claude" else . end' <<<"$entry")

        if ! [[ "$sid" =~ $uuid_re ]]; then
          echo "skip: invalid session id $sid" >&2
          continue
        fi
        if grep -qxF "$sid" <<<"$running"; then
          echo "skip: '$name' is already running"
          continue
        fi
        if [ ! -d "$cwd" ]; then
          echo "skip: '$name', $cwd no longer exists" >&2
          continue
        fi

        if tmux has-session -t "=$target" 2>/dev/null; then
          pane=$(tmux new-window -d -t "=$target:" -n "$name" -c "$cwd" -P -F '#{pane_id}')
        else
          pane=$(tmux new-session -d -s "$target" -n "$name" -c "$cwd" -P -F '#{pane_id}')
        fi
        wait_for_prompt "$pane"
        # leading space keeps the command out of shell history (zsh histignorespace)
        tmux send-keys -t "$pane" -l " nix run $claude_flake -- --dangerously-skip-permissions --resume $sid"
        tmux send-keys -t "$pane" Enter
        echo "resumed '$name' in tmux session $target"
        first=''${first:-$target}
      done

      [ -n "$first" ] || die "nothing to restore"
      if [ -z "''${TMUX:-}" ]; then
        exec tmux attach -t "=$first"
      fi
    }

    case "''${1:-}" in
      save) save ;;
      restore) restore ;;
      *) die "usage: agent-sessions save|restore" ;;
    esac
  '';
}
