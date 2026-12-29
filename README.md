# nvim-config

Personal Neovim configuration for Neovim 0.12+ (tested on 0.13). Optimized for development with LSP, formatting, dynamic wallpaper-based color schemes (Matugen/Noctalia), and modern editor features.

## Requirements

- Neovim ≥ 0.12 (tested on 0.13)
- **Node.js ≥ 18 + npm, installed via [nvm](https://github.com/nvm-sh/nvm)** — the LSP config resolves Node-based server binaries from nvm's version directories
- **tree-sitter-cli ≥ 0.26.1** (from `cargo` or your distro — **not** the npm package)
- A C compiler and `tar` + `curl` on `PATH` (for Tree-sitter parser compilation)
- A Nerd Font (for icons)
- Various LSP servers and formatters (see installation below)

## Quick Install

```bash
git clone git@github.com:bengtfrost/nvim-config-new.git ~/.config/nvim
```

lazy.nvim bootstraps itself on first launch. Run `:Lazy sync` to install all plugins.

After startup, run **`:checkhealth vim.lsp`** to verify which language servers are actually attached. Servers missing from `PATH` are reported in a startup notification.

## Required External Tools

Install the following tools for full functionality.

### System packages (Void Linux)

```bash
sudo xbps-install -S neovim ripgrep
sudo xbps-install -S clang-tools-extra shfmt lua-language-server
```

### Node.js / npm — via nvm

Node.js is managed by **nvm**, not the system package manager. This keeps
multiple Node versions isolated and lets the LSP config find `typescript-language-server`,
`vscode-eslint-language-server`, etc. without polluting system paths.

**1. Install nvm:**

```bash
curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.1/install.sh | bash
```

**2. Configure shell (keep `.zshenv` fast):**

The installer appends `NVM_DIR` + sourcing lines to `.bashrc`/`.zshrc`.
For a lightweight split that avoids slowing every `zsh` subprocess, use:

```bash
# ~/.zshenv
export NVM_DIR="$XDG_CONFIG_HOME/nvm"

# ~/.zshrc
[[ -s "$NVM_DIR/nvm.sh" ]] && source "$NVM_DIR/nvm.sh"
```

With `XDG_CONFIG_HOME` set, nvm lives at `~/.config/nvm`. Without it, nvm
defaults to `~/.nvm` — the LSP config handles both locations.

**3. Install Node.js:**

```bash
nvm install --lts
# or: nvm install node   # latest current release

node --version   # should print a vN.N.N line
npm  --version
```

**4. Install JS/TS tooling globally:**

```bash
npm install -g typescript typescript-language-server \
               bash-language-server yaml-language-server \
               vscode-langservers-extracted \
               @fsouza/prettierd prettier
```

> `vscode-langservers-extracted` provides `vscode-json-language-server`,
> `vscode-css-language-server`, `vscode-html-language-server`, and
> `vscode-eslint-language-server`.

**How LSP binary resolution works**

`lua/plugins/lsp.lua` searches for each Node-based server in this order:

1. **`$NVM_BIN`** — the active version's `bin/` (set when nvm is sourced; the
   fastest and most accurate match).
2. **`~/.config/nvm/versions/node/*/bin/`** — all versions under the
   XDG-aware location, newest first.
3. **`~/.nvm/versions/node/*/bin/`** — standard nvm fallback.
4. **`~/.local/bin/`**, **`/usr/local/bin/`**, **`/usr/bin/`** — system paths.

No `PATH` manipulation is needed. The only caveat is a **GUI launch** (desktop
launcher, not a terminal): no shell rc runs, so `NVM_BIN` is empty and the
config falls back to picking the newest installed Node version via glob. If
you use multiple versions and need a specific one, launch Neovim from a shell
where `.zshrc` has sourced `nvm.sh`.

**Per-project ESLint:** the `eslint` LSP is enabled globally, but the server
only does work in projects that have ESLint installed locally:

```bash
# in your project
npm install --save-dev eslint
npx eslint --init
```

