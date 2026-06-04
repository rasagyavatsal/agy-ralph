# agy-ralph

`agy-ralph` is a small Ralph-loop wrapper for Google Antigravity CLI (`agy`).

## Installation

Clone the repository, create your `PROMPT.md` file, and run this command in the target directory:

```bash
/path/to/agy-ralph PROMPT.md
```

Example:

```bash
~/projects/agy-ralph/agy-ralph PROMPT.md --max 10 --promise DONE
```

Pass extra Antigravity (`agy`) arguments after `--`:

```bash
~/projects/agy-ralph/agy-ralph PROMPT.md --max 20 -- --add-dir ../shared --print-timeout 10m
```

## Print timeout

Antigravity print mode has a default timeout of 5 minutes. If an iteration runs long commands such as tests, builds, linting, or type checks, the log may show:

```text
Error: timed out waiting for response
```

This usually means `agy -p` hit its print-mode timeout before the agent finished responding. Use a longer timeout for larger projects:

```bash
~/projects/agy-ralph/agy-ralph PROMPT.md --max 5 --print-timeout 20m
```

or pass it directly to `agy`:

```bash
~/projects/agy-ralph/agy-ralph PROMPT.md --max 5 -- --print-timeout 20m
```

For projects with slow verification steps, `15m` to `30m` is often more appropriate than the default.

## License

MIT