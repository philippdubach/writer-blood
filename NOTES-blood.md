# Things found in Blood 0.0.23 while building Writer

## Posted on 2026-12-25

- [anomalyco/blood#5910](https://github.com/anomalyco/blood/issues/5910), bug: a call to a function named `is` at the start of a line is read as the `is` operator. Blood 0.0.24 corrects this bug. In Blood 0.0.23, write `r#is(...)` or use another name.
- [anomalyco/blood#5911](https://github.com/anomalyco/blood/issues/5911), feature request: spell checking for text on macOS. The issue offers the Objective-C code that Writer used until commit `d7c3521` (`mac/writer_mac.m`). `mac.blood` now does the same work.
- [anomalyco/blood#11988](https://github.com/anomalyco/blood/issues/11988), feature request: read caret offsets from the glyph advances on macOS. The issue offers `vendor/fast-carets.patch`.

## Reported by others, corrected here

- [anomalyco/blood#5725](https://github.com/anomalyco/blood/issues/5725): a window on macOS draws nothing new while the user drags its edge. `vendor/` holds the UI packages with the patch from that issue. `vendor/README.md` tells you when to delete them.

## Draft, feature request, not posted

**[ui] Draw an image inside `View.canvas`**

`ui.canvas.Ctx` draws strokes and triangles, but no images. An editor that lays out and scrolls its own page has to place each picture as a separate `v.image` node over the canvas, inside a box that clips it at the page's edge. A call that takes an `ImageId` and a target rectangle, and perhaps a source rectangle, would remove that.

## Already reported by others

| What we met | Issue |
|---|---|
| Hint for a kept slice says `.clone()` / leave out `.to_owned()`, then `view_escapes` | 2417, 2238 |
| `check` accepts what `build` refuses with `view_escapes` | 1611 |
| No way to ask for dark mode | 2553 |
| No bold, italic or links inside a paragraph | 3273 |
| Placeholder takes the text colour | 533 |
| No masked text field | 4314 |

## Smaller things, not worth an issue yet

- `ui.host_field_offsets` takes and returns `Vec`s, so measuring a line copies the text twice.
- A `ui.Style`'s `bg` and `border` do nothing on a text node, without a warning. The docs only promise `font`.
- No command for background work in `ui.Cmds`.