If you use flat config (`eslint.config.js`, ESLint 9+), set
`useFlatConfig = true` in `lua/plugins/lsp.lua` under the `eslint` block.

### Python

```bash
uv tool install basedpyright
uv tool install ruff
```

### Rust

```bash
rustup component add rust-analyzer
cargo install stylua dprint tree-sitter-cli taplo-cli
```

> **Important:** `tree-sitter-cli` must be **≥ 0.26.1** and installed via `cargo`
> or your distro package manager. The npm package `tree-sitter-cli` is
> outdated and will silently fail to compile parsers on the `main` branch
> of `nvim-treesitter`.

### Markdown

```bash
cargo install marksman
# or pinned binary:
# wget -O ~/.local/bin/marksman https://github.com/artempyanykh/marksman/releases/download/2026-02-08/marksman-linux-x64
# chmod +x ~/.local/bin/marksman
```

## Structure

```
~/.config/nvim/
├── init.lua              # Entry point, lazy.nvim setup, diagnostics config
├── README.md             # This file
├── KEYMAPS.md            # Complete keymap reference
├── lazy-lock.json        # Plugin version lock
├── lua/
│   ├── config/
│   │   └── compat.lua    # Neovim 0.13 deprecation shim (vim.F.if_nil → vim.nonnil)
│   ├── core/
│   │   ├── options.lua   # Editor options (tabs, search, clipboard, filetypes)
│   │   ├── keymaps.lua   # Core key mappings (windows, buffers, editing, diagnostics)
│   │   └── treesitter.lua # FileType autocmd: vim.treesitter.start + indentexpr
│   ├── matugen.lua       # Matugen / Noctalia dynamic theme helper
│   └── plugins/
│       ├── base16.lua        # Dynamic base16 colorscheme (Matugen-driven)
│       ├── comment.lua       # Comment.nvim (gc/gb mappings)
│       ├── completion.lua    # nvim-cmp + LuaSnip
│       ├── formatter.lua     # conform.nvim (prettierd for JS/TS, dprint for JSON/YAML, lsp_format = "fallback")
│       ├── git.lua           # gitsigns.nvim (hunks, blame, navigation)
│       ├── lsp.lua           # LSP setup via vim.lsp.config/enable, lazy on BufReadPre/BufNewFile (nvm-aware binary resolution)
│       ├── lualine.lua       # Statusline
│       ├── telescope.lua     # Telescope + fzf-native
│       ├── treesitter.lua    # nvim-treesitter (main branch) — parser installs
│       ├── ui.lua            # nvim-tree file explorer
│       └── utils.lua         # which-key, mini.icons, autopairs, trouble, mini.surround
```

---

## Key Mappings — Complete Reference

### Leader Key

- **`<leader>` = `Space`**

### Core — Files, Buffers, Windows

| Key          | Mode   | Action                        |
| :----------- | :----- | :---------------------------- |
| `<leader>s`  | Normal | Save file (`:w`)              |
| `<leader>q`  | Normal | Quit current window (`:q`)    |
| `<leader>Q`  | Normal | Quit all, force (`:qa!`)      |
| `<leader>bn` | Normal | Next buffer                   |
| `<leader>bp` | Normal | Previous buffer               |
| `<leader>bd` | Normal | Delete buffer                 |
| `<leader>n`  | Normal | Toggle NvimTree file explorer |
| `<leader>l`  | Normal | Open Lazy plugin manager      |
| `<leader>h`  | Normal | Clear search highlights       |

### Window Navigation

| Key         | Mode   | Action                 |
| :---------- | :----- | :--------------------- |
| `<C-h>`     | Normal | Move to left window    |
| `<C-j>`     | Normal | Move to bottom window  |
| `<C-k>`     | Normal | Move to top window     |
| `<C-l>`     | Normal | Move to right window   |
| `<C-Up>`    | Normal | Increase window height |
| `<C-Down>`  | Normal | Decrease window height |
| `<C-Left>`  | Normal | Decrease window width  |
| `<C-Right>` | Normal | Increase window width  |

