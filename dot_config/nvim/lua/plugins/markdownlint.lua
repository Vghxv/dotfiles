-- Use the global markdownlint config for both linting (nvim-lint) and fixing (conform)
local args = { "--config", vim.fn.expand("~/.config/markdownlint/.markdownlint-cli2.yaml") }

return {
  {
    "mfussenegger/nvim-lint",
    opts = { linters = { ["markdownlint-cli2"] = { prepend_args = args } } },
  },
  {
    "stevearc/conform.nvim",
    opts = { formatters = { ["markdownlint-cli2"] = { prepend_args = args } } },
  },
}
