# UI packages of Blood

These folders come from Blood 0.0.26 (`pkg/ui`, `pkg/ui.app` and the packages that `ui` needs). The licence is MIT; see `LICENSE`. The folders do not contain the tests or the files for other systems.

The packages have one change. In the original, a window draws nothing while you drag its edge: the page keeps its old lines until you let go. `live-resize.patch` corrects this. The patch comes from [anomalyco/blood#5725](https://github.com/anomalyco/blood/issues/5725). It changes `ui/mac/shell_mac.m` and adds `ui/mac/side_stack_mac.c`.

When a release of Blood contains the correction, delete this folder and `workspace.blood`, and add `source: .Blood` to the three `ui` lines in `package.blood`.
