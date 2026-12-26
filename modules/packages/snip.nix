{ ... }:
{
  perSystem =
    { pkgs, lib, ... }:
    let
      # Same theme as neovim (lua/plugins/colorscheme.lua) and Zed.
      theme = "${pkgs.catppuccin.override { variant = "mocha"; }}/bat/Catppuccin Mocha.tmTheme";
    in
    {
      # snip: render code to a PNG with silicon, without screenshotting the screen.
      # Saves to ~/Pictures/Snippets and copies the image to the clipboard.
      # Used by neovim (<leader>S) and niri (Shift+Print renders copied text).
      packages.snip = pkgs.writeShellApplication {
        name = "snip";
        runtimeInputs = with pkgs; [
          silicon
          wl-clipboard
          libnotify
          coreutils
          gnused
        ];
        text = ''
          usage() {
            cat <<'EOF'
          snip: render code to a PNG and copy it to the clipboard

          Usage:
            snip [options] FILE [START-END]   a file, or a line range of it
            snip [options] -c                 the text on the clipboard
            cmd | snip [options] -l LANG      text from stdin

          Options:
            -l LANG     language, name or extension (default: from FILE)
            -t TITLE    title above the code (default: FILE's name; "" for none)
            -H LINES    highlight lines, e.g. "3-5;8"
            -L N        number of the first line (default: 1, or START)
            -b COLOR    frame colour, or "none" for transparent
            -o PATH     output file (default: ~/Pictures/Snippets/snippet-<time>.png)
            -c          read the code from the clipboard
            -n          hide line numbers
            -w          hide the title
            -N          send a desktop notification when done
            -h          show this help
          EOF
          }

          lang="" title="" title_set=0 highlight="" offset="" output=""
          background="#11111b" from_clipboard=0 notify=0 no_title=0
          extra=()

          while getopts ":l:t:H:L:b:o:cnwNh" opt; do
            case "$opt" in
              l) lang="$OPTARG" ;;
              t) title="$OPTARG"; title_set=1 ;;
              H) highlight="$OPTARG" ;;
              L) offset="$OPTARG" ;;
              b) background="$OPTARG" ;;
              o) output="$OPTARG" ;;
              c) from_clipboard=1 ;;
              n) extra+=(--no-line-number) ;;
              w) no_title=1 ;;
              N) notify=1 ;;
              h) usage; exit 0 ;;
              :) echo "snip: -$OPTARG needs a value" >&2; exit 2 ;;
              *) echo "snip: unknown option -$OPTARG" >&2; usage >&2; exit 2 ;;
            esac
          done
          shift $((OPTIND - 1))

          fail() {
            echo "snip: $1" >&2
            if [ "$notify" = 1 ]; then notify-send -a snip "Snippet failed" "$1"; fi
            exit 1
          }

          tmp="$(mktemp -d)"
          trap 'rm -rf "$tmp"' EXIT
          code="$tmp/code"

          if [ "$from_clipboard" = 1 ]; then
            wl-paste --no-newline --type text >"$code" 2>/dev/null || fail "no text on the clipboard"
          elif [ $# -ge 1 ]; then
            file="$1"
            [ -f "$file" ] || fail "no such file: $file"
            if [ -n "''${2:-}" ]; then
              range="$2"
              start="''${range%-*}"
              end="''${range#*-}"
              case "$start$end" in *[!0-9]*|"") fail "range must look like START-END, got: $range" ;; esac
              sed -n "''${start},''${end}p" "$file" >"$code"
              [ -n "$offset" ] || offset="$start"
            else
              cat "$file" >"$code"
            fi
            [ -n "$lang" ] || lang="''${file##*.}"
            [ "$title_set" = 1 ] || title="$(basename "$file")"
          elif [ ! -t 0 ]; then
            cat >"$code"
          else
            usage >&2
            exit 2
          fi

          [ -s "$code" ] || fail "nothing to render"

          # Extensions silicon's syntax set does not know.
          case "$lang" in
            ino | pde) lang=cpp ;;
          esac

          if [ -z "$output" ]; then
            dir="''${XDG_PICTURES_DIR:-$HOME/Pictures}/Snippets"
            mkdir -p "$dir"
            output="$dir/snippet-$(date +%Y%m%d-%H%M%S).png"
          fi

          [ "$background" = none ] && background="#00000000"

          args=(
            --theme ${lib.escapeShellArg theme}
            --font "JetBrainsMono Nerd Font=30"
            --background "$background"
            # Flat: no window dots, square corners, no shadow, a thin frame.
            --no-window-controls
            --no-round-corner
            --shadow-blur-radius 0
            --pad-horiz 24
            --pad-vert 24
            --line-pad 4
            --output "$output"
            "''${extra[@]}"
          )
          [ "$no_title" = 0 ] && [ -n "$title" ] && args+=(--window-title "$title")
          [ -n "$highlight" ] && args+=(--highlight-lines "$highlight")
          [ -n "$offset" ] && args+=(--line-offset "$offset")

          # silicon exits 0 even when it fails, so check for the file.
          # Unknown language: let silicon guess, then fall back to plain text.
          rm -f "$output"
          for try in "$lang" "" log; do
            if [ -n "$try" ]; then
              silicon "''${args[@]}" --language "$try" "$code" 2>"$tmp/err" || true
            else
              silicon "''${args[@]}" "$code" 2>"$tmp/err" || true
            fi
            [ -s "$output" ] && break
          done
          [ -s "$output" ] || fail "silicon: $(cat "$tmp/err")"

          wl-copy --type image/png <"$output" >/dev/null 2>&1 || echo "snip: could not copy to the clipboard" >&2

          echo "$output"
          if [ "$notify" = 1 ]; then
            notify-send -a snip -i "$output" "Snippet copied" "$output"
          fi
        '';
      };
    };
}
