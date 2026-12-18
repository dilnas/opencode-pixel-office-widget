# opencode-pixel-office-widget

Run OpenCode Pixel Office as a borderless bottom-right desktop widget on Xfwm4.

Launcher for the [opencode-pixel-office](https://www.npmjs.com/package/opencode-pixel-office) npm package. Install that package in `~/.opencode/pixel-office` first.

## How it works
Chrome app window, set to `_NET_WM_WINDOW_TYPE_DOCK` while unmapped, then remapped, so Xfwm4 drops the title bar. Full notes are in the script.

## Install
```
cp pixel-office-widget.sh ~/.opencode/pixel-office/start-widget.sh
cp opencode-pixel-office.desktop ~/.config/autostart/
```
Needs `google-chrome`, `wmctrl`, `xdotool`, `xprop`. Edit `X`, `Y`, `W`, `H` for your screen.
