## Workflow · Reference

- Read the spec and implement only the step I name. Add nothing beyond it.
- Check your work lightly:
  - Neovim starts without errors: `nvim --headless +qa`
  - New keymaps exist: `verbose map <key>`
- Don't build test projects or drive the UI. I check the behavior myself after `ZR`.

## 0. Prerequisites · ✓ Done

### 0.1 Neovim · ✓ Done

- Neovim 0.12 or newer
  - The config relies on build-ins that landed in 0.12:
    - `vim.pack`, `vim.lsp.enable`, and the ui2 message UI.

### 0.2 CLI tools · ✓ Done

- `git`: `vim.pack` clones plugins with it.
- `tree-sitter` CLI and a C compiler: `nvim-treesitter`'s main branch builds parsers locally.
- `curl` and `tar`: parser and blink.cmp binary downloads.
- Node.js + npm: `Mason` installs most language servers through npm.
- `ripgrep` and `fd`: back the text search and the file finder.
  \-`lazygit` and `git-delta`: the git UI and its diff renderer.

### 0.3 Font · ✓ Done

- Windows Terminal uses FiraCode Nerd Font by default.
  - Icons appear in the tabline, statusline, completion menu and file explorer, so a plain font shows boxes.

### 0.4 Git · ✓ Done

- The config folder is a git repository
- `.gitignore` lists `nvim-pack-lock.json`

## 1. Foundation · ✓ Done

### 1.1 Layout · ✓ Done

- `~/.config/nvim`: the config root folder
  - `init.lua`: enables `vim.loader` for faster startup, then requires these files directly, in order:
  1.  `.brioche1703.utils`, assigned to the global `Brioche1703`
  2.  `brioche1703.config.options`, `.keymaps`, `.autocmds`, `.commands`, `.workarounds`
  3.  `brioche1703.plugins`
  - `lua/brioche1703/`: my config lives here
    - `utils`: shared helpers
      - `init.lua`: returns a table or helper modules, empty for now. Later steps add modules like `utils/editor.lua`, exposed as `editor`.
    - `config/`: plain Neovim settings, one file per name above
    - `plugins/`
      - `init.lua`: will install every plugin in one `vim.pack.add` call, then require each group file.
      - Each plugin group gets its own file next to it later (e.g., `ui.lua`), which configures its plugins with `requires("<plugin>").setup({...})`.
      - `keymaps.lua`: every keymap that uses a plugin, requires last so all plugins are set up first. Group files hold no keymaps.
    - Lua files are indented with tabs, formatted by stylua with its defaults.

### 1.2 Leader and basics · ✓ Done

- Esc is remapped to `kj` in insert mode, and `kj` in terminal mode.
- Leader and local leader are **Space**.
- Mouse is **off**. Keyboard only.
- Clipboard is `unnamedplus`, so yank and paste go through the system clipboard.
  -Indent is **4spaces**: `tabstop`, `shiftwidth`, and `softtabstop` are all **4**, with `expandtab` and `smartindent` **on**.
  - `-` counts as part of a word, so `foo-bar` is one word.
    - Fits CSS classes and kebab-case names.

### 1.3 Look of the buffer · ✓ Done

- **Hybrid** line numbers: `number` + `relativenumber` **on**, so the cursor line shows its real number.
- `cusorline` **on**. No wrap, `scrolloff` **10**, `sidescrolloff` **8**.
- `signcolumn` **always on**
  - Text doesn't jump when git or diagnostic marks appear.
  - `cmdheight` **0** and one global statuline (`laststatus` **3**).
    - Maximizes vertical space.
  - **Rounded** borders on every float (`winborder`).
  - Popup menu: at most **10** rows, slightly see-through (`pumheight` **10**, `pumblend` **10**).
  - Matching brackets flash briefly (`showmatch` **on**, `matchtime` **2**).
  - `title` **on**, so on the terminal tab shows the file name.
  - Diagonal `/` fill in empty diff areas.

### 1.4 Search, files, undo · ✓ Done