### Editing & Text Manipulation

| Key     | Mode   | Action                                  |
| :------ | :----- | :-------------------------------------- |
| `<A-j>` | Normal | Move current line down                  |
| `<A-k>` | Normal | Move current line up                    |
| `<A-j>` | Visual | Move selected lines down                |
| `<A-k>` | Visual | Move selected lines up                  |
| `<`     | Visual | Decrease indent (stay in visual mode)   |
| `>`     | Visual | Increase indent (stay in visual mode)   |
| `p`     | Visual | Paste over selection (keep yank buffer) |

### Telescope (Fuzzy Finder)

| Key          | Mode   | Action                      |
| :----------- | :----- | :-------------------------- |
| `<leader>ff` | Normal | Find files                  |
| `<leader>fg` | Normal | Live grep (search in files) |
| `<leader>fb` | Normal | Find open buffers           |
| `<leader>fh` | Normal | Find help tags              |
| `<leader>fo` | Normal | Find old/recent files       |
| `<leader>fr` | Normal | Resume previous search      |
| `<leader>fD` | Normal | Find diagnostics            |

### LSP — Language Server Protocol

**Available when a language server is attached to the current buffer.**

Server setup uses the Neovim 0.13 idiom: `vim.lsp.config("*", { capabilities = ... })`
applies nvim-cmp capabilities to every server, each server is registered with
`vim.lsp.config(name, ...)` and activated with `vim.lsp.enable(name)`.
`nvim-lspconfig` is lazy-loaded on `BufReadPre`/`BufNewFile`, so completion
(nvim-cmp/LuaSnip) stays out of the startup path until insertion or a buffer
read. The `LspAttach` keymap autocmd lives in the `LspAttachMaps` augroup
(`clear = true`) to avoid duplicate buffer-local maps on reload. Server-specific
offset encoding (clangd) is negotiated by lspconfig's own `on_init`.

#### Navigation

| Key         | Mode   | Action                | Notes                                                          |
| :---------- | :----- | :-------------------- | :------------------------------------------------------------- |
| `gd`        | Normal | Go to definition      | Works on usages, not definitions                               |
| `gD`        | Normal | Go to declaration     | Useful in C/C++ for forward declarations                       |
| `gi`        | Normal | Go to implementation  | Best on traits/interfaces to find impl blocks                  |
| `gR`        | Normal | Go to references      | Opens quickfix list with all usages                            |
| `<leader>D` | Normal | Go to type definition | Best on variables (returns their type), not on the type itself |

> **Tip:** `gd` on a struct usage jumps to the definition. `<leader>D` on a _variable_ jumps to the variable's type. If you see **"No location found"**, you're on a symbol that has no separate type definition (e.g., a struct definition itself, or a literal).

#### Hover & Signature

| Key         | Mode   | Action              |
| :---------- | :----- | :------------------ |
| `K`         | Normal | Hover documentation |
| `<leader>k` | Normal | Signature help      |

#### Refactoring

| Key          | Mode           | Action        |
| :----------- | :------------- | :------------ |
| `<leader>rn` | Normal         | Rename symbol |
| `<leader>ca` | Normal, Visual | Code actions  |

#### Workspace

| Key          | Mode   | Action                   |
| :----------- | :----- | :----------------------- |
| `<leader>wa` | Normal | Workspace: Add folder    |
| `<leader>wr` | Normal | Workspace: Remove folder |
| `<leader>wl` | Normal | Workspace: List folders  |

#### Formatting

| Key          | Mode           | Action                                                          |
| :----------- | :------------- | :-------------------------------------------------------------- |
| `<leader>fd` | Normal, Visual | **Format document/selection** (via conform.nvim) — **use this** |

### Diagnostics

