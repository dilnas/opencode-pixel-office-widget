#!/usr/bin/env bash
# Launches the OpenCode Pixel Office as a bottom-right desktop WIDGET instead
# of a normal browser tab: starts the server if it isn't already up, opens
# it in Chrome app mode, then forces it into true widget behavior.
#
# Getting a chromeless, always-below, bottom-right-pinned Chrome window out
# of Xfwm4 took real trial and error -- recorded here so it isn't
# rediscovered the hard way next time:
#   - _MOTIF_WM_HINTS (the usual "remove decorations" property) is read by
#     Xfwm4 but Chrome's own window setup silently wins the race and the
#     title bar stays. It does NOT work alone for a Chrome window here.
#   - Setting _NET_WM_WINDOW_TYPE to DOCK does work -- Xfwm4 treats DOCK
#     windows (the type xfce4-panel itself uses) as chromeless and
#     panel-like. As a free side effect it also makes the window
#     _NET_WM_STATE_STICKY (visible on every workspace) with no separate
#     "stick" call needed.
#   - BUT window type is only evaluated at map time, not live -- it has to
#     be set while the window is unmapped, then remapped, or the title bar
#     never disappears even though the property is set correctly.
#   - DOCK windows also get auto-sized/positioned by the WM's panel-strut
#     logic, so explicit size/position must be re-applied with wmctrl
#     *after* the remap, once DOCK layout has settled.
# devilspie2 was tried first (see the now-removed pixel-office-sticky.lua)
# but its window_open hook fires too early in this same race and couldn't
# win it either, so this whole sequence lives here instead, run once per
# launch, fully under this script's own timing control.
set -u

APP_DIR="$HOME/.opencode/pixel-office"
PORT=5100
URL="http://localhost:${PORT}"
W=214
H=188
X=1706
Y=892

if ! curl -s -o /dev/null --max-time 1 "$URL"; then
  cd "$APP_DIR" || exit 1
  nohup node_modules/.bin/tsx server/index.ts >/dev/null 2>&1 &
  disown
  for _ in $(seq 1 20); do
    curl -s -o /dev/null --max-time 1 "$URL" && break
    sleep 0.5
  done
fi

# Close any previous widget window so relaunches don't pile up duplicates.
wmctrl -c "OpenCode Pixel Office" >/dev/null 2>&1
sleep 0.5

google-chrome \
  --app="$URL" \
  --window-size=${W},${H} \
  --window-position=${X},${Y} \
  --new-window \
  >/dev/null 2>&1 &
disown

WID=""
for _ in $(seq 1 20); do
  WID=$(wmctrl -l 2>/dev/null | grep -i "OpenCode Pixel Office" | head -1 | awk '{print $1}')
  [ -n "$WID" ] && break
  sleep 0.3
done
[ -z "$WID" ] && exit 0

# Let Chrome finish its own initial window setup before we touch anything --
# acting too early is what loses the decoration-removal race.
sleep 1.5

xdotool windowunmap "$WID"
sleep 0.3
xprop -id "$WID" -f _MOTIF_WM_HINTS 32c -set _MOTIF_WM_HINTS "0x2, 0x0, 0x0, 0x0, 0x0" >/dev/null 2>&1
xprop -id "$WID" -f _NET_WM_WINDOW_TYPE 32a -set _NET_WM_WINDOW_TYPE _NET_WM_WINDOW_TYPE_DOCK >/dev/null 2>&1
xdotool windowmap "$WID"
sleep 1

wmctrl -i -r "$WID" -b add,below
wmctrl -i -r "$WID" -b add,skip_taskbar,skip_pager
wmctrl -i -r "$WID" -e 0,${X},${Y},${W},${H}
