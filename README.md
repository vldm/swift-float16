# Float16 IEEE smoke test (Swift)

Minimal Swift executable that smoke-tests **`Float16` IEEE 754 binary16** behavior against **`Float`** and fixed golden bit patterns. Arithmetic uses `@inline(never)` helpers so `1.2 + 1.2` is evaluated at runtime, not folded at compile time.

## Run all targets

```bash
chmod +x run-all builder-runner
./run-all
```

Runs in order: **native** → **linux x86_64 + SSE2** → **linux x86_64 − SSE2** (last is informational). Exit code reflects native + SSE2 only.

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

## Cross-target: linux x86_64 (Docker `builder-runner`)

Uses the official [Swift Docker image](https://hub.docker.com/_/swift) (`swift:6.0.3-jammy` by default). No custom image build — the repo is mounted and [`docker/build-and-run.sh`](docker/build-and-run.sh) runs inside the container.

Runs the **same** smoke test twice in `linux/amd64` — no source changes between runs:

1. **WITH SSE2** — normal `swift build` (exit code of `./builder-runner` reflects this run)
2. **WITHOUT SSE2** — same test, `-mno-sse2` flags (logged for comparison; build/run may fail on x86_64)

```bash
chmod +x builder-runner
./builder-runner
```

Compare printed `0x40CD` / `0x3CCD` with native macOS.

Pin another Swift image tag:

```bash
SWIFT_DOCKER_IMAGE=swift:6.0-jammy ./builder-runner
```
