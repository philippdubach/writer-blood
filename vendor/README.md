# UI packages of Blood

These folders come from Blood 0.0.26 (`pkg/ui`, `pkg/ui.app` and the packages that `ui` needs). The licence is MIT; see `LICENSE`. The folders do not contain the tests or the files for other systems.

The packages have two changes.

In the original, a window draws nothing while you drag its edge: the page keeps its old lines until you let go. `live-resize.patch` corrects this. The patch comes from [anomalyco/blood#5725](https://github.com/anomalyco/blood/issues/5725). It changes `ui/mac/shell_mac.m` and adds `ui/mac/side_stack_mac.c`.

In the original, macOS calculates the place of the caret for each character with `CTLineEnumerateCaretOffsets`. This was the slowest part of the layout of a post. `fast-carets.patch` reads the places from the glyphs that macOS has already set. This is 19 to 32 times faster and gives the same places. Text with characters that the patch does not know, such as Greek letters and emoji, uses the original function. The patch changes `ui/mac/metal_mac.m`.

When a release of Blood contains the two changes, delete this folder and `workspace.blood`, and add `source: .Blood` to the three `ui` lines in `package.blood`.