- `ignorecase` + `smartcase` **on**: case-insensitive until a capital letter is typed.
- `path` adds `**`, so `:find` searches subfolders.
- `:` completion: `wildmode` is `ongest:full`, `full`, `wildignore` skips `*/node_modules/*`, `*.o, `_.obj`, `_.pyc`, `_.class`, `_.jar`.
- `swapfile` and `writebackup` **off**. Persistent undo (`undofile` **on**) lives in `~/.cache/nvim/undodir`.
  - Undo survives closing the file. Swap files only get in the way.
- Snappier timing: `updatetime` **300**, `timeoutlen` **500**, `ttimeoutlen` **0**.
  - Faster CursorHold events, and key sequences resolve without lag.

### 1.5 Slipts and folds · ✓ Done

- New splits open **below** and to the **right**.
- Folds come from **Treesitter**, with `foldlevel` **99**.
  - Everything starts unfolded, and folds can still be closed by syntax.

### 1.6 Messages · ✓ Done

- Neovim 0.12's experimental ui2 handles messages. Turn it on at the end of `config/options.lua`.
  - Short messages: corner popup up to **30%** of the screen tall, gone after **5 seconds**.
  - Long output (errors, listings like `:ls`, `:verbose`, shell commands and their output, progress): a scrollable pager up to **half** the screen.
  - Search count, search pattern, completion, `:` list, and confirm prompts stay in the command line.
  - Output of a command I type goes to the command line too, whatever its kind. It expands over the bottom of the screen until the next key, and `Enter` moves it into the pager.
  - tiny-cmdline.nvim shows the `:` command line as a floating box centered left to right, **20%** from the top. It's set up in `plugins/ui.lua`.
    - With `cmdheight` 0 the command line needs somewhere to appear and near the top is where the eyes already are.

### 1.7 Autocmds · ✓ Done

- Yanked text flashes briefly.
- Only the active window shows the cursorline.

### 1.8 Core keymaps · ✓ Done

| KEYS                              | ACTION                                                              | NOTES                                               |
| --------------------------------- | ------------------------------------------------------------------- | --------------------------------------------------- |
| `x`                               | Deletes without copying                                             |                                                     |
| `<leader>d, <leader>c, <leader>p` | Delete, change, and paste without touching the yank register        | The yanked text stays safe while editing around it. |
| `dw`                              | Deletes the word backwards without copying                          |                                                     |
| `+ / -`                           | Increment and decrement numbers                                     |                                                     |
| `<C-a>`                           | Selects all                                                         |                                                     |
| `te`                              | Opens a new tab                                                     |                                                     |
| `gt / gT`                         | Next / previous tab (Shift-Tab also goes to the previous tab)       |                                                     |
| `ss / sv`                         | Split                                                               | Short, home-row window control.                     |
| `sh sj sk sl`                     | Move between windows                                                | Short, home-row window control.                     |
| `<C-Left>` / `<C-Right>`          | Decrease / increase the current window's width                      | 2 columns per press in normal mode.                 |
| `<C-Up>` / `<C-Down>`             | Increase / decrease the current window's height                     | 2 lines per press in normal mode.                   |
| `s=`                              | Equalize split sizes                                                | Normal mode.                                        |
| `sz`                              | Zoom the current window or restore the previous split layout        | Normal mode.                                        |
| `<C-o> / <C-i>`                   | Jump backward / forward in the jump list                            |                                                     |
| `<leader>o / <leader>O`           | Open a line below or above without continuing a comment (o<Esc>^Da) |                                                     |

### 1.9 Close · ✓ Done

- `<leader>bd` closes every hidden buffer, except unsaved ones.

## 2. Look & feel · ✓ Done

### 2.1 Colorscheme · ✓ Done

- solarized-osaka, `vivid` style, **transparent** background.
  - The terminal's blur shows through, and the palette matches the Ghostty theme.

### 2.2 Icons · ✓ Done

- mini.icons, also mocking nvim-web-devicons
  - One icon source for every plugin.

### 2.3 Tabline · ✓ Done

- Custom tabline in `utils/tabline.lua`, shown only when there are **2** or more tabs.
- Each tab shows the active window's file name with its icon, padded with **3** spaces, between slanted separators. Both edges slant outward going down, so each tab is a trapezoid, wider at the bottom, like:
  - tab-style
  - Active tab: bold **base4** text on **yellow**. Inactive: **base0** on **base02**, from the _solarized-osaka_ palette. The icon takes the tab's text color.
  - The separators take the tab's color on a transparent background, and so does the empty area after the last tab.
- Names longer than _**20**_ characters are cut to _**17**_ oplus `...` Unsaved tabs show `[+]` before the icon.
- Terminal show `[Terminal]` and empty buffers `[No Name], with no icon.

