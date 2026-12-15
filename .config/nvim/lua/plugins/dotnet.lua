local has_dotnet = vim.fn.executable("dotnet") == 1

-- The dotnet extra also installs F# tools, and its C# tools need the dotnet SDK.
local skip = { fantomas = true, csharpier = not has_dotnet, netcoredbg = not has_dotnet }

-- Mason's OmniSharp v2.0.0 download link is dead, so pin the last one that works.
if has_dotnet then
  vim.api.nvim_create_autocmd("FileType", {
    pattern = "cs",
    once = true,
    callback = function()
      if vim.fn.isdirectory(vim.fn.stdpath("data") .. "/mason/packages/omnisharp") == 0 then
        vim.cmd("MasonInstall omnisharp@v1.39.15")
      end
    end,
  })
end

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
        omnisharp = {
          enabled = has_dotnet,
          mason = false,
          cmd_env = { DOTNET_ROLL_FORWARD = "LatestMajor" },
        },
      },
    },
  },
}
