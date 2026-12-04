#!/data/data/com.termux/files/usr/bin/bash
# ╔══════════════════════════════════════════════════════════╗
# ║  Termuxify — themes, fonts, prompts, banners for Termux  ║
# ║  Created by Nabil Rahman (NabilTechVerse)                ║
# ╚══════════════════════════════════════════════════════════╝

VERSION="0.0.1"
TERMUX_DIR="$HOME/.termux"
TD_DIR="$HOME/.termuxify"
BACKUP_DIR="$TD_DIR/backup"
# migrate from the old name (Termux Designer -> Termuxify)
if [ -d "$HOME/.termux-designer" ] && [ ! -d "$HOME/.termuxify" ]; then
  mv "$HOME/.termux-designer" "$HOME/.termuxify"
  for rc in "$HOME/.bashrc" "$HOME/.zshrc"; do
    [ -f "$rc" ] && sed -i 's/termux-designer/termuxify/g' "$rc"
  done
fi
mkdir -p "$TERMUX_DIR" "$TD_DIR" "$BACKUP_DIR"

# ---------- UI ----------
R=$'\e[0m'; B=$'\e[1m'; DIM=$'\e[2m'
RED=$'\e[38;5;203m'; GRN=$'\e[38;5;84m'; YLW=$'\e[38;5;221m'
BLU=$'\e[38;5;75m'; MAG=$'\e[38;5;177m'; CYN=$'\e[38;5;80m'
BAR="${DIM}│${R}"
W=44

ok()   { echo -e " ${GRN}✔${R} $*"; }
err()  { echo -e " ${RED}✘${R} $*"; }
info() { echo -e " ${BLU}●${R} $*"; }
warn() { echo -e " ${YLW}!${R} $*"; }
pause(){ echo; read -rp "${MAG}›${R}  ${DIM}↵ Enter to go back${R} " _; }

set_width() {
  local c=""
  c=$(stty size 2>/dev/null </dev/tty | awk '{print $2}')
  [[ "$c" =~ ^[0-9]+$ ]] && (( c > 0 )) || c="${COLUMNS:-}"
  [[ "$c" =~ ^[0-9]+$ ]] && (( c > 0 )) || c=$(tput cols 2>/dev/null </dev/tty)
  [[ "$c" =~ ^[0-9]+$ ]] || c=44
  W=$(( c - 2 )); (( W > 56 )) && W=56; (( W < 30 )) && W=30
}

hr() { # count [char]
  local s; printf -v s '%*s' "$1" ''
  printf '%s' "${s// /${2:-─}}"
}

