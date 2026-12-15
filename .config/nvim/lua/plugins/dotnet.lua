local has_dotnet = vim.fn.executable("dotnet") == 1

-- The dotnet extra also installs F# tools, and its C# tools need the dotnet SDK.
local skip = { fantomas = true, csharpier = not has_dotnet, netcoredbg = not has_dotnet }

return {
  {
    "mason-org/mason.nvim",
    opts = function(_, opts)
      opts.ensure_installed = vim.tbl_filter(function(tool)
        return not skip[tool]
      end, opts.ensure_installed or {})
    end,
  },
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        fsautocomplete = { enabled = false },
        omnisharp = { enabled = has_dotnet },
      },
    },
  },
}
