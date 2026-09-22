# editor-defaults

Shared EditorConfig and TOML defaults for indentation, whitespace, and line endings. Per-language overrides cover Python, Go, YAML, Markdown, and nginx configuration files.

Run the checker from the repository root:

```sh
./bin/editor-defaults.sh --check
```

Print the resolved defaults with:

```sh
./bin/editor-defaults.sh --summary
```

The TOML file is the source of truth; `.editorconfig` mirrors its defaults for editors that read it directly. Tests use `./tests/check-defaults.sh`.