# horizontal gradient: pink -> purple -> cyan (no trailing newline)
grad() {
  local t="$1" len=${#1} n i p q r g b
  n=$len; (( n < 2 )) && n=2
  for ((i=0; i<len; i++)); do
    p=$(( i * 100 / (n - 1) ))
    if (( p < 50 )); then
      q=$(( p * 2 ));        r=$(( 255 - 133 * q / 100 )); g=$(( 95 - 3 * q / 100 ));   b=$(( 158 + 97 * q / 100 ))
    else
      q=$(( (p - 50) * 2 )); r=$(( 122 - 122 * q / 100 )); g=$(( 92 + 137 * q / 100 )); b=255
    fi
    printf '\e[38;2;%d;%d;%dm%s' "$r" "$g" "$b" "${t:$i:1}"
  done
  printf '\e[0m'
}

# compact header for sub-menus
header() {
  clear; set_width; echo
  printf ' '; grad "◆ T E R M U X I F Y"
  printf '  %sv%s%s\n\n' "$DIM" "$VERSION" "$R"
}

# full logo for the main menu
banner() {
  clear; set_width; echo
  printf '  '; grad "$(hr 26 ━)"; echo
  printf '  '; grad "╔╦╗╔═╗╦═╗╔╦╗╦ ╦═╗ ╦╦╔═╗╦ ╦"; echo
  printf '  '; grad " ║ ║╣ ╠╦╝║║║║ ║╔╩╦╝║╠╣ ╚╦╝"; echo
  printf '  '; grad " ╩ ╚═╝╩╚═╩ ╩╚═╝╩ ╚═╩╚   ╩ "; echo
  printf '  '; grad "$(hr 26 ━)"; echo
  printf '  %sterminal styling toolkit • v%s%s\n' "$DIM" "$VERSION" "$R"
  printf '  %sCreated by %sNabil Rahman%s\n\n' "$DIM" "$R$B" "$R"
}

title() { # name [hint]
  local n=$(( W - ${#1} - 5 ))
  [ -n "$2" ] && n=$(( n - ${#2} - 3 ))
  (( n < 3 )) && n=3
  printf ' %s╭─%s %s%s%s%s' "$DIM" "$R" "$MAG" "$B" "$1" "$R"
  [ -n "$2" ] && printf ' %s· %s%s' "$DIM" "$2" "$R"
  printf ' %s' "$DIM"; hr "$n"; printf '%s\n' "$R"
}

item() { printf ' %s %s%s%-3s%s %s\n' "$BAR" "$CYN" "$B" "$1" "$R" "$2"; }

endbox() { printf ' %s╰' "$DIM"; hr $(( W - 2 )); printf '%s\n' "$R"; }

spin() { # message command...
  local msg="$1"; shift
  "$@" >/dev/null 2>&1 </dev/null &
  local pid=$! i=0
  local f=(⠋ ⠙ ⠹ ⠸ ⠼ ⠴ ⠦ ⠧ ⠇ ⠏)
  while kill -0 "$pid" 2>/dev/null; do
    printf '\r %s%s%s %s' "$CYN" "${f[$((i % 10))]}" "$R" "$msg"
    i=$((i + 1)); sleep 0.1
  done
  wait "$pid"; local rc=$?
  printf '\r\e[K'
  return $rc
}

# ---------- helpers ----------
hex2rgb() { local h="${1#\#}"; printf '%d;%d;%d' "0x${h:0:2}" "0x${h:2:2}" "0x${h:4:2}"; }

need_pkg() {
  local p="${2:-$1}"
  command -v "$1" >/dev/null 2>&1 && return 0
  if spin "Installing $p..." pkg install -y "$p"; then ok "$p installed"; else err "Failed to install $p"; return 1; fi
}

reload() { command -v termux-reload-settings >/dev/null && termux-reload-settings; }

backup() {
  local ts; ts=$(date +%Y%m%d-%H%M%S)
  local d="$BACKUP_DIR/$ts"; mkdir -p "$d"
  for f in colors.properties termux.properties font.ttf; do
    [ -f "$TERMUX_DIR/$f" ] && cp "$TERMUX_DIR/$f" "$d/"
  done
  [ -f "$HOME/.bashrc" ] && cp "$HOME/.bashrc" "$d/"
  ok "Backup saved: $d"
}

# ---------- color schemes ----------
# format: bg fg cursor c0 c1 ... c15
declare -A SCHEMES=(
[Dracula]="#282a36 #f8f8f2 #f8f8f2 #21222c #ff5555 #50fa7b #f1fa8c #bd93f9 #ff79c6 #8be9fd #f8f8f2 #6272a4 #ff6e6e #69ff94 #ffffa5 #d6acff #ff92df #a4ffff #ffffff"
[Nord]="#2e3440 #d8dee9 #d8dee9 #3b4252 #bf616a #a3be8c #ebcb8b #81a1c1 #b48ead #88c0d0 #e5e9f0 #4c566a #bf616a #a3be8c #ebcb8b #81a1c1 #b48ead #8fbcbb #eceff4"
[Gruvbox]="#282828 #ebdbb2 #ebdbb2 #282828 #cc241d #98971a #d79921 #458588 #b16286 #689d6a #a89984 #928374 #fb4934 #b8bb26 #fabd2f #83a598 #d3869b #8ec07c #ebdbb2"
[Tokyo-Night]="#1a1b26 #c0caf5 #c0caf5 #15161e #f7768e #9ece6a #e0af68 #7aa2f7 #bb9af7 #7dcfff #a9b1d6 #414868 #f7768e #9ece6a #e0af68 #7aa2f7 #bb9af7 #7dcfff #c0caf5"
[Catppuccin-Mocha]="#1e1e2e #cdd6f4 #f5e0dc #45475a #f38ba8 #a6e3a1 #f9e2af #89b4fa #f5c2e7 #94e2d5 #bac2de #585b70 #f38ba8 #a6e3a1 #f9e2af #89b4fa #f5c2e7 #94e2d5 #a6adc8"
[One-Dark]="#282c34 #abb2bf #528bff #282c34 #e06c75 #98c379 #e5c07b #61afef #c678dd #56b6c2 #abb2bf #5c6370 #e06c75 #98c379 #e5c07b #61afef #c678dd #56b6c2 #ffffff"
[Hacker-Green]="#000000 #00ff41 #00ff41 #000000 #ff0033 #00ff41 #aaff00 #0077ff #cc00ff #00ffd5 #b0ffb0 #333333 #ff5577 #66ff88 #ddff55 #55aaff #dd66ff #66ffe6 #ffffff"
[Cyberpunk]="#0b0b14 #00f0ff #ff2a6d #0b0b14 #ff2a6d #05ffa1 #f9f002 #3a7bff #d300c5 #00f0ff #d1f7ff #3a3a5c #ff6b9a #55ffc0 #fff75e #6b9bff #ee55e0 #66f6ff #ffffff"
)
SCHEME_ORDER=(Dracula Nord Gruvbox Tokyo-Night Catppuccin-Mocha One-Dark Hacker-Green Cyberpunk)
THEME_DIR="$TD_DIR/themes"; mkdir -p "$THEME_DIR"
load_custom_themes() {
  local f n
  for f in "$THEME_DIR"/*.theme; do
    [ -f "$f" ] || continue
    n=$(basename "$f" .theme); SCHEMES[$n]=$(cat "$f")
    [[ " ${SCHEME_ORDER[*]} " == *" $n "* ]] || SCHEME_ORDER+=("$n")
  done
}
load_custom_themes

preview_scheme() {
  local i
  local -a c=(${SCHEMES[$1]})
  printf "  \e[48;2;%sm\e[38;2;%sm  %-18s \e[0m " "$(hex2rgb "${c[0]}")" "$(hex2rgb "${c[1]}")" "$1"
  for i in {3..10}; do printf "\e[48;2;%sm  \e[0m" "$(hex2rgb "${c[$i]}")"; done
  echo
}

apply_scheme() {
  local name="$1"; local -a c=(${SCHEMES[$name]})
  {
    echo "# Termuxify — $name"
    echo "background=${c[0]}"
    echo "foreground=${c[1]}"
    echo "cursor=${c[2]}"
    for i in {0..15}; do echo "color$i=${c[$((i+3))]}"; done
  } > "$TERMUX_DIR/colors.properties"
  echo "$name" > "$TD_DIR/current_scheme"
  reload; ok "Applied scheme: ${B}$name${R}"
}

menu_colors() {
  header; title "Color Schemes"
  local i=1
  for s in "${SCHEME_ORDER[@]}"; do printf " %s %s%s%2d%s" "$BAR" "$CYN" "$B" "$i" "$R"; preview_scheme "$s"; i=$((i+1)); done
  item "r" "Random scheme"
  item "c" "Create custom theme"
  item "i" "Import theme (file / URL)"
  item "e" "Export current theme"
  item "0" "Back"
  endbox; read -rp $'\n'"${MAG}❯${R} ${B}Choose${R} › " ch
  case "$ch" in
    0|"") return ;;
    c|C) custom_theme_builder; return ;;
    i|I) import_theme; return ;;
    e|E) export_theme; pause; return ;;
    r|R) apply_scheme "${SCHEME_ORDER[$((RANDOM % ${#SCHEME_ORDER[@]}))]}" ;;
    *) if [[ "$ch" =~ ^[0-9]+$ ]] && (( ch>=1 && ch<=${#SCHEME_ORDER[@]} )); then
         apply_scheme "${SCHEME_ORDER[$((ch-1))]}"
       else err "Invalid choice"; fi ;;
  esac
  pause
}

# ---------- fonts ----------
declare -A FONTS=(
[JetBrainsMono]="JetBrainsMono"
[FiraCode]="FiraCode"
[Hack]="Hack"
[Meslo]="Meslo"
[CascadiaCode]="CascadiaCode"
[IosevkaTerm]="IosevkaTerm"
[UbuntuMono]="UbuntuMono"
)
FONT_ORDER=(JetBrainsMono FiraCode Hack Meslo CascadiaCode IosevkaTerm UbuntuMono)

install_font() {
  local name="$1" zip="${FONTS[$1]}"
  need_pkg curl && need_pkg unzip || return 1
  local tmp; tmp=$(mktemp -d)
  if ! spin "Downloading $name Nerd Font..." curl -fsSL "https://github.com/ryanoasis/nerd-fonts/releases/latest/download/${zip}.zip" -o "$tmp/f.zip"; then
    err "Download failed (check internet)"; rm -rf "$tmp"; return 1
  fi
  unzip -qo "$tmp/f.zip" -d "$tmp/x"
  local f
  f=$(find "$tmp/x" -iname "*NerdFontMono-Regular.ttf" | head -n1)
  [ -z "$f" ] && f=$(find "$tmp/x" -iname "*NerdFont-Regular.ttf" | head -n1)
  [ -z "$f" ] && f=$(find "$tmp/x" -iname "*Regular*.ttf" | head -n1)
  [ -z "$f" ] && f=$(find "$tmp/x" -iname "*.ttf" | head -n1)
  if [ -z "$f" ]; then err "No .ttf found in archive"; rm -rf "$tmp"; return 1; fi
  cp "$f" "$TERMUX_DIR/font.ttf"; rm -rf "$tmp"
  echo "$name" > "$TD_DIR/current_font"
  reload; ok "Font applied: ${B}$name Nerd Font${R}"
}

menu_fonts() {
  header; title "Nerd Fonts" "needs internet"
  local i=1
  for f in "${FONT_ORDER[@]}"; do item "$i" "$f"; i=$((i+1)); done
  item "0" "Back"
  endbox; read -rp $'\n'"${MAG}❯${R} ${B}Choose${R} › " ch
  [[ "$ch" =~ ^[1-9]$ ]] && (( ch<=${#FONT_ORDER[@]} )) && install_font "${FONT_ORDER[$((ch-1))]}"
  pause
}

# ---------- prompt ----------
PROMPT_FILE="$TD_DIR/prompt.sh"
RC_MARK_BEGIN="# >>> termuxify >>>"
RC_MARK_END="# <<< termuxify <<<"

ensure_rc_hook() {
  for rc in "$HOME/.bashrc" "$HOME/.zshrc"; do
    [ "$rc" = "$HOME/.zshrc" ] && [ ! -f "$rc" ] && continue
    touch "$rc"
    if ! grep -qF "$RC_MARK_BEGIN" "$rc"; then
      {
        echo ""; echo "$RC_MARK_BEGIN"
        echo '[ -f "$HOME/.termuxify/banner.sh" ] && . "$HOME/.termuxify/banner.sh"'
        echo '[ -n "$BASH_VERSION" ] && [ -f "$HOME/.termuxify/prompt.sh" ] && . "$HOME/.termuxify/prompt.sh"'
        echo '[ -n "$ZSH_VERSION" ] && [ -f "$HOME/.termuxify/starship_on" ] && command -v starship >/dev/null && eval "$(starship init zsh)"'
        echo "$RC_MARK_END"
      } >> "$rc"
    fi
  done
}

write_prompt() {
  rm -f "$TD_DIR/starship_on"
  case "$1" in
  minimal) cat > "$PROMPT_FILE" <<'EOF'
PS1='\[\e[1;32m\]❯\[\e[0m\] '
EOF
  ;;
  classic) cat > "$PROMPT_FILE" <<'EOF'
PS1='\[\e[1;36m\]\u\[\e[0m\]@\[\e[1;35m\]termux\[\e[0m\]:\[\e[1;34m\]\w\[\e[0m\]\$ '
EOF
  ;;
  git) cat > "$PROMPT_FILE" <<'EOF'
__td_git() { local b; b=$(git symbolic-ref --short HEAD 2>/dev/null) && echo " ($b)"; }
PS1='\[\e[1;34m\]\w\[\e[1;33m\]$(__td_git)\[\e[0m\]\n\[\e[1;32m\]❯\[\e[0m\] '
EOF
  ;;
  two-line) cat > "$PROMPT_FILE" <<'EOF'
__td_git() { local b; b=$(git symbolic-ref --short HEAD 2>/dev/null) && echo " $b"; }
__td_ec()  { [ "$1" -eq 0 ] && printf '\e[1;32m✔' || printf '\e[1;31m✘%s' "$1"; }
PROMPT_COMMAND='__ec=$?'
PS1='\[\e[1;35m\]╭─\[\e[1;36m\]\u\[\e[0m\] in \[\e[1;34m\]\w\[\e[1;33m\]$(__td_git)\[\e[0m\] \[$(__td_ec $__ec)\[\e[0m\]\n\[\e[1;35m\]╰─\[\e[1;32m\]❯\[\e[0m\] '
EOF
  ;;
  powerline) cat > "$PROMPT_FILE" <<'EOF'
# needs a Nerd Font
PS1='\[\e[44;30m\] \u \[\e[34;46m\]\ue0b0\[\e[30;46m\] \w \[\e[36;49m\]\ue0b0\[\e[0m\] '
EOF
  ;;
  hacker) cat > "$PROMPT_FILE" <<'EOF'
PS1='\[\e[0;32m\]┌──(\[\e[1;31m\]root㉿termux\[\e[0;32m\])-[\[\e[1;37m\]\w\[\e[0;32m\]]\n└─\[\e[1;31m\]#\[\e[0m\] '
EOF
  ;;
  esac
}

menu_prompt() {
  header; title "Prompt Styles"
  item "1" "minimal      ❯"
  item "2" "classic      user@termux:~\$"
  item "3" "git          path (branch) + ❯"
  item "4" "two-line     ╭─ user in path branch ✔"
  item "5" "powerline    (needs Nerd Font)"
  item "6" "hacker       Kali-style"
  item "7" "starship     (installs starship, full-featured)"
  item "8" "restore default prompt"
  item "0" "Back"
  endbox; read -rp $'\n'"${MAG}❯${R} ${B}Choose${R} › " ch
  local names=(x minimal classic git two-line powerline hacker)
  case "$ch" in
    [1-6]) ensure_rc_hook; write_prompt "${names[$ch]}"; ok "Prompt set: ${names[$ch]} — restart Termux to see it" ;;
    7) need_pkg starship && {
         ensure_rc_hook
         echo 'eval "$(starship init bash)"' > "$PROMPT_FILE"; touch "$TD_DIR/starship_on"
         ok "Starship enabled — restart Termux"; } ;;
    8) rm -f "$PROMPT_FILE"; ok "Default prompt restored — restart Termux" ;;
  esac
  pause
}

# ---------- welcome banner ----------
BANNER_DIR="$TD_DIR/banners"

gen_banners() {
  mkdir -p "$BANNER_DIR"

  # --- shared device-info helpers (card + android banners) ---
  cat > "$TD_DIR/infolib.sh" <<'BEOF'
TI_ALL="user device android kernel cpu ram storage battery uptime ip shell packages termux date"
ti_label() {
  case "$1" in
    user) echo "User";; device) echo "Device";; android) echo "Android";; kernel) echo "Kernel";;
    cpu) echo "CPU";; ram) echo "RAM";; storage) echo "Storage";; battery) echo "Battery";;
    uptime) echo "Uptime";; ip) echo "Local IP";; shell) echo "Shell";; packages) echo "Packages";;
    termux) echo "Termux";; date) echo "Date";;
  esac
}
ti_enabled() { cat "$HOME/.termuxify/card_fields" 2>/dev/null || echo "user device android kernel ram storage uptime date"; }
ti_get() {
  case "$1" in
    user) whoami ;;
    device)
      local b m
      b=$(getprop ro.product.brand 2>/dev/null | awk '{print toupper(substr($0,1,1)) substr($0,2)}')
      m=$(getprop ro.product.model 2>/dev/null)
      echo "$b $m" | sed 's/^ *//;s/ *$//' ;;
    android)
      local v s
      v=$(getprop ro.build.version.release 2>/dev/null); s=$(getprop ro.build.version.sdk 2>/dev/null)
      [ -n "$v" ] && echo "$v (API $s)" ;;
    kernel) uname -r ;;
    cpu) echo "$(uname -m) • $(nproc 2>/dev/null || echo '?') cores" ;;
    ram) free -m 2>/dev/null | awk '/Mem:/ {printf "%d/%d MB (%d%%)", $3, $2, $3*100/$2}' ;;
    storage) df -h "$HOME" 2>/dev/null | awk 'NR==2 {print $3"/"$2" ("$5")"}' ;;
    battery)
      if command -v termux-battery-status >/dev/null 2>&1; then
        timeout 3 termux-battery-status 2>/dev/null | awk -F'[:,]' '/"percentage"/ {gsub(/ /,"",$2); p=$2} /"status"/ {gsub(/[ "]/,"",$2); s=tolower($2)} END {if (p != "") print p"% "s}'
      elif [ -r /sys/class/power_supply/battery/capacity ]; then
        echo "$(cat /sys/class/power_supply/battery/capacity)%"
      fi ;;
    uptime) uptime -p 2>/dev/null | sed 's/^up //' ;;
    ip)
      local a
      a=$(ip -4 route get 1.1.1.1 2>/dev/null | awk '{for (i=1;i<=NF;i++) if ($i=="src") {print $(i+1); exit}}')
      [ -z "$a" ] && a=$(ifconfig 2>/dev/null | awk '/inet / && $2!="127.0.0.1" {print $2; exit}')
      [ -z "$a" ] && command -v termux-wifi-connectioninfo >/dev/null 2>&1 && a=$(timeout 3 termux-wifi-connectioninfo 2>/dev/null | grep -m1 '"ip"' | tr -dc '0-9.')
      echo "$a" ;;
    shell) basename "${SHELL:-bash}" ;;
    packages) dpkg -l 2>/dev/null | grep -c '^ii' ;;
    termux) [ -n "$TERMUX_VERSION" ] && echo "$TERMUX_VERSION" ;;
    date) date '+%a, %d %b %Y %H:%M' ;;
  esac
}
BEOF

  # --- info card (fields are customizable) ---
  cat > "$BANNER_DIR/card.sh" <<'BEOF'
