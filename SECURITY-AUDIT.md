# Security audit, 2026-12-25

Scope: the whole repository on `security/audit` (stacked on PR #4, commit
`22715b2`). Method: Cloudflare security-audit skill, unit review. The skill
planner skipped all 34 `.blood` files as "not code", so the Blood source was
reviewed with manual units (two independent passes) against `THREAT-MODEL.md`.
No live API or network calls were made. All findings were low severity: wrong
resource, wrong URL, or option injection in a local git call. No shell
injection, key exposure, or path escape past a validated boundary was found.

## Fixes

1. Picture names (`worker.blood`): `src` names from post content only rejected
   `..`, leading `/` and spaces, then reached a local path and the CDN URL.
   New `safe_picture` allows one file name only (letters, digits, dot,
   underscore, hyphen, no `..`, no leading dot, no slash).
2. Saved-file list (`publish.blood` `state`): `blog/tmp/post-editor-saved.json`
   lives in the checkout and was used unvalidated to build `git add` paths.
   Every entry now passes `safe_name` before use.
3. Preview URL (`work.blood` `show_preview`): the hugo log line was passed to
   `open` unchecked. Only `http://` and `https://` URLs open now.
4. Post links (`app.blood`): the check was `starts_with("http")`, which also
   matches `httpfoo`. Now `http://` or `https://` only.
5. Upstream parsing (`publish.blood` `publish`): an upstream with no `/` made
   the push use an empty remote and a truncated branch name. Publish now
   refuses, and validates the remote name with `safe_remote` (also used in
   `state` before `git remote get-url`, where a leading dash would be an
   option).
6. Curl (`worker.blood` `curl`): headers went into a `-K -` config as raw
   text, so a key with a line break could inject extra curl config, and the
   URL was trusted to be HTTPS. Curl now rejects headers with CR or LF and
   requires the URL to start with `https://` (the `--proto =https` flag stays).

## Checked and found safe

- Keys: sent to curl through stdin only, never in a process list; the `keys`
  job returns only `1`/`0`; a missing key stops the request before any call.
- Git: fixed `PATH`, `GIT_TERMINAL_PROMPT=0`, no shell, `--` before file
  paths, `safe_branch` before the push ref.
- Save: `safe_name` plus on-disk SHA-256 before `write_atomic`; backups stay
  in the app-owned directory and are capped at 40.
- Jobs (`jobs.blood`): fixed `/bin/sh -c` script, all arguments as positional
  parameters; output files stay under the app temp directory.
- Temp sweep: only `writer-blood-<ns>` folders older than an hour, current
  folder kept.
- Picture decode: magic bytes and size checked before rendering.

## Reaudit, 2026-12-25 (Glimmer)

A full second pass over the fixed tree, done by the main model. All six fixes
were re-read in place and hold. Re-checked: `jobs.blood` shell positional
parameters, `posts` save/backup/new-draft (day comes from `iso()`, title is
JSON-quoted), JSON decode fallbacks, `claude.system` task names (hardcoded
`check`/`rewrite`), `Fs.remove` semantics in the std (unlinks a symlink, it
does not follow it), and parser slicing in `doc.blood`/`claude.blood`.

One missed case of the same URL class was found and fixed: the Pangram
`task_id` from an API answer went into a curl URL unchecked. New `safe_task`
allows letters, digits, hyphen and underscore only.

## Residual risks

- `WRITER_CLAUDE_URL` and `PANGRAM_API_URL` come from the environment
  (principal P3, trusted for configuration). Curl now requires HTTPS, but a
  hostile environment can still point the app at another HTTPS host.
- No fuzzing was run on the parsers (`doc`, `claude` stream, `layout`).
  Malformed input is a crash risk (W3), not yet exercised with hostile input.
