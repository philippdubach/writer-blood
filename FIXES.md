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

## Deferred

8. Incremental stream parsing in `App.tick` / `show_check`. `show_check` re-runs
   `claude.report` on the accumulated text each tick, so the stream decode is not the
   dominant cost. Needs a per-job accumulated `Answer` and a measured baseline first.
9. `segments()` is O(cuts x marks). Marks are few in practice and the italic toggle
   depends on mark order. Needs a many-mark measurement first.
10. Temp-dir name uses wall-clock nanoseconds only. No pid or random API was found in
    the Blood std. Collision risk is negligible; revisit if the std adds one.
