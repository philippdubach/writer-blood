# Writer Blood

Writer is a Mac editor for the Markdown posts of [philippdubach.com](https://philippdubach.com). It is written in [Blood](https://blood-lang.org), a new programming language. I use it as my main editor, but you can find errors.

The first version of Writer used Node and Swift. It is private, and I keep it as a backup. [Read more about the first version](https://philippdubach.com/posts/writer-hugo-blog-editor/).

Writer expects the folders and front matter of my blog. To use it with a different blog, you must change the code.

## Build

You need macOS and Blood 0.0.26. The script `./b` starts the compiler from `../blood-toolchain/bin`.

```bash
./make-app --install
```

This command builds `Writer.app` and copies it to `~/Applications`. It replaces an app with the same name.

## Test

```bash
./b test
```

## Use Claude

To check or rewrite text with Claude, write your own instructions. Put `check.md`, `rewrite.md` and `style.md` in `~/.config/post-editor/prompts`. To store an API key in the macOS Keychain, copy the key and use the button in Settings. If the Keychain has no key, the app reads `ANTHROPIC_API_KEY`. Each request costs money.

The AI check uses Pangram. It needs a key too, from Settings or from `PANGRAM_API_KEY`.

## Licence

[MIT](LICENSE). The app icon combines "pen" and "droplet" from Lucide (ISC). The folder `vendor` contains the UI packages of Blood (MIT) with [one correction](vendor/README.md).