| Key          | Mode   | Action                            |
| :----------- | :----- | :-------------------------------- |
| `<leader>e`  | Normal | Show diagnostic float             |
| `[d`         | Normal | Previous diagnostic               |
| `]d`         | Normal | Next diagnostic                   |
| `<leader>dq` | Normal | Send diagnostics to quickfix list |
| `<leader>xx` | Normal | Toggle Trouble diagnostics panel  |
| `<leader>xq` | Normal | Toggle Trouble quickfix panel     |
| `<leader>xl` | Normal | Toggle Trouble location list      |

### Git (Gitsigns)

| Key          | Mode           | Action                   |
| :----------- | :------------- | :----------------------- |
| `]h`         | Normal         | Next hunk                |
| `[h`         | Normal         | Previous hunk            |
| `<leader>gs` | Normal, Visual | Stage hunk / selection   |
| `<leader>gr` | Normal, Visual | Reset hunk / selection   |
| `<leader>gS` | Normal         | Stage buffer             |
| `<leader>gR` | Normal         | Reset buffer             |
| `<leader>gp` | Normal         | Preview hunk             |
| `<leader>gB` | Normal         | Blame line (full)        |
| `<leader>gD` | Normal         | Diff this                |
| `<leader>gt` | Normal         | Toggle inline line blame |

### Comments (Comment.nvim)

| Key          | Mode           | Action               |
| :----------- | :------------- | :------------------- |
| `<leader>gc` | Normal, Visual | Toggle line comment  |
| `<leader>gb` | Normal, Visual | Toggle block comment |

### Completion (nvim-cmp)

| Key         | Mode   | Action                                        |
| :---------- | :----- | :-------------------------------------------- |
| `<C-j>`     | Insert | Select next completion item                   |
| `<C-k>`     | Insert | Select previous completion item               |
| `<Tab>`     | Insert | Next item / next snippet placeholder / indent |
| `<S-Tab>`   | Insert | Previous item / previous snippet placeholder  |
| `<C-b>`     | Insert | Scroll documentation up                       |
| `<C-f>`     | Insert | Scroll documentation down                     |
| `<C-Space>` | Insert | Trigger completion manually                   |
| `<C-e>`     | Insert | Abort/close completion menu                   |
| `<CR>`      | Insert | Confirm selected item                         |

### Surround (mini.surround)

| Key   | Mode           | Action                       |
| :---- | :------------- | :--------------------------- |
| `sa`  | Normal, Visual | Add surrounding              |
| `sd`  | Normal, Visual | Delete surrounding           |
| `sr`  | Normal, Visual | Replace surrounding          |
| `sf`  | Normal, Visual | Find right surrounding       |
| `sF`  | Normal, Visual | Find left surrounding        |
| `sh`  | Normal, Visual | Highlight surrounding        |
| `srn` | Normal, Visual | Replace next surrounding     |
| `srl` | Normal, Visual | Replace previous surrounding |

> These are not conflicts — Vim resolves the longest matching sequence first. See KEYMAPS.md for details.

### File Explorer (NvimTree)

Inside the tree buffer (after pressing `<leader>n`):

| Key     | Action                      |
| :------ | :-------------------------- |
| `h`     | Close folder / go to parent |
| `l`     | Open folder / open file     |
| `<CR>`  | Open file / folder          |
| `v`     | Open in vertical split      |
| `s`     | Open in horizontal split    |
| `<Tab>` | Preview file (no focus)     |
| `a`     | Add file/folder             |
| `d`     | Delete                      |
| `r`     | Rename                      |
| `x`     | Cut                         |
| `c`     | Copy                        |
| `p`     | Paste                       |
| `y`     | Copy filename               |
| `Y`     | Copy relative path          |
| `gy`    | Copy absolute path          |
| `.`     | Run command on node         |
| `-`     | Change root to parent       |
| `H`     | Toggle hidden files         |
| `I`     | Toggle gitignore filter     |
| `R`     | Reload tree                 |
| `?`     | Toggle help                 |
| `q`     | Close NvimTree window       |

### Which-Key Discovery

