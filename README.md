# MirServer

Prebuilt Mir2 (Legend of Mir) server package: `CloudGate`, `DBServer`,
`LoginGate`, `LoginSrv`, `MakePlay`, `Mir200`, `RunGate`, `SelGate`,
plus game data under `Mir200/Envir`.

## Windows: clone must be done with the guard in place

Historically this repo contained five tree entries whose paths used
backslashes (`Mir200/Envir/Robot_def/..\QuestDiary\*.txt`). On Windows a
backslash is a path separator, so `git clone` aborted with:

```
error: invalid path 'Mir200/Envir/Robot_def/..\QuestDiary\命运之刃名单.txt'
fatal: Could not reset index file to revision 'HEAD'.
```

The clone "succeeds" but leaves an empty working tree. Those entries were
empty files duplicating real ones in `Mir200/Envir/QuestDiary/`, and were
removed in `9eacce8`.

To keep it that way, this repo ships a guard:

```bash
scripts/check-windows-paths.sh        # check the index
scripts/check-windows-paths.sh HEAD   # check any commit/tree
```

- `.github/workflows/windows-paths.yml` runs it on every push/PR to `main`.
- `.githooks/pre-commit` runs it before each commit. Enable per clone:

```bash
git config core.hooksPath .githooks
```

Paths that break a Windows checkout: backslash, `:` `<` `>` `"` `|` `?` `*`,
a component ending in space or dot, reserved device names (`CON`, `PRN`,
`AUX`, `NUL`, `COM1-9`, `LPT1-9`), or a path longer than ~200 characters.

## Recovering a clone that already failed

If the working tree is empty but `.git` is fine:

```bash
git ls-tree -r -z HEAD | perl -0ne 'print unless m{Robot_def/\.\.\\QuestDiary/}' \
  | git update-index -z --index-info
git checkout-index -a -f
git commit -m "chore(windows): drop empty backslash paths"
```
