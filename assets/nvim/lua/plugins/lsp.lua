vim.pack.add({
  "https://github.com/neovim/nvim-lspconfig",
  "https://github.com/folke/lazydev.nvim",
})

require("lazydev").setup({
  library = {
    { path = "${3rd}/luv/library", words = { "vim%uv" } },
  },
})

local vue_language_server_path = vim.fn.stdpath("data") ..
    "/mason/packages/vue-language-server/node_modules/@vue/language-server"

local vue_plugin = {
  name = "@vue/typescript-plugin",
  location = vue_language_server_path,
  languages = { "vue" },
  configNamespace = "typescript",
}

local function is_vue_project(bufnr)
  local pkg = vim.fs.find("package.json", {
    upward = true,
    path = vim.fs.dirname(vim.api.nvim_buf_get_name(bufnr)),
  })[1]
  if not pkg then
    return false
  end
  local ok, data = pcall(vim.json.decode, table.concat(vim.fn.readfile(pkg), "\n"))
  if not ok or type(data) ~= "table" then
    return false
  end
  for _, field in ipairs({ "dependencies", "devDependencies", "peerDependencies" }) do
    if type(data[field]) == "table" and (data[field].vue or data[field].nuxt) then
      return true
    end
  end
  return false
end

local ts_ls_root_dir = vim.lsp.config.ts_ls.root_dir
vim.lsp.config("ts_ls", {
  init_options = {
    plugins = { vue_plugin },
  },
  filetypes = { "typescript", "javascript", "javascriptreact", "typescriptreact", "vue" },
  root_dir = function(bufnr, on_dir)
    if is_vue_project(bufnr) then
      ts_ls_root_dir(bufnr, on_dir)
    end
  end,
})

local tsc_root_dir = vim.lsp.config.tsc.root_dir
vim.lsp.config("tsc", {
  root_dir = function(bufnr, on_dir)
    if not is_vue_project(bufnr) then
      tsc_root_dir(bufnr, on_dir)
    end
  end,
})

vim.lsp.config("tailwindcss", {
  capabilities = {
    textDocument = {
      completion = {
        dynamicRegistration = false,
      },
    },
  },
})

vim.lsp.config("oxlint", {
  filetypes = {
    "javascript",
    "javascriptreact",
    "typescript",
    "typescriptreact",
    "json",
    "vue",
    "astro",
    "svelte",
  },
  settings = {
    typeAware = true,
  },
})

vim.lsp.config("pyright", {
  settings = {
    pyright = {
      disableOrganizeImports = true,
    },
    python = {
      analysis = {
        ignore = { "*" },
      },
    },
  },
})

vim.lsp.enable({
  "lua_ls",
  "tsc",
  "ts_ls",
  "tailwindcss",
  "vue_ls",
  "oxlint",
  "ruff",
  "pyright",
  "ocamllsp",
  "gleam"
})

local diagnostic_icons = require("config.icons").diagnostics

vim.diagnostic.config({
  virtual_text = true,
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = diagnostic_icons.Error,
      [vim.diagnostic.severity.WARN] = diagnostic_icons.Warn,
      [vim.diagnostic.severity.INFO] = diagnostic_icons.Info,
      [vim.diagnostic.severity.HINT] = diagnostic_icons.Hint,
    },
  },
})