Press **`<leader>`** and wait briefly to see available mappings. Which-Key groups them automatically (`Buffers`, `Find`, `Git / Comments`, `Trouble`, etc.).

---

## Common Pitfalls and Tips

### "No location found" from `<leader>D`

This is normal. `<leader>D` asks for the **type** of the symbol under the cursor. If the cursor is on a definition (like `struct Foo`), there is no separate type — you're already looking at it. Use `gd` to jump to a definition, `<leader>D` to jump to a variable's type.

### LSP keymaps missing in a buffer

LSP keymaps (`gd`, `gD`, `K`, etc.) are attached **only when a language server is attached to the buffer**. Check with:

```vim
:checkhealth vim.lsp
```

Neovim 0.12 removed `:LspInfo`. Use `:checkhealth vim.lsp` instead. If you want the old command back, add to `init.lua`:

```lua
vim.api.nvim_create_user_command("LspInfo", "checkhealth vim.lsp", {
  desc = "Show LSP Info",
})
```

### LSP executable warnings on startup

If any configured server binary is missing, you'll see a startup notification listing it. Install the missing binary and restart — no config change needed.

If you're on nvm and the notification still appears for Node-based LSPs:

- Verify `:echo $NVM_BIN` — it should point to the active version's `bin/`
  directory when launched from a terminal.
- If empty (GUI launch), the config falls back to globbing
  `~/.config/nvm/versions/node/*/bin/` (newest first). If you have **multiple**
  Node versions installed and the wrong one is being picked, pin it by adding
  an explicit candidate inside `get_cmd` in `lua/plugins/lsp.lua`.

### JS/TS LSP not attaching

`ts_ls` needs one of `package.json`, `tsconfig.json`, or `jsconfig.json` at the project root. If you're in a folder with none of these, LSP won't attach. Create a minimal `jsconfig.json`:

```json
{ "compilerOptions": { "checkJs": true } }
```

### ESLint not running

The `eslint` LSP is enabled globally but only activates in projects that have ESLint installed locally:

```bash
npm install --save-dev eslint
npx eslint --init
```

If your project uses flat config (`eslint.config.js`, ESLint 9+), set `useFlatConfig = true` in `lua/plugins/lsp.lua` under the `eslint` settings block.

### Neovim 0.13 deprecation warnings (`vim.F.if_nil`)

Neovim 0.13 deprecated several APIs that plugins in this config still call:

- **`vim.F.if_nil` → `vim.nonnil`** — `plenary.nvim` (archived), `telescope.nvim`, `LuaSnip`, and `telescope-fzf-native.nvim` still reference it.
- **`vim.hl.on_yank` → `vim.hl.hl_op`** — this config already calls `vim.hl.hl_op` directly in its `TextYankPost` autocmd (`init.lua`), so no shim is needed for it.

`lua/config/compat.lua` is required at the very top of `init.lua` (before any plugin loads) and aliases the deprecated name so `:checkhealth vim.deprecated` stays clean:

```lua
if vim.F and vim.F.if_nil and vim.nonnil then
  vim.F.if_nil = vim.nonnil
end
```

**Why a shim instead of waiting for upstream?**

`plenary.nvim` was archived mid-2026 and will never receive a fix. Forking or removing it would break `telescope.nvim`. The shim is a one-line, permanent fix that survives all the plugins that depend on the deprecated API.

**When you can remove the shim:** once plenary, telescope, LuaSnip, and telescope-fzf-native all ship commits that stop calling `vim.F.if_nil`. Check periodically with:

```bash
rg -l 'vim\.F\.if_nil' ~/.local/share/nvim/lazy
```

When that returns nothing, delete `lua/config/compat.lua` and the `require("config.compat")` line at the top of `init.lua`.

### rust-analyzer log noise

You may see these in `:LspLog`:

- `"No path was found"` — cosmetic startup message, harmless
- `"content modified" (-32801)` — normal LSP request cancellation while typing

Neither indicates a problem. To hide them:

