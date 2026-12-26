# Next-batch fixes

Prioritized. Items marked done are in this branch. Items marked deferred need a
measurement or a design decision first.

## Done

1. Save re-reads the whole blog. `App.save` now calls `App.list_one`, which reads only
   the saved file through `writer.posts.meta_of`. `App.lines` counts years in one pass
   and caches fitted sidebar titles. Unmeasured: `Cmd+S` does not fire in script mode.
2. Curl is HTTPS only: `--proto =https --tlsv1.2` in `worker.blood` `curl`.
3. Publish validates the upstream branch name with `safe_branch` before pushing.
4. Picture cache key is `hash_of(name)`, not `name` with slashes replaced by `_`.
5. Pangram polling backs off (1.5 s, then 3 s, then 6 s) and reports the last answer.
6. Startup sweeps stale `writer-blood-*` folders in `TMPDIR`, except the current one.
7. Publish `state()` runs one `git status` and one `git diff --numstat` for all saved
   files, instead of two git calls per file.
8. Each job has a `JobStream`. `read_new` uses `Fs.read_at`, and `claude.Stream` consumes
   only new complete lines. `show_check` still re-runs `claude.report`. Benchmark with
   2,000 deltas over 24 ticks: 13.98 ms before, 0.98 ms after, and 11.68 ms for the
   same-run full control. The test checks every two-part split and one-byte chunks.
9. `segments()` sweeps sorted start and end events instead of scanning all marks for every
   cut. Original mark order still decides italic parity and the winning tone. Equivalence
   tests cover every mark kind, nested italics, and 512 overlapping marks. Benchmark with
   512 marks: 704 µs before and 47.3 µs after.

## Parity guards

- `publish.state()` now takes the destination path of a rename: `dest_path` handles
  `orig -> new` in porcelain output, `orig => new` in numstat output, and a quoted
  whole field.
- The startup sweep only deletes `writer-blood-<ns>` folders started more than an
  hour ago, so a second running instance keeps its job files. Recent and
  unparsable names are left alone.

## Found in review

- `git()` trimmed the leading space of ` M path`, so `state()` lost the first changed
  post and dropped it from the saved list. `tidy` now removes only the line break at
  the end.
- `relayout` kept old lines when a word became short enough for the line before, or when
  a style changed before the last edit. It now compares the old and new text and styles,
  and starts one line before the first difference. A test compares 600 edits with a
  fresh `lay`.

## Deferred

10. Temp-dir name uses wall-clock nanoseconds only. No pid or random API was found in
    the Blood std. Collision risk is negligible; revisit if the std adds one.
