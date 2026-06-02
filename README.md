# Float16 IEEE smoke test (Swift)

Minimal Swift executable that smoke-tests **`Float16` IEEE 754 binary16** behavior against **`Float`** and fixed golden bit patterns. Arithmetic uses `@inline(never)` helpers so `1.2 + 1.2` is evaluated at runtime, not folded at compile time.

## Run all targets

```bash
chmod +x run-all builder-runner
./run-all
```

Runs in order: **native** → **linux x86_64 + SSE2** → **linux x86_64 − SSE2** → **linux 32-bit (`i686`)** (last two are informational). Exit code reflects native + SSE2 only.

Verbose `swift build -v`, full `swiftc` logs, and docker command lines: **`DEBUG=1 ./run-all`** (default is quiet).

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

Runs the **same** smoke test in `linux/amd64` — no source changes between runs:

1. **WITH SSE2** — normal `swift build` (exit code of `./builder-runner` reflects this run)
2. **WITHOUT SSE2** — `-mno-sse2` flags (logged; usually fails at BUILD on x86_64)
3. **linux 32-bit** — `swift build --triple i686-unknown-linux-gnu` (logged; official Swift image has no 32-bit Linux SDK)

Modes: `build-and-run.sh [all|sse2|no-sse2|i686|i586]`. Pentium triple: `./builder-runner` with `docker … build-and-run.sh i586`, or `SWIFT_LINUX32_TRIPLE=i586-unknown-linux-gnu`.

```bash
chmod +x builder-runner
./builder-runner
```

Compare printed `0x40CD` / `0x3CCD` with native macOS.

Pin another Swift image tag:

```bash
SWIFT_DOCKER_IMAGE=swift:6.0-jammy ./builder-runner
```

### Debug output

| Variable | Effect |
|----------|--------|
| `DEBUG=1` | `swift build -v`, print each `swiftc` line, show `+ command` lines, docker run details, extra notes |
| unset / `0` | One-line build command, smoke test output only; on BUILD failure print `error:` lines |

Works for `./run-all`, `./builder-runner`, and inside Docker (`-e DEBUG` is forwarded).
