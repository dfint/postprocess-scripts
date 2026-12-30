# postprocess-scripts

Lua translation post-processing scripts for Dwarf Fortress (`df-steam-hook-rs`).

## Structure

- `src/common/` — shared utilities across languages
- `src/<lang>/` — language-specific modules (`init.lua` entry point + `*_spec.lua` tests)
- `dist/` — bundled single-file scripts (`<lang>.lua`) built with `darklua`

## Development

Run linter and tests:

```sh
luacheck src
busted
```

Bundle a language script into a single file:

```sh
darklua process src/ru/init.lua dist/ru.lua
```
