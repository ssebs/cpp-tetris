# C++ Tetris
> A repo to teach myself c++ and make tetris

Tetris written in C++ and raylib.


## Goals
- [x] Setup env + open window + draw a square
- [ ] Learn memory management
- [ ] Learn good architecture
- [ ] Make tetris

## Plan
See [PLAN.md](./PLAN.md)

## TODO
See [TODO.md](./TODO.md)

## Building

First time on a machine, install system deps with [`./setup.sh`](./setup.sh)
(Linux/macOS; see the script for the Windows path).

CMake is two steps: **configure** (generate build files into `build/`) then
**build** (compile). Cheat sheet:

| Task | Command |
|---|---|
| Configure (first time, or after adding a `.cpp`) | `cmake -B build` |
| Build | `cmake --build build` |
| Run | `./build/tetris` |
| Build + run | `cmake --build build && ./build/tetris` |
| Release (optimized) build | `cmake -B build -DCMAKE_BUILD_TYPE=Release && cmake --build build` |
| Debug build (symbols for gdb/lldb) | `cmake -B build -DCMAKE_BUILD_TYPE=Debug && cmake --build build` |
| Debug it | `gdb ./build/tetris`  (or `lldb ./build/tetris`) |
| Clean rebuild | `rm -rf build && cmake -B build && cmake --build build` |
| Verbose build (see compiler invocations) | `cmake --build build --verbose` |

Notes:
- Re-run `cmake -B build` after adding a new source file — `file(GLOB ...)`
  won't pick it up on its own.
- Build type lives in the `build/` cache; switch it by re-configuring, or
  `rm -rf build` for a clean slate.
- **Windows** uses a multi-config generator: pick the config at *build* time
  with `cmake --build build --config Release` instead of `-DCMAKE_BUILD_TYPE`.

## LICENSE
[Apache 2.0](./LICENSE)
