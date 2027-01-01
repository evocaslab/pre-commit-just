# Why pre-commit-just

A `justfile` drifts in formatting unless something runs `just --fmt` before each commit. This hook does that for every
`justfile`, `.justfile`, `Justfile` and `*.just` module in the commit, with the `just` installed on your `PATH`.

## When not to use it

- You do not care which `just` formats the files. Use [just-pre-commit](https://github.com/UnknownPlatypus/just-pre-commit):
  the same file names, `just` installed by the hook runner, no shell script. For a new project it is the better
  default.
- CI should report a badly formatted file and leave it unchanged.
- You already format the whole repository with one formatter runner.

## Compared with

Checked on 2026-12-31.

| Alternative | Best at | Pick it instead when |
| --- | --- | --- |
| [UnknownPlatypus/just-pre-commit](https://github.com/UnknownPlatypus/just-pre-commit) | Brings its own `just` from PyPI, pinned by `rev` (tags follow `just` releases) | Nobody should have to install `just` first |
| [instrumentl/pre-commit-just](https://github.com/instrumentl/pre-commit-just) | A second, check-only hook | You want the check without the rewrite, and accept that its hooks do nothing where `just` is missing |
| [wpk-nist-gov/just-pre-commit](https://github.com/wpk-nist-gov/just-pre-commit) | A format hook and a hook that runs any `just` command | You also run recipes from the hook runner |
| [`just --fmt`](https://just.systems/man/en/formatting-and-dumping-justfiles.html) by hand or as a local hook | No hook repository | You have few files and write the hook entry yourself |

A local hook gives nearly what this one does, with your own `just`:

```yaml
- repo: local
  hooks:
    - id: format-justfile
      name: Format Justfiles
      entry: just --fmt-files
      language: system
      files: '(^|/)\.?(?i:justfile)$|\.just$'
```

What only this hook does: uses your `just` from one shared line, so the formatter is the version your recipes run
with, checks before it writes and says which file it rewrote, and works with `just` versions that still need
`--unstable`.

## What stays out

It formats. It does not install `just`, lint recipes or run them.

## Sources

Searched GitHub for: just-pre-commit; pre-commit-just; hook files that run `just --fmt`. Read on 2026-12-31: the hook
definitions and READMEs of the three hook repositories above, and the
[`just` manual on formatting](https://just.systems/man/en/formatting-and-dumping-justfiles.html). Other hooks may exist.
