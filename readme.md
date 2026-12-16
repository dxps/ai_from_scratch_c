Working through [_AI from Scratch in C_](https://rvembedded.com/books/ai-from-scratch-in-c/) by Rich Vembedded — building the fundamental pieces of modern AI (perceptron → MLP → CNN → RNN/LSTM → attention → transformer → GPT, RL, RLHF, LoRA, quantization, MoE) as plain C99 programs with no dependencies beyond the C standard library and libm.

I happily purchased the book to show appreciation and support the author's efforts.

<br/>

## Prerequisites

Have `cmake` installed (at leat on macOS, using `brew install cmake`).

<br/>

## Layout

The book's style is _one self-contained C file per listing_. This repo keeps that:

```
listings/
  ch01/
    004_Anding.c
  ch02/
    ...
scripts/
  build_all.sh    # build (and optionally run) every listing
CMakeLists.txt    # one executable per listings/**/*.c
```

Each `.c` file is independent — no shared headers, no cross-listing linkage. If common pieces (tensor ops, MLP, tokenizer, …) become worth factoring out later, they can be promoted into a small `core/` library in a follow-up pass.

<br/>

## Build

Requires CMake ≥ 3.15 and a C99 compiler (GCC, Clang, AppleClang, or MSVC).

```bash
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --parallel
```

Binaries land in `build/bin/`, one per listing. Target names mirror the path: `listings/ch01/001_perceptron.c` → `ch01_001_perceptron`.

```bash
./build/bin/ch01_001_perceptron
```

### Build types

- `Release` (default): `-O2`
- `Debug`: `-O0 -g` with AddressSanitizer and UBSan

```bash
cmake -S . -B build-debug -DCMAKE_BUILD_TYPE=Debug
cmake --build build-debug
```

### Build and run a single listing

```bash
cmake --build build --target ch01_001_perceptron
./build/bin/ch01_001_perceptron
```

Or use the helper script, which also lists what is available:

```bash
scripts/run.sh                       # list every listing
scripts/run.sh ch01_001_perceptron                  # build + run that one
scripts/run.sh listings/ch01/001_perceptron.c   # path form also accepted
BUILD_TYPE=Debug scripts/run.sh ch01_001_perceptron
```

### Build everything at once

```bash
scripts/build_all.sh              # build and run every listing
scripts/build_all.sh --build-only
BUILD_TYPE=Debug scripts/build_all.sh
```

## Compiler flags

Taken from the book's Appendix B:

- `-std=c99`
- `-Wall -Wextra -Wfloat-equal -Wshadow`
- `-O2` for release, sanitizers for debug
- **Never** `-ffast-math` — the gradient checks in later chapters will fail.

<br/>

## Adding a new listing

1. Drop the file under `listings/chNN/NNN_name.c`.
2. Run it with `scripts/run.sh` <br/>
   The script reconfigures CMake, picks up the new file, builds the single target, and executes it.

The target name is the path with `/` → `_` and without the `.c` — e.g. `listings/ch02/002_mlp.c` → `ch02_002_mlp`. `scripts/run.sh` with no argument lists them all.

## License

See [LICENSE](LICENSE). The book and its listings are the author's work; see the book itself for terms before redistributing any listing content.
