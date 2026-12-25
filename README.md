# Writer Blood

This is an early test of [Blood](https://blood-lang.org), a new programming language. It is a Mac editor for the Markdown posts of [philippdubach.com](https://philippdubach.com). Some functions are missing, and you can find errors.

The main app is Writer. It is still private, and I will release it as open source soon. [Read more about Writer](https://philippdubach.com/posts/writer-hugo-blog-editor/).

Writer Blood expects the folders and front matter of my blog. To use it with a different blog, you must change the code.

## Build

You need macOS and Blood 0.0.23. The script `./b` starts the compiler from `../blood-toolchain/bin`.

```bash
./make-app --install
```

This command builds the app and copies it to `~/Applications`.

## Test

```bash
./b test
```

## Use Claude

To check or rewrite text with Claude, write your own instructions. Put `check.md`, `rewrite.md` and `style.md` in `~/.config/post-editor/prompts`. The app reads the API key from `ANTHROPIC_API_KEY` or from the macOS Keychain. Each request costs money.

## Licence

[MIT](LICENSE). The app icon is "droplet" from Lucide (ISC).
