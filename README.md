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

## License

MIT