. "$HOME/.termuxify/infolib.sh"
clear
printf -v _l '%*s' 40 ''
printf '\e[1;35m╭%s╮\e[0m\n' "${_l// /─}"
for _f in $(ti_enabled); do
  _v=$(ti_get "$_f")
  [ -z "$_v" ] && continue
  printf '\e[1;35m│\e[0m \e[1;36m%-9s\e[0m %-28s \e[1;35m│\e[0m\n' "$(ti_label "$_f")" "${_v:0:28}"
done
printf '\e[1;35m╰%s╯\e[0m\n\n' "${_l// /─}"
unset _l _f _v
BEOF

  # --- android neofetch-style banner (bash-only implementation) ---
  cat > "$BANNER_DIR/droid.bash" <<'BEOF'
. "$HOME/.termuxify/infolib.sh"
G=$'\e[1;32m'; C=$'\e[1;36m'; M=$'\e[1;35m'; D=$'\e[2m'; Z=$'\e[0m'
art=(
'      \   /'
'    .--\_/--.'
'   /  o   o  \'
'  |    ___    |'
'   \_________/'
'  |===========|'
'  |           |'
'  |===========|'
'     |_|  |_|'
)
rows=()
rows+=("${G}$(whoami)${Z}@${G}$(ti_get device)${Z}")
rows+=("${D}──────────────────${Z}")
for f in $(ti_enabled); do
  [ "$f" = user ] || [ "$f" = device ] && continue
  v=$(ti_get "$f"); [ -z "$v" ] && continue
  rows+=("${C}$(ti_label "$f")${Z}: ${v}")
