# Threat model: Writer in Blood
<!-- threat-model-format: 1 -->

## System
A native macOS editor for one personal Hugo blog, written in Blood. It runs as a
local windowed app on the owner's Mac. It reads and writes Markdown posts in a local
git checkout, runs `git` and `hugo` for preview and publish, and sends post text to
Anthropic and Pangram APIs from a second process. Tests, examples, and the `b`
build wrapper do not ship in the app bundle.

## Principals
- P1 Blog content: post files, git history, and API answers that the owner did not
  author by hand. Controls: front matter, file names, commit messages, remote
  responses, and stream data. Trusted for: nothing. It must never cause writes,
  pushes, or network calls outside the intended operation.
- P2 Local user: the person at the keyboard. Controls: keystrokes, file choice,
  settings, and publish orders. Trusted for: editing and publishing their own blog.
- P3 Environment: environment variables and the macOS Keychain. Controls: API
  keys, API URLs, blog folder, and temp directory. Trusted for: configuration.
  A wrong value must not send keys or post text to a non-HTTPS endpoint.
- P4 External services: Anthropic, Pangram, the git remote, and the static CDN.
  Controls: response bodies, task stages, and HTTP status. Trusted for: nothing.

## Assets
- A1 API keys for Anthropic and Pangram. Exposure would let anyone spend the
  owner's quota or read checked text.
- A2 The blog checkout and its git history. An unwanted commit or push changes
  the published site.
- A3 Post text and local drafts. Loss or disclosure breaks the owner's work.
- A4 The local Mac. Command injection or unsafe file writes could run code or
  delete files outside the blog folder.

## Wanted
- W1 Content or a response drives a write, commit, push, or process outside the
  intended file or operation. Where: S1, S2, S3.
- W2 An API key or post text leaves the machine over non-HTTPS or in a process
  list, log file, or error message. Where: S3.
- W3 A malformed post, image, or stream crashes the editor or corrupts a post
  on save. Where: S1, S4.
- W4 A job process escapes its temp folder or a stale job kills a live one.
  Where: S2, S5.
- W5 A publish order commits or pushes files that were not listed, or pushes
  commits the editor did not make. Where: S2.

## Not wanted
- N1 Denial of service that only the local user causes to their own editor.
  Reason: self-impact, no other principal. Source: local single-user app.
- N2 Missing browser or web hardening headers. Reason: the app has no web
  server. Source: system description above.

## Validation
- V1 A finding names the principal, the input that principal controls, the code
  path to the sink, and the concrete result.
- V2 A finding about process spawning shows the argument that reaches the
  process and the missing `--` separator, quoting, or validation.
- V3 A finding about network calls shows the URL source and the missing HTTPS
  restriction.
- V4 Check with `./b check` and `./b test`. The audit itself does not run the
  app against live services.

## Surfaces
### S1 Post files and saving
- paths: `posts.blood`, `doc.blood`, `edit.blood`, `app.blood`
- reached by: P1, P2
- input: Markdown text, front matter values, file names, and caret edits.
- invariants:
  - I1 Saving checks the on-disk SHA-256 hash before writing, and writes go
    through `write_atomic`. Enforced: `posts.blood` `save`.
  - I2 File names passed to save must pass `safe_name`. Enforced: `posts.blood`
    `save`.
- sinks: `std.sys.Fs.write`, `std.sys.Fs.remove`, backup file creation.

### S2 Git and publish
- paths: `publish.blood`, `jobs.blood`, `work.blood`
- reached by: P1, P2, P4
- input: branch and remote names from git, saved-file lists, commit messages,
  and publish orders decoded from JSON.
- invariants:
  - I1 `git` runs with a fixed `PATH`, `GIT_TERMINAL_PROMPT=0`, and `--`
    before file paths. Enforced: `publish.blood` `git`.
  - I2 Publish refuses when the branch has commits the editor did not make.
    Enforced: `publish.blood` `publish`.
  - I3 The upstream branch name is validated before a push ref is built.
    Enforced: `publish.blood` `safe_branch`.
  - I4 A push needs a second click. The question names the posts, the message
    and the branch, and it expires after five minutes. Enforced: `work.blood`.
- sinks: `std.sys.Process` git calls, `git add`, `git commit`, `git push`.

### S3 API keys and network calls
- paths: `worker.blood`, `claude.blood`
- reached by: P3, P4
- input: API keys from environment or Keychain, API URLs from environment,
  model and task answers, and post text.
- invariants:
  - I1 Curl headers go through standard input, so keys do not appear in a
    process list. Enforced: `worker.blood` `curl`.
  - I2 Curl is restricted to HTTPS and TLS 1.2 or later. Enforced:
    `worker.blood` `curl`.
  - I3 A key from the clipboard goes to the job, to `curl` and to `security`
    only through standard input. `good_key` allows only letters, digits and a
    few signs, so a key cannot add a command or a header. Enforced:
    `worker.blood` `set_key`.
  - I4 The Keychain comes before the environment. `WRITER_KEYCHAIN` changes the
    first part of the entry names, so that tests do not touch the real keys.
    Enforced: `worker.blood` `place_of`.
- sinks: `curl` calls to Anthropic, Pangram, and the static CDN; `security`
  writes and deletes the two Keychain entries of the app.

### S4 Rendering and images
- paths: `layout.blood`, `view.blood`, `mac/**`
- reached by: P1
- input: post text with inline marks, image file names from CDN links.
- invariants:
  - I1 Picture names are checked for `..`, leading `/`, and spaces before use.
    Enforced: `worker.blood` `picture`.
  - I2 Copied text goes to the clipboard as HTML with escaped text, as plain
    text and as Markdown under a type of this app. Paste reads the Markdown
    only while no other app has changed the clipboard. Enforced:
    `rich.blood`, `mac/writer_mac.m`.
- sinks: image decoding, window drawing, `open` on preview URLs.

### S5 Jobs and temp files
- paths: `main.blood`, `work.blood`, `jobs.blood`
- reached by: P2, P4
- input: job answers in `.stream` and `.out` files, temp folder names.
- invariants:
  - I1 The startup sweep deletes only `writer-blood-<ns>` folders started more
    than an hour ago. Enforced: `main.blood` `stale_dir`.
  - I2 Job output files are removed when the job ends. Enforced:
    `work.blood` `App.done`.
- sinks: `std.sys.Process` job start and kill, `std.sys.Fs.remove`.

## Global invariants
- G1 Secrets and post text are never written to a file under the blog folder
  except the job temp folder. Enforced: `worker.blood` `claude`,
  `worker.blood` `pangram`.
- G2 A failed or missing API key stops the request before any network call.
  Enforced: `worker.blood` `claude`, `worker.blood` `pangram`.

Deployment facts were taken from the code. The security audit on 2026-12-25
checked every surface above. The key buttons, the copied HTML and the changes to
the publish question are newer than that audit. No owner has reviewed this file
yet.
