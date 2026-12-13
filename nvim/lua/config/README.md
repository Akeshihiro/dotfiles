This directory contains different sets of configs.
Each configset is placed in its own directory.
This way it is possible to switch the config pretty easy by requiring the wanted config in the ~/nvim/init.lua file.

The default config targets Neovim 0.13 and uses `vim.pack`. Run `:packupdate`
to update plugins. The `nvim-pack-lock.json` file records their revisions.

Treesitter needs `tree-sitter-cli` 0.26.1 or later (installed through a package
manager, not npm), a C compiler, `tar`, and `curl`. After installing the CLI,
restart Neovim and run `:TSUpdate` to update any previously installed parsers.
The configured parsers are installed automatically. Treesitter selection uses
Neovim's built-in parent/child selection; scope selection requires a `locals`
query for the language.

No language servers are enabled by default. To install and enable one, add its
`nvim-lspconfig` name and configuration to the `servers` table in
`default/lsp.lua`, for example `lua_ls = {}`.

On machines previously using this Packer configuration, move the old Packer
package directory out of `site/pack` and remove its generated
`plugin/packer_compiled.lua` loader before starting the new configuration.
Otherwise the old plugins can be loaded alongside their `vim.pack` copies.
