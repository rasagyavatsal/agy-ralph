# agy-ralph

`agy-ralph` is a small Ralph-loop wrapper for Google Antigravity CLI (`agy`). It repeatedly runs the same prompt with a fresh `agy -p` process until the assistant emits a completion promise or the maximum iteration count is reached.

## Requirements

- Bash
- Google Antigravity CLI available as `agy`

Check that Antigravity is installed:

```bash
agy help
```

## Installation

### Option 1: Install into `/usr/local/bin`

From this repository:

```bash
chmod +x agy-ralph
sudo cp agy-ralph /usr/local/bin/agy-ralph
```

Verify:

```bash
agy-ralph --help
```

### Option 2: Install into `~/bin`

```bash
mkdir -p ~/bin
chmod +x agy-ralph
cp agy-ralph ~/bin/agy-ralph
```

Make sure `~/bin` is on your `PATH`. Add this to your shell profile if needed:

```bash
export PATH="$HOME/bin:$PATH"
```

Then reload your shell and verify:

```bash
agy-ralph --help
```

### Option 3: Run directly without installing

```bash
chmod +x ./agy-ralph
./agy-ralph --help
```

## Basic usage

Create a prompt file, for example `PROMPT.md`, then run:

```bash
agy-ralph PROMPT.md
```

Limit iterations:

```bash
agy-ralph PROMPT.md --max 10
```

Use a custom completion promise:

```bash
agy-ralph PROMPT.md --promise DONE
```

Pass extra Antigravity args after `--`:

```bash
agy-ralph PROMPT.md --max 20 -- --add-dir ../shared --print-timeout 10m
```

Run with sandboxing:

```bash
agy-ralph PROMPT.md --sandbox
```

## Logs

By default, each run writes logs to:

```text
.ralph/runs/<timestamp>/
```

The run directory contains:

```text
state.txt
iteration-1.log
iteration-2.log
...
```

Use a custom log directory:

```bash
agy-ralph PROMPT.md --log-dir .ralph/my-run
```

## Environment variables

```bash
PROMISE=DONE                 # default completion promise text
MAX_ITERATIONS=25            # default max iterations
LOG_DIR=.ralph/custom-run    # default log directory
AGY_BIN=/path/to/agy         # Antigravity executable, default: agy
```

Example:

```bash
MAX_ITERATIONS=5 AGY_BIN=/opt/bin/agy agy-ralph PROMPT.md
```

## Testing

Run the smoke tests without invoking real Antigravity:

```bash
tests/smoke.sh
```

Expected output:

```text
All smoke tests passed
```
