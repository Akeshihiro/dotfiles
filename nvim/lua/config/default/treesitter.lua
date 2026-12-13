local parsers = { "c", "cpp", "c_sharp", "go", "lua", "python", "rust", "html", "css", "javascript", "typescript", "vim", "zig" }

local function attach(buf, filetype)
  local language = vim.treesitter.language.get_lang(filetype)
  if not language or not vim.treesitter.language.add(language) then
    return
  end

  vim.treesitter.start(buf, language)
  if filetype ~= "python" and vim.treesitter.query.get(language, "indents") then
    vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
  end

  vim.keymap.set({ "n", "x" }, "<C-Space>", function()
    vim.treesitter.select("parent")
  end, { buf = buf, desc = "Expand Treesitter selection" })
  vim.keymap.set("x", "<C-Backspace>", function()
    vim.treesitter.select("child")
  end, { buf = buf, desc = "Shrink Treesitter selection" })
  vim.keymap.set("x", "<C-s>", function()
    require("nvim-treesitter-textobjects.select").select_textobject("@local.scope", "locals")
  end, { buf = buf, desc = "Select enclosing scope" })
end

vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("ConfigTreesitter", { clear = true }),
  callback = function(event)
    attach(event.buf, event.match)
  end,
})

if vim.fn.executable("tree-sitter") == 1 then
  require("nvim-treesitter").install(parsers):await(function()
    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
      if vim.api.nvim_buf_is_loaded(buf) and vim.bo[buf].filetype ~= "" then
        attach(buf, vim.bo[buf].filetype)
      end
    end
  end)
else
  vim.notify("tree-sitter CLI is missing; install it and run :TSUpdate", vim.log.levels.WARN)
end

require("nvim-treesitter-textobjects").setup {
  select = { lookahead = true },
  move = { set_jumps = true },
}

local select = require("nvim-treesitter-textobjects.select")
for key, capture in pairs({
  aa = "@parameter.outer",
  ia = "@parameter.inner",
  af = "@function.outer",
  ["if"] = "@function.inner",
  ac = "@class.outer",
  ic = "@class.inner",
}) do
  vim.keymap.set({ "x", "o" }, key, function()
    select.select_textobject(capture, "textobjects")
  end)
end

local move = require("nvim-treesitter-textobjects.move")
for method, mappings in pairs({
  goto_next_start = { ["]m"] = "@function.outer", ["]]"] = "@class.outer" },
  goto_next_end = { ["]M"] = "@function.outer", ["]["] = "@class.outer" },
  goto_previous_start = { ["[m"] = "@function.outer", ["[["] = "@class.outer" },
  goto_previous_end = { ["[M"] = "@function.outer", ["[]"] = "@class.outer" },
}) do
  for key, capture in pairs(mappings) do
    vim.keymap.set({ "n", "x", "o" }, key, function()
      move[method](capture, "textobjects")
    end)
  end
end

local swap = require("nvim-treesitter-textobjects.swap")
vim.keymap.set("n", "<leader>a", function() swap.swap_next("@parameter.inner") end)
vim.keymap.set("n", "<leader>A", function() swap.swap_previous("@parameter.inner") end)
