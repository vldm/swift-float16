# Float16 IEEE smoke test (Swift)

Minimal Swift executable that smoke-tests **`Float16` IEEE 754 binary16** behavior against **`Float`** and fixed golden bit patterns. Arithmetic uses `@inline(never)` helpers so `1.2 + 1.2` is evaluated at runtime, not folded at compile time.

## Build (native target)

```bash
cd /Users/m5-vladimir/work/float16-swift2
swift build
swift run
```

Release build:

```bash
swift build -c release
.build/release/Float16SmokeTest
```

## What it checks

- `Float16(1.2) + Float16(1.2)` → `0x40CD` (golden, same on every target)
- `Float16(1.2)` → `0x3CCD`
- `Float` → `Float16` conversion matches `Float16(Float(x))`

Exit code `0` = pass, `1` = failure.

## Cross-target

Build for another triple (when SDK is installed), then compare printed `0x....` sum bits — they should match across targets if `Float16` is IEEE-correct:

```bash
swift build --triple arm64-apple-ios
```
