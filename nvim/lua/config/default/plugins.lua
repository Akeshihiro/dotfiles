local function gh(repo)
  return "https://github.com/" .. repo
end

vim.api.nvim_create_autocmd("PackChanged", {
  callback = function(event)
    if event.data.kind ~= "install" and event.data.kind ~= "update" then
      return
    end

    local name = event.data.spec.name
    if name == "telescope-fzf-native.nvim" then
      local result = vim.system({ "make" }, { cwd = event.data.path }):wait()
      if result.code ~= 0 then
        local output = result.stderr and result.stderr ~= "" and result.stderr or result.stdout
        vim.notify("Failed to build " .. name .. ":\n" .. (output or "No output"), vim.log.levels.ERROR)
      end
    elseif name == "nvim-treesitter" and vim.fn.executable("tree-sitter") == 1 then
      if not event.data.active then
        vim.cmd.packadd("nvim-treesitter")
      end
      vim.cmd("TSUpdate")
    end
  end,
})

local plugins = {
  gh("nvim-lua/plenary.nvim"),
  { src = gh("nvim-telescope/telescope.nvim"), version = "v0.2.2" },
  { src = gh("nvim-treesitter/nvim-treesitter"), version = "main" },
  { src = gh("nvim-treesitter/nvim-treesitter-textobjects"), version = "main" },
  gh("neovim/nvim-lspconfig"),
  gh("mason-org/mason.nvim"),
  gh("mason-org/mason-lspconfig.nvim"),
  gh("j-hui/fidget.nvim"),
  gh("hrsh7th/nvim-cmp"),
  gh("hrsh7th/cmp-nvim-lsp"),
  gh("L3MON4D3/LuaSnip"),
  gh("saadparwaiz1/cmp_luasnip"),
  { src = gh("dracula/vim"), name = "dracula" },
  gh("nvim-lualine/lualine.nvim"),
  gh("numToStr/Comment.nvim"),
  gh("tpope/vim-sleuth"),
}

if vim.fn.executable("make") == 1 then
  table.insert(plugins, gh("nvim-telescope/telescope-fzf-native.nvim"))
end

vim.pack.add(plugins)