done
n=${#art[@]}; (( ${#rows[@]} > n )) && n=${#rows[@]}
clear
for ((i=0; i<n; i++)); do
  printf '%s%-18s%s  %s\n' "$G" "${art[$i]:-}" "$Z" "${rows[$i]:-}"
done
echo
BEOF
  printf 'bash "$HOME/.termuxify/banners/droid.bash"\n' > "$BANNER_DIR/droid.sh"

  # --- fake hacker boot sequence ---
  cat > "$BANNER_DIR/boot.sh" <<'BEOF'
clear
for m in "Loading kernel modules" "Mounting /data/data/com.termux" "Starting network stack" "Spawning shell" "Checking integrity" "Access granted"; do
  printf '\e[1;32m[  OK  ]\e[0m %s\n' "$m"; sleep 0.12
done
echo
BEOF

  # --- matrix rain intro ---
  cat > "$BANNER_DIR/matrix.sh" <<'BEOF'
if command -v cmatrix >/dev/null; then timeout 2 cmatrix -ab 2>/dev/null; fi
clear
_n=$(cat "$HOME/.termuxify/banner_name" 2>/dev/null || whoami)
if command -v figlet >/dev/null; then printf '\e[1;32m'; figlet -f standard "$_n"; printf '\e[0m'; else printf '\e[1;32m== %s ==\e[0m\n' "$_n"; fi
printf '\e[2;32mWake up, %s...\e[0m\n\n' "$_n"
unset _n
BEOF

  # --- typewriter greeting ---
  cat > "$BANNER_DIR/typewriter.sh" <<'BEOF'
clear
_n=$(cat "$HOME/.termuxify/banner_name" 2>/dev/null || whoami)
_h=$(date +%H)
if   [ "$_h" -lt 12 ]; then _g="Good morning"
elif [ "$_h" -lt 17 ]; then _g="Good afternoon"
elif [ "$_h" -lt 21 ]; then _g="Good evening"
else _g="Burning the midnight oil"; fi
_msg="$_g, $_n. Ready to build something?"
printf '\e[1;36m'
for ((i=0; i<${#_msg}; i++)); do printf '%s' "${_msg:$i:1}"; sleep 0.025; done
printf '\e[0m\n\n'
unset _n _h _g _msg i
BEOF

  # --- big clock ---
  cat > "$BANNER_DIR/clock.sh" <<'BEOF'
clear
if command -v figlet >/dev/null; then
  if command -v lolcat >/dev/null; then date '+%H:%M' | figlet -f big | lolcat; else printf '\e[1;33m'; date '+%H:%M' | figlet -f big; printf '\e[0m'; fi
else
  printf '\e[1;33m%s\e[0m\n' "$(date '+%H:%M')"
fi
printf '\e[2m%s\e[0m\n\n' "$(date '+%A, %d %B %Y')"
BEOF

  # --- skull ---
  cat > "$BANNER_DIR/skull.sh" <<'BEOF'
clear
printf '\e[1;31m'
cat <<'ART'
      _,.-------.,_
   ,;~'             '~;,
 ,;                     ;,
;                         ;
,'                         ',
,;                           ;,
; ;      .           .      ; ;
| ;   ______       ______   ; |
|  `/~"     ~" . "~     "~\'  |
|  ~  ,-~~~^~, | ,~^~~~-,  ~  |
 |        |   }:{   |        |
 |        l   / | \   !        |
 .~  (__,.--" .^. "--.,__)  ~.
 |     ----;' / | \ `;-----    |
  \__.       \/^\/       .__/
   V| \                 / |V
    | |T~\___!___!___/~T| |
    | |`IIII_I_I_I_IIII'| |
    |  \,III I I I III,/  |
     \   `~~~~~~~~~~'    /
       \   .       .   /
         \.    ^    ./
           ^~~~^~~~^
ART
printf '\e[0m\n'
BEOF

  # --- fastfetch / neofetch style ---
  cat > "$BANNER_DIR/fetch.sh" <<'BEOF'
clear
if command -v fastfetch >/dev/null; then fastfetch; elif command -v neofetch >/dev/null; then neofetch; fi
BEOF

  # --- fortune + cowsay ---
  cat > "$BANNER_DIR/cow.sh" <<'BEOF'
clear
if command -v fortune >/dev/null && command -v cowsay >/dev/null; then
  fortune -s | cowsay -f "$(ls /data/data/com.termux/files/usr/share/cows 2>/dev/null | sed 's/\.cow$//' | shuf -n1)" 2>/dev/null || fortune -s | cowsay
fi
echo
BEOF
}

ART_LIST=(ghost cat rocket tux robot heart coffee hoodie android)

gen_art() {
  mkdir -p "$BANNER_DIR"
  cat > "$BANNER_DIR/art-ghost.sh" <<'BEOF'
_art() {
cat <<'ART'
    .-""""-.
   /  _  _  \
  |  (o)(o)  |
  |    __    |
  |   (__)   |
  |  /\/\/\  |
   \/\/  \/\/
ART
}
clear
if command -v lolcat >/dev/null; then _art | lolcat; else printf '\e[1;37m'; _art; printf '\e[0m'; fi
echo; unset -f _art
BEOF
  cat > "$BANNER_DIR/art-cat.sh" <<'BEOF'
_art() {
cat <<'ART'
   /\_/\
  ( o.o )
   > ^ <
  /|   |\
 (_|   |_)
ART
}
clear
if command -v lolcat >/dev/null; then _art | lolcat; else printf '\e[1;33m'; _art; printf '\e[0m'; fi
echo; unset -f _art
BEOF
  cat > "$BANNER_DIR/art-rocket.sh" <<'BEOF'
_art() {
cat <<'ART'
       /\
      /  \
     | () |
     |    |
    /| /\ |\
   / |/  \| \
  /__|____|__\
     /_||_\
      (  )
       ||
ART
}
clear
if command -v lolcat >/dev/null; then _art | lolcat; else printf '\e[1;31m'; _art; printf '\e[0m'; fi
echo; unset -f _art
BEOF
  cat > "$BANNER_DIR/art-tux.sh" <<'BEOF'
_art() {
cat <<'ART'
     .--.
    |o_o |
    |:_/ |
   //   \ \
  (|     | )
 /'\_   _/`\
 \___)=(___/
ART
}
clear
if command -v lolcat >/dev/null; then _art | lolcat; else printf '\e[1;36m'; _art; printf '\e[0m'; fi
echo; unset -f _art
BEOF
  cat > "$BANNER_DIR/art-robot.sh" <<'BEOF'
_art() {
cat <<'ART'
       [ ]
    .--'-'--.
   | (o) (o) |
   |   ___   |
   |  |___|  |
    '--. .--'
    /|     |\
   /_|_____|_\
ART
}
clear
if command -v lolcat >/dev/null; then _art | lolcat; else printf '\e[1;32m'; _art; printf '\e[0m'; fi
echo; unset -f _art
BEOF
  cat > "$BANNER_DIR/art-heart.sh" <<'BEOF'
_art() {
cat <<'ART'
   .:::.   .:::.
  ::::::::.::::::::
  :::::::::::::::::
  ':::::::::::::::'
    ':::::::::::'
      ':::::::'
        ':::'
          ':'
ART
}
clear
if command -v lolcat >/dev/null; then _art | lolcat; else printf '\e[1;35m'; _art; printf '\e[0m'; fi
echo; unset -f _art
BEOF
  cat > "$BANNER_DIR/art-coffee.sh" <<'BEOF'
_art() {
cat <<'ART'
      ( (
       ) )
    ..........
    |        |]
    \        /
     `------'
ART
}
clear
if command -v lolcat >/dev/null; then _art | lolcat; else printf '\e[1;33m'; _art; printf '\e[0m'; fi
echo; unset -f _art
BEOF
  cat > "$BANNER_DIR/art-hoodie.sh" <<'BEOF'
_art() {
cat <<'ART'
      _____
     /     \
    | () () |
     \  ^  /
      |||||
    __|||||__
   /  hacker  \
  /_____________\
ART
}
clear
if command -v lolcat >/dev/null; then _art | lolcat; else printf '\e[1;32m'; _art; printf '\e[0m'; fi
echo; unset -f _art
BEOF
  cat > "$BANNER_DIR/art-android.sh" <<'BEOF'
_art() {
cat <<'ART'
     \  _  /
   .-'' '' -.
  |  o   o  |
  '---------'
   |       |
 |-|       |-|
    |_| |_|
ART
}
clear
if command -v lolcat >/dev/null; then _art | lolcat; else printf '\e[1;32m'; _art; printf '\e[0m'; fi
echo; unset -f _art
BEOF
}

menu_art() {
  header; title "ASCII Art Gallery"
  gen_art
  local i=1 a
  for a in "${ART_LIST[@]}"; do item "$i" "$a"; i=$((i+1)); done
  item "0" "Back"
  endbox; read -rp $'\n'"${MAG}❯${R} ${B}Choose${R} › " ch
  if [[ "$ch" =~ ^[0-9]+$ ]] && (( ch>=1 && ch<=${#ART_LIST[@]} )); then
    local n="${ART_LIST[$((ch-1))]}"
    . "$BANNER_DIR/art-$n.sh"
    read -rp "${MAG}›${R} Use this as your banner? (y/N): " y
    [[ "$y" =~ ^[Yy]$ ]] && set_banner "art-$n"
  fi
}

customize_info() {
  gen_banners
  . "$TD_DIR/infolib.sh"
  local cur sel i f mark out n
  local -a fl
  cur=" $(ti_enabled) "
  fl=($TI_ALL)
  while true; do
    header; title "Info Fields" "toggle by number"
    i=1
    for f in "${fl[@]}"; do
      if [[ "$cur" == *" $f "* ]]; then mark="${GRN}✔${R}"; else mark="${DIM}○${R}"; fi
      item "$i" "$mark $(ti_label "$f")"
      i=$((i + 1))
    done
    item "s" "Save & preview"
    item "0" "Cancel"
    endbox
    echo -e " ${DIM}Used by the Info card and Android info banners.${R}"
    echo -e " ${DIM}Battery needs: pkg install termux-api (+ Termux:API app)${R}"
    read -rp $'\n'"${MAG}❯${R} ${B}Toggle${R} (e.g. 2 4 6) › " sel
    case "$sel" in
      0|"") return ;;
      s|S)
        out=""
        for f in "${fl[@]}"; do [[ "$cur" == *" $f "* ]] && out="$out $f"; done
        echo "${out# }" > "$TD_DIR/card_fields"
        ok "Saved"
        . "$BANNER_DIR/card.sh"
        pause; return ;;
      *)
        for n in $sel; do
          if [[ "$n" =~ ^[0-9]+$ ]] && (( n >= 1 && n <= ${#fl[@]} )); then
            f="${fl[$((n - 1))]}"
            if [[ "$cur" == *" $f "* ]]; then cur="${cur/ $f / }"; else cur="$cur$f "; fi
          fi
        done ;;
    esac
  done
}

set_banner() { # $1 = banner script name (without .sh), or "random"
  ensure_rc_hook; gen_banners; gen_art
  if [ "$1" = "random" ]; then
    cat > "$TD_DIR/banner.sh" <<'BEOF'
_f=$(find "$HOME/.termuxify/banners" -name '*.sh' ! -name fetch.sh ! -name cow.sh ! -name custom.sh 2>/dev/null | shuf -n1)
[ -n "$_f" ] && . "$_f"
unset _f
BEOF
  else
    echo ". \"$BANNER_DIR/$1.sh\"" > "$TD_DIR/banner.sh"
  fi
  touch "$HOME/.hushlogin"
  ok "Banner set: ${B}$1${R} — restart Termux to see it"
}

menu_banner() {
  header; title "Welcome Banners"
  item "1" "Figlet text (pick a font, rainbow if lolcat)"
  item "2" "Info card (device, Android, RAM, battery...)"
  item "3" "Hacker boot sequence"
  item "4" "Matrix rain intro + name"
  item "5" "Typewriter greeting (time-aware)"
  item "6" "Big clock"
  item "7" "Skull ASCII"
  item "8" "Fastfetch"
  item "9" "Fortune + random cowsay"
  item "10" "Custom ASCII file"
  item "11" "Random banner every session"
  item "12" "Preview current banner"
  item "13" "Disable banner"
  item "14" "ASCII art gallery (ghost, cat, rocket, tux, robot...)"
  item "15" "Android info (robot + device details)"
  item "16" "Customize info fields (card + Android)"
  item "0" "Back"
  endbox; read -rp $'\n'"${MAG}❯${R} ${B}Choose${R} › " ch
  case "$ch" in
    1) need_pkg figlet || { pause; return; }
       need_pkg ruby >/dev/null 2>&1 && gem install lolcat >/dev/null 2>&1
       read -rp "${MAG}›${R} Text [Termux]: " t; t=${t:-Termux}
       echo "Fonts: 1) standard 2) slant 3) big 4) block 5) shadow 6) lean 7) script"
       read -rp "${MAG}›${R} Font [1]: " f
       local fonts=(x standard slant big block shadow lean script); local fn=${fonts[${f:-1}]:-standard}
       echo "$t" > "$TD_DIR/banner_text"; echo "$fn" > "$TD_DIR/banner_font"
       gen_banners
       cat > "$BANNER_DIR/figlet.sh" <<'BEOF'
clear
_t=$(cat "$HOME/.termuxify/banner_text" 2>/dev/null || echo Termux)
_f=$(cat "$HOME/.termuxify/banner_font" 2>/dev/null || echo standard)
if command -v lolcat >/dev/null; then figlet -f "$_f" "$_t" | lolcat; else printf '\e[1;35m'; figlet -f "$_f" "$_t"; printf '\e[0m'; fi
printf '\e[2m%s  •  %s\e[0m\n\n' "$(date '+%A, %d %B %Y')" "$(uname -m)"
unset _t _f
BEOF
       set_banner figlet ;;
    2) set_banner card ;;
    3) set_banner boot ;;
    4) need_pkg cmatrix; need_pkg figlet
       read -rp "${MAG}›${R} Your name: " n; echo "${n:-$(whoami)}" > "$TD_DIR/banner_name"; set_banner matrix ;;
    5) read -rp "${MAG}›${R} Your name: " n; echo "${n:-$(whoami)}" > "$TD_DIR/banner_name"; set_banner typewriter ;;
    6) need_pkg figlet; set_banner clock ;;
    7) set_banner skull ;;
    8) need_pkg fastfetch && set_banner fetch ;;
    9) need_pkg fortune && need_pkg cowsay && set_banner cow ;;
    10) read -rp "${MAG}›${R} Path to your .txt ASCII art: " p
        p="${p/#\~/$HOME}"
        if [ -f "$p" ]; then
          gen_banners; cp "$p" "$TD_DIR/custom_art.txt"
          printf 'clear\ncat "$HOME/.termuxify/custom_art.txt"\necho\n' > "$BANNER_DIR/custom.sh"
          set_banner custom
        else err "File not found: $p"; fi ;;
    11) need_pkg figlet; set_banner random ;;
    12) [ -f "$TD_DIR/banner.sh" ] && { . "$TD_DIR/banner.sh"; } || err "No banner set" ;;
    13) rm -f "$TD_DIR/banner.sh"; ok "Banner disabled" ;;
    14) menu_art; pause ;;
    15) set_banner droid ;;
    16) customize_info; return ;;
    *) return ;;
  esac
  pause
}

# ---------- extra keys & behavior ----------
menu_keys() {
  header; title "Extra Keys & Behavior"
  item "1" "Developer keys   ESC TAB CTRL ALT | ← ↓ ↑ → / - ~"
  item "2" "Hacker keys      two rows (ESC / - | HOME UP END PGUP)"
  item "3" "Minimal keys     ESC CTRL TAB"
  item "4" "Cursor style     (block / bar / underline)"
  item "5" "Disable bell & set fullscreen"
  item "0" "Back"
  endbox; read -rp $'\n'"${MAG}❯${R} ${B}Choose${R} › " ch
  local p="$TERMUX_DIR/termux.properties"; touch "$p"
  setprop() { # key value
    sed -i "/^#\? *$1 *=/d" "$p"; echo "$1 = $2" >> "$p"
  }
  case "$ch" in
    1) setprop extra-keys "[['ESC','TAB','CTRL','ALT','-','/','|','~'],['LEFT','DOWN','UP','RIGHT','HOME','END','PGUP','PGDN']]" ;;
    2) setprop extra-keys "[['ESC','/','-','HOME','UP','END','PGUP'],['TAB','CTRL','ALT','LEFT','DOWN','RIGHT','PGDN']]" ;;
    3) setprop extra-keys "[['ESC','CTRL','TAB']]" ;;
    4) echo " 1) block   2) bar   3) underline"; read -rp "${MAG}›${R} Cursor [1-3]: " c
       case "$c" in 1) setprop terminal-cursor-style block;; 2) setprop terminal-cursor-style bar;; 3) setprop terminal-cursor-style underline;; esac ;;
    5) setprop bell-character ignore; setprop fullscreen true; setprop use-fullscreen-workaround true ;;
    *) return ;;
  esac
  reload; ok "Applied"; pause
}

# ---------- one-click presets ----------
menu_presets() {
  header; title "One-Click Presets"
  item "1" "Hacker      (Hacker-Green + hacker prompt + FiraCode)"
  item "2" "Modern Dev  (Tokyo-Night + two-line prompt + JetBrainsMono)"
  item "3" "Cozy        (Catppuccin + git prompt + Meslo)"
  item "0" "Back"
  endbox; read -rp $'\n'"${MAG}❯${R} ${B}Choose${R} › " ch
  case "$ch" in
    1) backup; apply_scheme Hacker-Green; ensure_rc_hook; write_prompt hacker; set_banner boot; install_font FiraCode ;;
    2) backup; apply_scheme Tokyo-Night; ensure_rc_hook; write_prompt two-line; set_banner card; install_font JetBrainsMono ;;
    3) backup; apply_scheme Catppuccin-Mocha; ensure_rc_hook; write_prompt git; set_banner clock; install_font Meslo ;;
    *) return ;;
  esac
  ok "Preset applied — restart Termux"; pause
}

# ---------- backup / restore / reset ----------
menu_backup() {
  header; title "Backup / Restore / Reset"
  item "1" "Create backup"
  item "2" "Restore latest backup"
  item "3" "Reset everything to default"
  item "0" "Back"
  endbox; read -rp $'\n'"${MAG}❯${R} ${B}Choose${R} › " ch
  case "$ch" in
    1) backup ;;
    2) local last; last=$(ls -1 "$BACKUP_DIR" 2>/dev/null | tail -n1)
       if [ -z "$last" ]; then err "No backups found"; else
         cp "$BACKUP_DIR/$last/"{colors.properties,termux.properties,font.ttf} "$TERMUX_DIR/" 2>/dev/null
         [ -f "$BACKUP_DIR/$last/.bashrc" ] && cp "$BACKUP_DIR/$last/.bashrc" "$HOME/.bashrc"
         reload; ok "Restored: $last"; fi ;;
    3) read -rp "${MAG}›${R} Reset all designs? (y/N): " y
       if [[ "$y" =~ ^[Yy]$ ]]; then
         backup
         rm -f "$TERMUX_DIR/colors.properties" "$TERMUX_DIR/font.ttf" "$TD_DIR/prompt.sh" "$TD_DIR/banner.sh"
         reload; ok "Reset done — restart Termux"
       fi ;;
  esac
  pause
}

# ---------- custom themes ----------
is_hex() { [[ "$1" =~ ^#?[0-9a-fA-F]{6}$ ]]; }
norm_hex() { local h="${1#\#}"; echo "#${h,,}"; }

save_theme() { # name, "19 values"
  echo "$2" > "$THEME_DIR/$1.theme"
  SCHEMES[$1]="$2"
  [[ " ${SCHEME_ORDER[*]} " == *" $1 "* ]] || SCHEME_ORDER+=("$1")
}

custom_theme_builder() {
  header; title "Custom Theme Builder"; endbox
  read -rp "${MAG}›${R} Theme name (letters, numbers, - _): " name
  [[ "$name" =~ ^[A-Za-z0-9_-]+$ ]] || { err "Invalid name"; pause; return; }
  echo; local i=1 s
  for s in "${SCHEME_ORDER[@]}"; do printf " %s %s%s%2d%s" "$BAR" "$CYN" "$B" "$i" "$R"; preview_scheme "$s"; i=$((i+1)); done
  read -rp $'\n'"Start from which base? [1]: " b; b=${b:-1}
  local base="${SCHEME_ORDER[$((b-1))]}"; [ -z "$base" ] && base="${SCHEME_ORDER[0]}"
  local -a c=(${SCHEMES[$base]})
  local -a labels=(background foreground cursor)
  for i in {0..15}; do labels+=("color$i"); done
  local n=3
  read -rp "${MAG}›${R} Edit all 16 palette colors too? (y/N): " y
  [[ "$y" =~ ^[Yy]$ ]] && n=19
  echo -e "${DIM}Press Enter to keep the value shown. Format: #rrggbb${R}\n"
  local k v
  for ((k=0; k<n; k++)); do
    printf "  \e[48;2;%sm   \e[0m " "$(hex2rgb "${c[$k]}")"
    read -rp "${labels[$k]} [${c[$k]}]: " v
    if [ -n "$v" ]; then
      if is_hex "$v"; then c[$k]=$(norm_hex "$v"); else err "Not a valid hex, kept ${c[$k]}"; fi
    fi
  done
  save_theme "$name" "${c[*]}"
  ok "Theme saved: $name"
  read -rp "${MAG}›${R} Apply now? (Y/n): " y
  [[ "$y" =~ ^[Nn]$ ]] || apply_scheme "$name"
  pause
}

parse_theme() { # reads theme text on stdin, prints 19 values
  local txt k v; local -a out=()
  txt=$(cat)
  if grep -q '^background' <<<"$txt"; then
    for k in background foreground cursor color{0..15}; do
      v=$(grep -m1 "^$k *=" <<<"$txt" | cut -d= -f2 | tr -d ' \r')
      [ -z "$v" ] && [ "$k" = cursor ] && v=$(grep -m1 '^foreground *=' <<<"$txt" | cut -d= -f2 | tr -d ' \r')
      out+=("$v")
    done
    echo "${out[*]}"
  else
    echo $txt
  fi
}

import_theme() {
  header; title "Import Theme"; endbox
  echo "Accepts a Termux colors.properties file or a .theme file (19 hex values)."
  read -rp "${MAG}›${R} File path or URL: " src
  local content name
  if [[ "$src" == http* ]]; then
    content=$(curl -fsSL "$src") || { err "Download failed"; pause; return; }
  else
    src="${src/#\~/$HOME}"
    [ -f "$src" ] || { err "File not found"; pause; return; }
    content=$(cat "$src")
  fi
  local vals; vals=$(parse_theme <<<"$content")
  local -a v=($vals); local ok_=1 x
  [ "${#v[@]}" -eq 19 ] || ok_=0
  for x in "${v[@]}"; do is_hex "$x" || ok_=0; done
  [ "$ok_" -eq 1 ] || { err "Invalid theme (need 19 valid hex colors)"; pause; return; }
  for i in "${!v[@]}"; do v[$i]=$(norm_hex "${v[$i]}"); done
  read -rp "${MAG}›${R} Name for this theme: " name
  [[ "$name" =~ ^[A-Za-z0-9_-]+$ ]] || { err "Invalid name"; pause; return; }
  save_theme "$name" "${v[*]}"; ok "Imported: $name"
  read -rp "${MAG}›${R} Apply now? (Y/n): " y
  [[ "$y" =~ ^[Nn]$ ]] || apply_scheme "$name"
  pause
}

export_theme() {
  [ -f "$TERMUX_DIR/colors.properties" ] || { err "No theme applied yet"; return; }
  local n; n=$(cat "$TD_DIR/current_scheme" 2>/dev/null || echo theme)
  local dest="$HOME/storage/shared/Download"; [ -d "$dest" ] || dest="$HOME"
  cp "$TERMUX_DIR/colors.properties" "$dest/termux-theme-$n.properties"
  ok "Exported: $dest/termux-theme-$n.properties"
}

# ---------- zsh ----------
ZSH_THEMES=(robbyrussell agnoster af-magic bira jonathan fino-time)

menu_zsh() {
  header; title "Zsh + Oh My Zsh"
  item "1" "Install Zsh + Oh My Zsh + plugins (autosuggestions, syntax highlighting)"
  item "2" "Change Oh My Zsh theme"
  item "3" "Use Starship prompt in Zsh"
  item "4" "Make Zsh the default shell"
  item "5" "Go back to Bash as default shell"
  item "0" "Back"
  endbox; read -rp $'\n'"${MAG}❯${R} ${B}Choose${R} › " ch
  case "$ch" in
    1) need_pkg zsh && need_pkg git || { pause; return; }
       [ -d "$HOME/.oh-my-zsh" ] || git clone --depth=1 https://github.com/ohmyzsh/ohmyzsh.git "$HOME/.oh-my-zsh" || { err "Clone failed"; pause; return; }
       local pl="$HOME/.oh-my-zsh/custom/plugins"
       [ -d "$pl/zsh-autosuggestions" ] || git clone --depth=1 https://github.com/zsh-users/zsh-autosuggestions "$pl/zsh-autosuggestions"
       [ -d "$pl/zsh-syntax-highlighting" ] || git clone --depth=1 https://github.com/zsh-users/zsh-syntax-highlighting "$pl/zsh-syntax-highlighting"
       [ -f "$HOME/.zshrc" ] && cp "$HOME/.zshrc" "$BACKUP_DIR/zshrc.$(date +%s)"
       cat > "$HOME/.zshrc" <<'ZEOF'
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="robbyrussell"
plugins=(git zsh-autosuggestions zsh-syntax-highlighting)
source "$ZSH/oh-my-zsh.sh"
ZEOF
       ensure_rc_hook
       ok "Zsh + Oh My Zsh installed. Run: zsh   (or option 4 to make it default)" ;;
    2) [ -f "$HOME/.zshrc" ] || { err "Install Zsh first (option 1)"; pause; return; }
       local i=1 t; for t in "${ZSH_THEMES[@]}"; do item "$i" "$t"; i=$((i+1)); done
       read -rp "${MAG}›${R} Theme: " n
       if [[ "$n" =~ ^[0-9]+$ ]] && (( n>=1 && n<=${#ZSH_THEMES[@]} )); then
         sed -i "s/^ZSH_THEME=.*/ZSH_THEME=\"${ZSH_THEMES[$((n-1))]}\"/" "$HOME/.zshrc"
         rm -f "$TD_DIR/starship_on"; ok "Theme set: ${ZSH_THEMES[$((n-1))]}"
       fi ;;
    3) need_pkg starship && { ensure_rc_hook; touch "$TD_DIR/starship_on"; ok "Starship enabled for Zsh"; } ;;
    4) need_pkg zsh && chsh -s zsh && ok "Default shell: zsh — restart Termux" ;;
    5) chsh -s bash && ok "Default shell: bash — restart Termux" ;;
  esac
  pause
}

# ---------- basic tools installer ----------
TOOL_CATS=(
  "Essentials|git curl wget nano vim zip unzip tar"
  "Developer|python nodejs clang make openssh"
  "Utilities|htop tree jq fzf bat eza ripgrep fd rsync"
  "Network|nmap dnsutils net-tools openssh"
  "Fun & Info|fastfetch figlet cowsay cmatrix"
)

is_installed() { dpkg -s "$1" >/dev/null 2>&1; }

install_pkgs() { # packages...
  command -v pkg >/dev/null 2>&1 || { err "pkg not found — run this inside Termux"; return 1; }
  local p n_ok=0 n_fail=0
  for p in "$@"; do
    if is_installed "$p"; then info "$p already installed"; continue; fi
    if spin "Installing $p..." pkg install -y "$p"; then
      ok "$p"; n_ok=$((n_ok + 1))
    else
      err "$p failed"; n_fail=$((n_fail + 1))
    fi
  done
  echo; ok "Done: $n_ok installed, $n_fail failed"
}

tools_category() { # category index
  local entry="${TOOL_CATS[$1]}" name list sel i p n mark
  name="${entry%%|*}"; list="${entry#*|}"
  local -a pk=($list) missing chosen
  while true; do
    header; title "$name"
    for i in "${!pk[@]}"; do
      p="${pk[$i]}"
      if is_installed "$p"; then mark="${GRN}✔${R}"; else mark="${DIM}○${R}"; fi
      item "$((i + 1))" "$mark $p"
    done
    item "a" "Install all missing"
    item "0" "Back"
    endbox
    read -rp $'\n'"${MAG}❯${R} ${B}Select${R} (e.g. 1 3 5) › " sel
    case "$sel" in
      0|"") return ;;
      a|A)
        missing=()
        for p in "${pk[@]}"; do is_installed "$p" || missing+=("$p"); done
        if [ ${#missing[@]} -eq 0 ]; then info "Everything here is already installed"
        else install_pkgs "${missing[@]}"; fi
        pause ;;
      *)
        chosen=()
        for n in $sel; do
          [[ "$n" =~ ^[0-9]+$ ]] && (( n >= 1 && n <= ${#pk[@]} )) && chosen+=("${pk[$((n - 1))]}")
        done
        if [ ${#chosen[@]} -eq 0 ]; then err "Invalid selection"; else install_pkgs "${chosen[@]}"; fi
        pause ;;
    esac
  done
}

menu_tools() {
  local ch i e c p nm
  while true; do
    header; title "Basic Tools" "install commands"
    i=1
    for e in "${TOOL_CATS[@]}"; do
      local -a pk=(${e#*|}); c=0
      for p in "${pk[@]}"; do is_installed "$p" && c=$((c + 1)); done
      item "$i" "${e%%|*}  ${DIM}${c}/${#pk[@]} installed${R}"
      i=$((i + 1))
    done
    item "b" "Install all basics (Essentials + Developer + Utilities)"
    item "u" "Update & upgrade Termux"
    item "s" "Allow storage access"
    item "0" "Back"
    endbox
    read -rp $'\n'"${MAG}❯${R} ${B}Choose${R} › " ch
    case "$ch" in
      0|"") return ;;
      [1-9])
        if (( ch <= ${#TOOL_CATS[@]} )); then tools_category $((ch - 1)); else err "Invalid choice"; pause; fi ;;
      b|B)
        local -a all=()
        for i in 0 1 2; do
          for p in ${TOOL_CATS[$i]#*|}; do [[ " ${all[*]} " == *" $p "* ]] || all+=("$p"); done
        done
        install_pkgs "${all[@]}"; pause ;;
      u|U)
        if command -v pkg >/dev/null 2>&1; then
          spin "Updating package lists..." pkg update -y && ok "Package lists updated" || err "Update failed"
          spin "Upgrading packages..." pkg upgrade -y -o Dpkg::Options::=--force-confold && ok "Packages upgraded" || err "Upgrade failed"
        else err "pkg not found — run this inside Termux"; fi
        pause ;;
      s|S)
        if command -v termux-setup-storage >/dev/null 2>&1; then termux-setup-storage; ok "Storage permission requested"
        else err "termux-setup-storage not found — run this inside Termux"; fi
        pause ;;
    esac
  done
}

# ---------- main ----------
TIPS=(
  "Restart Termux after changing fonts or prompts."
  "Random banner: a fresh look every session."
  "Colors → c lets you build your own theme."
  "Presets set theme, prompt, banner and font at once."
  "Take a backup before big changes."
  "Any Termux colors.properties can be imported as a theme."
  "Basic tools installs git, python, nodejs and more in a tap."
)

status_bar() {
  local sch fnt shl i; local -a c
  sch=$(cat "$TD_DIR/current_scheme" 2>/dev/null || echo default)
  fnt=$(cat "$TD_DIR/current_font" 2>/dev/null || echo default)
  shl=$(basename "${SHELL:-bash}")
  printf ' %s●%s %stheme%s %s%s%s  ' "$MAG" "$R" "$DIM" "$R" "$B" "$sch" "$R"
  if [ -n "${SCHEMES[$sch]}" ]; then
    c=(${SCHEMES[$sch]})
    for i in {3..10}; do printf '\e[48;2;%sm  \e[0m' "$(hex2rgb "${c[$i]}")"; done
  fi
  echo
  printf ' %s●%s %sfont%s  %s%s%s  %sshell%s %s%s%s\n' "$CYN" "$R" "$DIM" "$R" "$B" "$fnt" "$R" "$DIM" "$R" "$B" "$shl" "$R"
}

mitem() { # key icon label desc
  local d="$4"; (( W < 46 )) && d=""
  printf ' %s %s%s%s%s  %s  %-15s %s%s%s\n' "$BAR" "$CYN" "$B" "$1" "$R" "$2" "$3" "$DIM" "$d" "$R"
}

main_menu() {
  local c
  while true; do
    banner
    status_bar
    echo
    title "Menu"
    mitem 1 "🎨" "Color schemes" "8 themes + custom"
    mitem 2 "🔠" "Nerd fonts"    "7 patched fonts"
    mitem 3 "💲" "Prompt styles" "bash, git, starship"
    mitem 4 "🌄" "Banners"       "20+ welcome screens"
    mitem 5 "🎹" "Extra keys"    "keys, cursor, bell"
    mitem 6 "⚡" "Presets"       "one-click looks"
    mitem 7 "💾" "Backup"        "backup / restore"
    mitem 8 "🐚" "Zsh setup"     "Oh My Zsh + plugins"
    mitem 9 "🧰" "Basic tools"   "install commands"
    mitem 0 "👋" "Exit"          ""
    endbox
    echo -e "\n ${DIM}💡 ${TIPS[$((RANDOM % ${#TIPS[@]}))]}${R}"
    printf '\n %s❯%s %sSelect%s › ' "$MAG" "$R" "$B" "$R"
    read -rsn1 c || exit 0
    echo
    case "$c" in
      1) menu_colors ;; 2) menu_fonts ;; 3) menu_prompt ;; 4) menu_banner ;;
      5) menu_keys ;; 6) menu_presets ;; 7) menu_backup ;; 8) menu_zsh ;; 9) menu_tools ;;
      0|q|Q)
        echo; printf ' '; grad "Thanks for using Termuxify!"; echo
        echo -e " ${DIM}Created by${R} ${B}Nabil Rahman${R}  ${DIM}• v$VERSION${R}"
        echo -e " ${DIM}Restart Termux to see every change.${R}\n"
        exit 0 ;;
    esac
  done
}

if [ ! -d /data/data/com.termux ]; then echo -e "${YLW}Warning: this does not look like Termux; some features may not work.${R}"; sleep 1; fi
main_menu
