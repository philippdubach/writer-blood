# Writer Blood

This is an early test of [Blood](https://blood-lang.org), a new programming language. It is a Mac editor for the Markdown posts of [philippdubach.com](https://philippdubach.com). It has the functions of the main app, but you can find errors.

The main app is Writer. It is still private, and I will release it as open source soon. [Read more about Writer](https://philippdubach.com/posts/writer-hugo-blog-editor/).

Writer Blood expects the folders and front matter of my blog. To use it with a different blog, you must change the code.

## Build

You need macOS and Blood 0.0.25. The script `./b` starts the compiler from `../blood-toolchain/bin`.

```bash
./make-app --install
```

This command builds the app and copies it to `~/Applications`.

## Test

```bash
./b test
```

## Use Claude

To check or rewrite text with Claude, write your own instructions. Put `check.md`, `rewrite.md` and `style.md` in `~/.config/post-editor/prompts`. To store an API key in the macOS Keychain, copy the key and use the button in Settings. If the Keychain has no key, the app reads `ANTHROPIC_API_KEY`. Each request costs money.

The AI check uses Pangram. It needs a key too, from Settings or from `PANGRAM_API_KEY`.

## Licence

[MIT](LICENSE). The app icon is "droplet" from Lucide (ISC).
