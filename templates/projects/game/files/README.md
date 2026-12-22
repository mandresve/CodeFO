# @NAME@

@ABOUT@

```sh
sh check.sh    # the rules, tested without a window
sh play.sh     # play: arrows or WASD
```

It needs CMake 3.16 or newer and a C++17 compiler. `play.sh` downloads raylib the first time; on Linux it needs the headers of X11 or Wayland
(Debian, Ubuntu: `apt install libasound2-dev libx11-dev libxrandr-dev libxi-dev libgl1-mesa-dev libxcursor-dev libxinerama-dev`).