```lua
vim.lsp.log.set_level("error")  -- was "warn"
```

### Formatting does not run on save

Check that the formatter is installed:

```bash
which stylua ruff_format shfmt clang-format dprint taplo prettierd prettier
```

> `prettierd` and `prettier` are installed via `npm install -g` and therefore
> live inside your nvm version directory. If `which prettierd` returns nothing
> after `nvm use`, run `npm install -g @fsouza/prettierd` while that version
> is active.

Then verify `conform.nvim` sees it:

```vim
:ConformInfo
```

For JS/TS, `prettierd` is preferred; if it's not installed, `prettier` is used as a fallback
(enabled via `stop_after_first = true`, so only the first available formatter runs).

Conform uses `lsp_format = "fallback"` (not the legacy `lsp_fallback = "always"`,
which maps to `"last"`): the LSP formatter only runs when no conform formatter is
configured for the filetype. This prevents double formatting for TOML (taplo CLI)
and YAML (dprint, then `yamlls` with `format.enable = true`).

`format_on_save.timeout_ms` is 5000 ms: `dprint` can exceed 2 s on a cold cache
while it compiles its WASM plugins into `~/.cache/dprint`, which previously logged
`Formatter 'dprint' timeout` warnings. Once the cache is warm, formatting is fast.

### Treesitter parsers missing or `range` error

This config uses the **`main` branch** of `nvim-treesitter`, which is required for
Neovim 0.12+. The old `master` branch is frozen and crashes with
`attempt to call method 'range'`. If you see that error, lazy.nvim is still
serving a cached `master` install — delete the plugin directory **and** the
`"nvim-treesitter"` entry in `lazy-lock.json`, then restart Neovim.

Parsers install automatically on first launch via
`require('nvim-treesitter').install()` in `lua/plugins/treesitter.lua`.
If they fail to compile, check `:checkhealth nvim-treesitter` for missing
prerequisites:

- **tree-sitter-cli ≥ 0.26.1** — install with `cargo install tree-sitter-cli`
  or your distro package manager. **Do not use the npm package** — it is
  outdated and silently produces no parsers.
- A C compiler (`cc`/`gcc`/`clang`) and `tar` + `curl` on `PATH`.

### Icons missing

Icons come from **mini.icons**, which mocks the `nvim-web-devicons` API. Both `nvim-web-devicons` and any plugin that depends on it are covered. If icons render as boxes, your terminal font is missing Nerd Font glyphs — install one (e.g. `JetBrainsMono Nerd Font`).

### Terminal: foot (Wayland)

This config targets **foot** (`TERM=foot`, tested with foot 1.29 on Wayland):

- **Truecolor** — foot supports 24-bit color, so `termguicolors = true` in
  `core/options.lua` renders the base16/matugen palette correctly.
- **Clipboard** — `foot` supports both Wayland clipboard and OSC 52. With
  `wl-clipboard` installed (`wl-copy`/`wl-paste`), `options.lua` selects
  `clipboard = "unnamedplus"` and Nvim uses the Wayland clipboard directly.
  If `wl-copy` is missing, install `wl-clipboard` or configure an OSC 52
  clipboard provider.
- **Alt-key mappings** — `<A-j>` / `<A-k>` line-move mappings work out of the
  box; foot passes Alt modifiers to Neovim.
- **Graphics** — foot supports Sixel (built into the Void package) but not
  the Kitty graphics protocol. This config does not use inline image
  rendering, so any `:checkhealth` graphics notice is informational only.
  (Kitty-graphics plugins such as `image.nvim` would need a different
  terminal or foot's Sixel support configured in the plugin.)

## Troubleshooting

### Plugin health

```vim
:checkhealth
:Lazy health
```

### LSP diagnostics

```vim
:checkhealth vim.lsp
:LspLog
```

### Which-Key not showing

- Ensure `timeoutlen` is set in `options.lua` (default 500ms)
- Try pressing `<leader>` and waiting briefly

## License

MIT

