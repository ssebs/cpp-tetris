# C++ via Tetris — Lesson Plan

**For:** Sebastian (coming from Go / Python / JS — all GC or arena-managed)
**Goal:** Build Tetris in modern C++ + raylib, OOP with a clean state-machine architecture, and *actually understand memory* along the way.
**Core idea:** You already know raylib and the game loop (Flappy Bird in Odin) and you already think in layers (MVCTipCalc). So this plan spends its real effort on the *one* thing you've never had a compiler force on you: **ownership**.

---

## Resources & references

**Look things up (don't read cover-to-cover):**
- **All C++ keywords** — [cppreference: keyword list](https://en.cppreference.com/w/cpp/keyword) (each links to its full page)
- [cppreference home](https://en.cppreference.com/w/cpp) — the authoritative reference (ugly, correct)
- [learncpp.com](https://www.learncpp.com/) — best free structured tutorial; skim what you know
- [C++ Core Guidelines](https://isocpp.github.io/CppCoreGuidelines/CppCoreGuidelines) — the canonical "right way to own this" rules (Stroustrup/Sutter)
- [Modern C++ features, with examples (C++11→20)](https://github.com/AnthonyCalandra/modern-cpp-features) — cheat-sheet repo, exactly the "what's new" you want
- [Compiler & feature support by standard](https://en.cppreference.com/w/cpp/compiler_support) — which feature landed in which standard, and which compilers have it

**Which features came in which standard** — you're targeting **C++20**:

| Standard | Year | Headline features |
|---|---|---|
| C++98 / 03 | 1998 / 2003 | The classic language + STL (`vector`, `map`, iterators, templates) |
| **C++11** | 2011 | The modernization line — `auto`, range-`for`, lambdas, **`unique_ptr` / `shared_ptr`**, move semantics, `nullptr`, `constexpr`, `enum class`, `std::array`, threads |
| C++14 | 2014 | Refinements — **`std::make_unique`**, generic lambdas, `auto` return-type deduction |
| C++17 | 2017 | Structured bindings, `if`-init, `std::optional`, `std::variant`, `std::string_view`, `constexpr if`, `<filesystem>` |
| **C++20** | 2020 | Concepts, ranges, modules, coroutines, `<=>` (spaceship), `std::format`, designated initializers |
| C++23 | 2023 | `std::expected`, `std::print`, "deducing this", `mdspan` |

> **Rule of thumb:** "modern C++" = **C++11 and later**. Almost everything this plan relies on (smart pointers, RAII habits, `make_unique`) is C++11/14. If a tutorial is full of raw `new`/`delete`, it predates this line — skip it.

**Videos** — *The Cherno* is a game-engine dev, so the framing fits this project; *javidx9 (OneLoneCoder)* is the go-to for game architecture:
- [The Cherno — smart pointers](https://www.youtube.com/results?search_query=the+cherno+smart+pointers+c%2B%2B) — `unique_ptr` / `shared_ptr` / `weak_ptr`, ~15 min each
- [The Cherno — stack vs heap memory](https://www.youtube.com/results?search_query=the+cherno+stack+vs+heap+memory+c%2B%2B) — where objects actually live; the foundation everything else sits on
- [The Cherno — RAII](https://www.youtube.com/results?search_query=the+cherno+RAII+c%2B%2B) — ties the ownership model together; the concept that replaces your GC intuition
- [C++ state machines for games](https://www.youtube.com/results?search_query=finite+state+machine+c%2B%2B+game) — walkthroughs of the exact `Screen`/`State` pattern from Phase 2
- [raylib + C++ setup / game loop](https://www.youtube.com/results?search_query=raylib+c%2B%2B+game+tutorial) — if you want to see the library driven by someone else

> **Note:** bias toward videos from the last few years using C++17/20 idioms. If a video is full of raw `new`/`delete` and manual index loops, it's the "old C++" — skip it. Modern C++ is almost a different language.

---

## The mental shift (read this first)

In Go/Python/GDScript, the runtime decides when memory dies. In C++, **scope decides.** An object created on the stack is destroyed automatically at the closing `}` — deterministically, no GC. That destruction is the whole ballgame. Everything below (RAII, smart pointers) is just machinery to tie *heap* lifetimes to *stack* scopes so cleanup stays automatic.

Odin gave you manual `free()`. Modern C++'s answer is: **almost never call `free`/`delete` yourself** — let destructors do it. That's the habit to build.

**The one rule that prevents 90% of bugs:** every heap object has exactly one clear *owner*. Owner is `unique_ptr`. Shared ownership (`shared_ptr`) is rare — reach for it only when you genuinely can't name a single owner. Everything else just *looks* (raw pointer or reference, non-owning).

For Tetris specifically: **you barely touch the heap.** The board is a fixed grid, pieces are small value types. The *only* place you'll deliberately use `unique_ptr` is the screen/state hierarchy — which is exactly the rep you want.

---

## Phase 0 — Toolchain (½ day, do not skip)

Get a build working before writing any game logic. Losing momentum to setup is the #1 quit reason.

- **Compiler:** clang or gcc, flags `-Wall -Wextra -std=c++20` from line one. The warnings *are* a tutorial.
- **Build:** CMake with `FetchContent` to pull raylib — overkill for one project, but it's what every real C++ repo uses and it'll carry over to your macropad/Cardputer work. Set `CMAKE_EXPORT_COMPILE_COMMANDS ON` so your editor's clangd gets IntelliSense.
- **Editor:** VS Code + clangd extension (or CLion). Turn on **clang-tidy** — it nags you toward idiomatic modern C++ as you type, like a reviewer for the stuff you haven't learned yet.
- **Sanitizers:** add a debug flag `-fsanitize=address,undefined`. This catches use-after-free / leaks at runtime and will *teach* you memory by showing you exactly where you're wrong. This is your Odin-safety-net replacement.

**Reference CMakeLists (raylib via FetchContent):**
```cmake
cmake_minimum_required(VERSION 3.16)
project(tetris CXX)
set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

include(FetchContent)
FetchContent_Declare(raylib
  URL https://github.com/raysan5/raylib/archive/refs/tags/5.5.tar.gz)
FetchContent_MakeAvailable(raylib)

file(GLOB SOURCES "src/*.cpp")
add_executable(${PROJECT_NAME} ${SOURCES})
target_link_libraries(${PROJECT_NAME} PRIVATE raylib)
target_compile_options(${PROJECT_NAME} PRIVATE -Wall -Wextra)
```

**✅ Milestone:** raylib window opens, clears to a color, closes cleanly.

---

## Phase 1 — C++ by contrast (1–2 days)

Don't read a beginner book. You know what a variable is. Learn only what differs from what you already know. Use **learncpp.com** as a lookup, not front-to-back.

The four things that will actually bite you:

1. **Header/source split (`.h` / `.cpp`).** No real module system in practice. Declaration in `.h`, definition in `.cpp`, `#pragma once` at the top of every header. (Skip C++20 modules — tooling still painful.)
2. **Value vs reference vs pointer.** C++ makes you choose "am I copying, referencing, or pointing" on every parameter. Default to `const Foo&` for read-only params. This is the biggest daily difference from Go/Python.
3. **`const` correctness.** Mark methods/params `const` wherever nothing mutates. Build the habit early; retrofitting is painful.
4. **RAII + the "rule of zero."** If your classes hold only values and smart pointers (no raw owning pointers), you write *no* destructors/copy/move code — the compiler does it right. Know rule-of-five exists; don't memorize it until something forces you.

**✅ Milestone:** you can write a small class split across `.h`/`.cpp`, pass it by const-ref, and explain why a `unique_ptr` can't be copied.

---

## Phase 2 — Architecture design (½ day, before coding gameplay)

You already did MVC in Go — this is the same instinct. Tetris naturally wants a **state machine**, and a state machine in C++ naturally wants **virtual dispatch + owned pointers**. That's the trick: the project pulls you into the exact features you're learning instead of bolting them on.

**Class breakdown:**

| Class | Responsibility | Memory notes |
|---|---|---|
| `Game` | Owns the loop + current screen; runs the state machine | Owns `unique_ptr<Screen>`; swaps it to change state |
| `Screen` (abstract base) | `virtual update()`, `virtual draw()`, `virtual ~Screen()` | **Your one deliberate polymorphism + smart-pointer rep** |
| `MenuScreen` / `GameScreen` / `SettingsScreen` | Concrete screens | Subclass `Screen`; stored as `unique_ptr<Screen>` |
| `Board` | 10×20 grid, collision, line-clearing | Fixed `std::array`/`vector` of an enum — **no heap alloc** |
| `Tetromino` | Current piece: shape, rotation, position; `rotate()`, `move()` | Plain value type, lives on stack |
| `Settings` | Config the menu edits (keybinds, colors) | Value struct, passed by ref |

**The key architectural moment:** `Game` holds `std::unique_ptr<Screen> current;`. To transition, `current = std::make_unique<GameScreen>(...)`. The old screen's destructor fires automatically — that's RAII doing your cleanup. When you *feel* that click, you've understood C++ memory.

**✅ Milestone:** menu ↔ game ↔ pause transitions work with `unique_ptr<Screen>` swaps, before Tetris logic even exists.

---

## Phase 3 — Gameplay (the fun part)

Now it's just game dev, which you can already do. Build in this order:
1. Render a static board grid.
2. Spawn + draw one tetromino.
3. Gravity (timed drop) + left/right/soft-drop input.
4. Collision + locking into the board.
5. Rotation (with basic wall-kick if you're feeling fancy).
6. Line detection + clearing + scoring.
7. Game-over → back to menu.
8. Wire up `SettingsScreen` to edit keybinds/colors live.

**✅ Milestone:** playable Tetris with working menu/settings. Ship it to your blog.

---

## Wiki / reference pages

- **cppreference.com** — the authoritative lookup (ugly, correct). Bookmark the pages for `std::unique_ptr`, `std::shared_ptr`, `std::array`, `std::vector`. Use it to *look things up*, never to read cover-to-cover.
- **learncpp.com** — chapters on "Dynamic memory allocation," "Smart pointers," "Move semantics." Best free structured resource; skim what you know.
- **Microsoft Learn — "Smart pointers (Modern C++)"** — one clean page on ownership models and when to use each pointer type.
- **Wikipedia — "Resource acquisition is initialization (RAII)"** — the concept, language-agnostic, for the mental model.
- **isocpp.org "C++ Core Guidelines"** (the R.* resource-management section) — the canonical "what's the right way to own this" rules, straight from Stroustrup/Sutter.

---

## Gotchas cheat-sheet (pin this)

- Prefer **stack objects**. Only heap-allocate when lifetime must outlive scope (for Tetris: basically just screens).
- **Never** raw `new`/`delete` in your own code. Use `std::make_unique<T>(...)`.
- Owner = `unique_ptr`. Just-looking = raw pointer / reference. Shared = `shared_ptr` (rare — if you're reaching for it, double-check you can't name one owner).
- Pass big things by `const&`, not by value (no accidental copies).
- Give any base class a `virtual ~Base()` or deleting through a base pointer is undefined behavior.
- Turn on **AddressSanitizer** in debug — it's your compiler-enforced replacement for GC safety.
- When Googling, distrust anything with `new`/`delete`, C-style casts, or `char*` string juggling. Search for "modern C++" answers.