### 2.4 Statusline · ✓ Done

- lualine, one global bar, theme `auto`.
  - a: mode
  - b: git branch
  - c: project root name (only when it differs from cwd), filetype icon, pretty file path
  - x: macro recording register, diagnostics, git diff counts
  - y: progress
  - z: line:column
- The project root is found by searching upward for `.git`, `lua`, `package.json`, `Makefile`, `Cargo.toml`, `go.mod`, or `pyproject.toml`.
- Refreshes on cursor move and macro start/stop.
  - The recording indicator replaces the hidden command line.

### 2.5 Window labels · ✓ Done

- incline.nvim shows a filename tag with an icon in the top-right corner of each window, plus `[+]` when unsaved.
  - With a single global statusline, each split still needs to say which file it holds.
- The tag hides when the cursor reaches its line.

### 2.6 Snacks · ✓ Done

- snacks.nvim provides notifier, indent guides, statuscolumn, and word highlighting.
  - I'll turn on more of it in later steps, like the picker and the lazygit integration.
- Words: the word under the cursor is highlighted everywhere. `]]` / `[[` jump between occurrences.
- Smooth scroll is **off**.
  - Scrolling should feel instant.

### 2.7 Shortcut hints · ✓ Done

- Add `folke/which-key.nvim` to show available shortcuts after a short delay.
- Press `Space` (leader) to see shortcut groups, then another key to narrow the list.
  - For example, `Space c` shows code actions and any C++ shortcuts active in the current buffer.
- Use the existing keymap descriptions (`desc`) and preserve all current bindings.

## 3 Navigation · ✓ Done

### 3.1 Picker · ✓ Done

- snacks.nvim picker.

| KEYS | ACTION                             | NOTES                                                              |
| ---- | ---------------------------------- | ------------------------------------------------------------------ |
| `;f` | Finds files, including hidden ones | Dotfiles like .github/ and .env.example are part of real projects. |
| `;r` | Live-greps, including hidden files |                                                                    |
| `;;` | Reopens the last picker            |                                                                    |
| `\\` | Lists open buffers                 | Jumps to a window that already shows the buffer.                   |
| `;e` | Lists diagnostics                  |                                                                    |
| `;n` | Shows notification history         |                                                                    |
| `;h` | Lists git hunks                    |                                                                    |

### 3.2 File explorer · ✓ Done

- oil.nvim replaces netrw and shows hidden files.
  - The directory is a buffer, so renaming, moving, and deleting files is plain text editing followed by `:w`.
- Columns: icon, permissions, size, modified time.
- Renaming a file asks the LSP to update imports and saves those edits automatically.
- In the tabline (2.3), and oil tab shows its directory (`~/foo`) with no icon. Paths longer than **20** characters are cut from the left to ... plus the last **17**.

| KEYS | ACTION                                            | NOTES                                                 |
| ---- | ------------------------------------------------- | ----------------------------------------------------- |
| `sf` | Opens oil as a centered float with a live preview | At most **200** columns wide, with a rounded corners. |
| `h`  | Goes to the parent directory                      |                                                       |
| `q`  | Closes oil                                        |                                                       |

### 3.3 Motion / Jump · ✓ Done

- [folke/flash.nvim](https://github.com/folke/flash.nvim)
- Press `;j`, type part of the target, then press its label to jump there. Works in Normal, Visual and Operator-pending modes.
- Use `/` or `?` to search beyond the current screen. Press a Flash label to select a visible match or Enter to accept the current match.

## 4. Syntax · ✓ Done

### 4.1 Treesitter · ✓ Done

-nvim-treesitter, main branch.

- Ensures 38 parsers:
  - astro, bash, c, cmake, cpp, css, diff, fish, gitignore, go, graphql, html, http, java, javascript, jsdoc, json, lua, luadoc, luap, markdown, markdown_inline, php, printf, python, query, regex, rust, scss, sql, svelte, toml, tsx, typescript, vim, vimdoc, xml, yaml
- A FileType autocmd starts highlighting and Treesitter indent whenever a parser exists.
- :`TSUpdate` runs on the PackChanged event.
  - Parsers stay in sync with the plugin version.

### 4.2 Small highlights · ✓ Done

- todo-comments.nvim highlights TODO, FIXME, and the like, with defaults.
- nvim-highlight-colors paints hex, rgb, hsl, ANSI, and CSS variable colors as backgrounds. Tailwind is off.
  - Neovim's LSP document colors are turned off, so colors aren't painted twice.

## 5 Code smarts · ✓ Done

### 5.1 Language servers · ✓ Done

- Mason + mason-tool-installer install on start, and never auto-update:
  - Servers: lua-language-server, vtsls, eslint-lsp, oxlint, tailwindcss-language-server, css-lsp, rust-analyzer, copilot-language-server
  - Formatters: prettier, prettierd, oxfmt, stylua, shfmt
- nvim-lspconfig supplies defaults.
  - Servers are turned on with vim.lsp.enable: eslint, oxlint, lua_ls, cssls, vtsls, tailwindcss, rust_analyzer.
  - Every server gets file-rename support (didRename / willRename).

### 5.2 Diagnostics look · ✓ Done

- Underlined, not updated while typing, sorted by severity.
- Inline text: ● message, with the source only when there are several.
- Gutter icons come from the shared icon set.

- For example, typing const x: number = 'a' in a TSX file:
  - The error is underlined, with ● Type 'string' is not assignable… inline and an icon in the gutter.
  - The line also has a "never read" hint, but the gutter shows the error icon, since they are sorted by severity.
  - oxlint flags the unused x too, so each message shows its source (ts, oxc).

### 5.3 Per-server settings · ✓ Done

- Per-server settings live in `after/lsp/<name>.lua`.
- Neovim 0.12 merges these automatically, so there's no setup boilerplate.

- vtsls:
  - Uses the workspace TypeScript and updates imports on file move.
  - Server-side fuzzy matching and function-call completion.
  - Inlay hints are short: no variable types, **30** characters max.
- lua_ls: knows the Neovim runtime, shows param-type hints, silences a few noisy checks.
- cssls: ignores empty rules.
- oxlint: starts with `oxlint --lsp`.

### 5.4 Completion · ✓ Done

- blink.cmp, version `^1`, `enter` preset: Enter accepts.
  - Every language server from 5.1 also gets blink.cmp's completion capabilities.
  - Auto-brackets after functions. Docs pop up after **200** ms.
  - Menu items are colorized by Treesitter, with kind icons from the shared icon set.
  - Ghost text is **off**.
    - Copilot already shows inline suggestions, and two ghost texts would clash.
  - In the command line, the menu opens by itself for `:` commands only, with nothing preselected.

### 5.5 Pairs · ✓ Done

- mini.pairs with defaults, in insert and command mode.

### 5.6 Formatting · ✓ Done

- conform.nvim formats on save with a 1000 ms timeout, falling back to the LSP.

| FILETYPES                                                          | FORMATTER                                              |
| ------------------------------------------------------------------ | ------------------------------------------------------ |
| js, ts, jsx, tsx, json, css, scss, less, html, markdown, mdx, yaml | oxfmt, then prettierd, then prettier (first available) |
| lua                                                                | stylua                                                 |
| sh                                                                 | shfmt                                                  |
| cpp                                                                | clang-format (Microsoft fallback)                      |
| fish                                                               | fish_indent                                            |

- oxfmt runs only when the project has an oxfmt config, like `.oxfmtrc.json` or a Vite+ `vite.config.ts`.
  - Projects using prettier keep their own formatter.
- `:ToggleFormatter` turns format-on-save off or back on for the current buffer, with a notification.
  - The command lives in `config/commands.lua`.

### 5.7 LSP keymaps · ✓ Done

| KEYS                  | ACTION                                                                             | NOTES                                    |
| --------------------- | ---------------------------------------------------------------------------------- | ---------------------------------------- |
| `gd`                  | Goes to the definition                                                             | Through the picker, like gD, gy, and gr. |
| `gD`                  | Goes to the declaration                                                            |                                          |
| `gy`                  | Goes to the type definition                                                        |                                          |
| `gr`                  | Lists references                                                                   |                                          |
| `gI`                  | Goes to the source definition in TypeScript, the implementation in other languages | Skips the .d.ts to reach the real code.  |
| `;c`                  | Lists incoming calls                                                               |                                          |
| `K`                   | Shows hover docs                                                                   |                                          |
| `gK / <C-k> (insert)` | Show signature help                                                                |                                          |
| `<C-j>`               | Jumps to the next diagnostic with a float                                          |                                          |
| `<leader>ca`          | Shows code actions                                                                 |                                          |
| `<leader>cr`          | Renames the symbol                                                                 |                                          |
| `<leader>cR`          | Renames the file with import updates                                               |                                          |
| `<leader>f`           | Formats now                                                                        |                                          |
| `<leader>cl`          | Shows LSP info                                                                     |                                          |

## 6 Git · ✓ Done

### 6.1 Signs and blame · ✓ Done

- gitsigns.nvim with defaults.

| KEYS         | ACTION                                                                   | NOTES                                                          |
| ------------ | ------------------------------------------------------------------------ | -------------------------------------------------------------- |
| `<leader>gb` | Blames the line                                                          |                                                                |
| `<leader>gB` | Blames the buffer                                                        |                                                                |
| `<leader>go` | Opens the file as of the commit that last touched the line, in a new tab | Shows the context of an old change without leaving the editor. |
| `<leader>gs` | Stages the buffer, or unstages it if nothing is left to stage            |                                                                |
| `<leader>gh` | Stages or unstages the hunk                                              |                                                                |

### 6.2 Diff overlay · ✓ Done

- mini.diff uses the `feat/grouping` branch of `craftzdog/mini.diff`.
  - `view.overlay_style = "hunk"` groups changes into whole hunks like `git diff`.

| KEYS         | ACTION              |
| ------------ | ------------------- |
| `<leader>gd` | Toggles the overlay |
| `]c / [c`    | Jump between hunks  |

### 6.3 Diff view · ✓ Done

- codediff.nvim for side-by-side diffs and history. I use it when my agent makes a lot of changes in the codebase.

  - Explorer: `tree` view, **50** columns wide, opens files as the cursor moves, shows +/- line stats.
  - Compact mode: only changes plus **8** context lines, with folds synced across panes.

| Keys         | Action                           |
| ------------ | -------------------------------- |
| `<leader>dv` | Toggles the diff view            |
| `<leader>dh` | Shows the current file's history |
| `<leader>dH` | Shows the repo history           |

### 6.4 Lazygit · ✓ Done

- `;g` opens lazygit in a float through snacks.nvim, with the theme synced and the active border in the WarningMsg color.
- Pressing `e` on a file closes lazygit and opens the file in the window it was launched from, through $NVIM and nvim --server --remote.
  - `;g` remembers the current window.
  - `e` quits lazygit, focuses that window with `--remote-send`, then opens the file, so the cursor ends up in the file.
  - Not a new tab and not a nested Neovim. Outside Neovim, it just runs `nvim <file>`.
  - The edit command is written in fish syntax.

- Lazygit's own config lives in `~/.config/lazygit/config.yml`, outside the Neovim config. snacks.nvim loads it together with the synced theme. It holds:
  - Diffs render with `delta --dark --paging=never --syntax-theme="Solarized (dark)"`.
  - Mouse events are off and auto-fetch is off.
  - `C` in the files panel commits with commitizen (`git cz`).

### 6.5 Links · ✓ Done

- gitlinker.nvim: `:GitLink` copies a GitHub URL for the current line, or the selected range.

## 7 AI · ✓ Done

### 7.1 Copilot · ✓ Done

- copilot.lua with auto-trigger on, enabled in Markdown and help too.
  - Notes and docs benefit from suggestions as much as code does.
  - Requires `:Copilot auth` once.
  - On macOS, the terminal needs Option as Alt.

- The keys work in insert mode:

| KEYS            | ACTION                   |
| --------------- | ------------------------ |
| `<C-l>`         | Accepts the suggestion   |
| `Alt-l`         | Accepts a word           |
| `Alt-Shift-l`   | Accepts a line           |
| `Alt-] / Alt-[` | Cycle suggestions        |
| `<C-]>`         | Dismisses the suggestion |

## 8 Agentic coding · ✓ Done

These are small helpers for passing context from Neovim to an agent.

### 8.1 Copy paths for agents · ✓ Done

| KEYS         | ACTION                                                         | NOTES                                         |
| ------------ | -------------------------------------------------------------- | --------------------------------------------- |
| `<leader>yf` | Copies the current file's path relative to cwd with `#L<line>` | `e.g. lua/brioche1703/config/options.lua#L12` |
| `<leader>yp` | Copies the absolute path the same way                          |                                               |

- Both show the copied text in a notification.
  - Pasting the path into an agent's prompt points it at the exact line.

### 8.2 Helper keymaps · ✓ Done

| KEYS                  | ACTION                                                                                    | NOTES                                                                                                    |
| --------------------- | ----------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------- |
| `<leader>cc (visual)` | Copies the selection as a Markdown code block with `filename="…"` and `line=…` attributes | The same format Inkdrop uses for code-block attributes. Short language names (`tsx`, `jsx`, `ts`, `js`). |
| `<leader>j`           | Opens the project's `package.json` in a centered **80%** float. `q` or `Esc` closes it.   |                                                                                                          |

## 9 C++ development · ✓ Done

### 9.1 Prerequisites · ✓ Done

- LLVM toolchain:
  - clang++: compiler.
  - clangd: language server.
  - clang-format: formatting.
  - clang-tidy: static analysis.
  - lldb-dap: debugger.
- CMake + Ninja for building projects.
- Use the existing system installations, without installing duplicates through Mason.
- Support C++20 and C++23, respecting the project's standard.

### 9.2 Language server · ✓ Done

- clangd through nvim-lspconfig, enabled with vim.lsp.enable.
- Settings live in `after/lsp/clangd.lua`.
- Uses the existing blink.cmp capabilities and LSP keymaps.
- Background indexing, clang-tidy, and detailed completion enabled.
- Automatically suggests missing includes.
- Inlay hints for parameter names and deduced types.
- Reads project-specific `.clangd` and `compile_commands.json`.
- Finds compilation databases inside CMake build directories.
- Supports standalone C++ files without a compilation database.
  - Falls back to C++20 when no project configuration exists.

### 9.3 C++ navigation · ✓ Done

- clangd_extensions.nvim for additional clangd features.
- Existing navigation shortcuts from 5.7 remain unchanged.

| KEYS         | ACTION                            | NOTES                |
| ------------ | --------------------------------- | -------------------- |
| gh           | Switch between header and source  | .hpp / .cpp, .h / .c |
| `<leader>ct` | Show the type hierarchy           |                      |
| `<leader>cs` | Show symbol information           |                      |
| `<leader>cm` | Expand the macro under the cursor |                      |
| `<leader>ci` | Toggle inlay hints                |                      |
| `<leader>cA` | Show the abstract syntax tree     |                      |

### 9.4 Formatting and static analysis · ✓ Done

- conform.nvim uses `clang-format` for C, C++, Objective-C and Objective-C++.
- Format on save follows section 5.6.
- Respects the nearest `.clang-format`.
  - Falls back to Microsoft style with 4-space indentation and Allman braces.
- clang-tidy runs through clangd.
  - Respects the project's `.clang-tidy` configuration.
  - Avoid duplicate diagnostics from separate linters.
- Diagnostics use the existing configuration from 5.2.

### 9.5 CMake integration · ✓ Done

- CMake-tools.nvim for project configuration, building and running.
- Ninja as the default generator.
- Supports `CMakePresets.json` and `CMakeUserPresets.json`.
- Debug and Release build configurations.
- Generates `compile_commands.json` automatically where supported.
  - clangd uses the same compiler flags as the build system.
- Build output opens in a terminal.
- Compilation errors populate the quickfix list.
- Remembers the selected build and launch targets per project.

| KEYS         | ACTION                            | NOTES           |
| ------------ | --------------------------------- | --------------- |
| `<leader>mg` | Configure the project             |                 |
| `<leader>mb` | Build the project                 |                 |
| `<leader>mr` | Build and run the selected target |                 |
| `<leader>mc` | Clean the build                   |                 |
| `<leader>mB` | Clean and rebuild                 |                 |
| `<leader>mt` | Select build target               |                 |
| `<leader>ml` | Select launch target              |                 |
| `<leader>mv` | Select build configuration        | Debug / Release |
| `<leader>mp` | Select CMake preset               |                 |
| `<leader>ms` | Stop the running task             |                 |
| `<leader>mq` | Close the build and run panes     |                 |

### 9.6 Standalone files · ✓ Done

- Compile and run individual C++ files without requiring CMake.
  - Useful for exercises, experiments and small programs.
- Uses clang++ with C++20, debug symbols and compiler warnings.
- Saves the current buffer before compiling.
- Executables go into a dedicated cache directory.
  - No generated files next to source files.
- Runs in an interactive terminal supporting stdin.
- Compilation errors populate the quickfix list.
- Never runs an old executable after a failed compilation.

| KEYS         | ACTION                           | NOTES |
| ------------ | -------------------------------- | ----- |
| `<leader>rr` | Compile and run the current file |       |
| `<leader>rb` | Compile the current file         |       |
| `<leader>ra` | Compile and run with arguments   |       |
| `<leader>rs` | Stop the running program         |       |

### 9.7 Debugging · ✓ Done

- nvim-dap with the system lldb-dap adapter.
- nvim-dap-ui and nvim-nio for the debugging interface.
- nvim-dap-virtual-text shows variable values alongside code.
- Supports standalone files and CMake launch targets.
  - Build first with `<leader>rb` for standalone files or `<leader>mb` for CMake. Press `<F5>` to launch the built executable.
- Reads `.vscode/launch.json` for compatible debug configurations.
- Debug UI opens automatically when debugging starts.
- Debug UI closes when the session ends.
- Breakpoint icons use the shared icon set.

| KEYS         | ACTION                           | NOTES            |
| ------------ | -------------------------------- | ---------------- |
| `<F5>`       | Start or continue debugging      |                  |
| `<F9>`       | Toggle breakpoint                |                  |
| `<F6>`       | Step over                        |                  |
| `<F7>`       | Step into                        |                  |
| `<S-F7>`     | Step out                         |                  |
| `<S-F5>`     | Stop debugging                   |                  |
| `<leader>db` | Toggle breakpoint                |                  |
| `<leader>dB` | Set conditional breakpoint       |                  |
| `<leader>du` | Toggle debug UI                  |                  |
| `<leader>de` | Evaluate expression              | Also visual mode |
| `<leader>dr` | Toggle debug REPL                |                  |
| `<leader>dl` | Run the last debug configuration |                  |
| `<leader>dp` | Pause execution                  |                  |
| `<leader>dx` | Clear all breakpoints            |                  |

### 9.8 Testing · ✓ Done

- neotest with neotest-gtest for Google Test.
- CTest support through the CMake integration.
- Discovers tests from the project's build directory.
  - Name Google Test files `test_*.cpp` or `*_test.cpp`. Configure and build the test targets before running them.
  - If a file belongs to multiple executables, select it in the summary and run `:ConfigureGtest`.
- Test results appear in a summary panel.
- Failed tests show diagnostics and captured output.
- Supports debugging individual Google Tests.

| KEYS         | ACTION                        | NOTES |
| ------------ | ----------------------------- | ----- |
| `<leader>tt` | Run the nearest test          |       |
| `<leader>tf` | Run tests in the current file |       |
| `<leader>ta` | Run all tests                 |       |
| `<leader>tl` | Repeat the last test          |       |
| `<leader>td` | Debug the nearest test        |       |
| `<leader>ts` | Toggle test summary           |       |
| `<leader>to` | Show test output              |       |
| `<leader>tc` | Run CTest                     |       |

### 9.9 C++ syntax and context · ✓ Done

- nvim-treesitter-textobjects for structural editing.
- nvim-treesitter-context keeps the enclosing function or class
  visible at the top of the window while scrolling.
  - Maximum 3 lines of context.

| KEYS      | ACTION                   | NOTES                    |
| --------- | ------------------------ | ------------------------ |
| `af / if` | Around / inside function | Visual and operator mode |
| `ac / ic` | Around / inside class    |                          |
| `aa / ia` | Around / inside argument |                          |
| `]f / [f` | Next / previous function |                          |
| `]C / [C` | Next / previous class    |                          |

### 9.10 Snippets · ✓ Done

- friendly-snippets through blink.cmp.
- Custom C++ snippets live in `snippets/cpp.json`.
- Snippets use VS Code's snippet format.
- Tab and Shift-Tab move between snippet placeholders.

| TRIGGER  | ACTION                  |
| -------- | ----------------------- |
| `main`   | Main function           |
| `inc`    | Include a system header |
| `incl`   | Include a local header  |
| `class`  | Class declaration       |
| `struct` | Structure declaration   |
| `ns`     | Namespace               |
| `for`    | Traditional for loop    |
| `forr`   | Range-based for loop    |
| `lambda` | Lambda expression       |
| `cout`   | Standard output         |
| `cerr`   | Standard error          |
| `test`   | Google Test case        |

### 9.11 Code generation and refactoring · ✓ Done

- Keep `<leader>ca` for clangd refactorings, including moving an inline function body to the source file.
- Use `clanger.nvim` to create classes, structs, enums and interfaces from project templates.
  - Generate function definitions in the matching `.cpp` file from declarations in a header.
- Use Tree-sitter and Lua to generate getters, setters and constructors from class members.
  - Follow project naming conventions, e.g. `m_health` becomes `GetHealth() const` and `SetHealth(int health)`.
- Skip existing definitions and format generated code using the rules in 9.4.
- Group C++ generation shortcuts under **Generate** in which-key.

| KEYS         | ACTION                               |
| ------------ | ------------------------------------ |
| `<leader>G`  | Open the generation menu             |
| `<leader>Gi` | Generate a function implementation   |
| `<leader>GI` | Generate all missing implementations |
| `<leader>Gg` | Generate a getter                    |
| `<leader>Gs` | Generate a setter                    |
| `<leader>Ga` | Generate both getter and setter      |
| `<leader>Gc` | Generate a constructor               |
| `<leader>Gd` | Generate a destructor                |
| `<leader>Go` | Generate comparison operators        |
| `<leader>Gn` | Create a new class                   |
| `<leader>Gv` | Implement virtual functions          |
