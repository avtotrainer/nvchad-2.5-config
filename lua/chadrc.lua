-- This file  needs to have same structure as nvconfig.lua
-- https://github.com/NvChad/NvChad/blob/v2.5/lua/nvconfig.lua

---@type ChadrcConfig
local M = {}

-- თემა — სისტემის პალიტრა (NixOS Flake: home/alacritty/alacritty.nix).
-- NvChad v2.5: theme / transparency / hl_override ეკუთვნის M.base46-ს (M.ui-ში იგნორირდება).
M.base46 = {
  theme = "gruvbox",
  transparency = true,

  -- base03 = ტერმინალის ფერი 8 (bright black). base46-ის #484442 ზედმეტად ჩამქრალია;
  -- #928374 = gruvbox gray, იგივე, რაც alacritty-ში.
  changed_themes = {
    gruvbox = {
      base_16 = { base03 = "#928374" },
    },
  },

  hl_override = {
    Comment = { italic = true },
    ["@comment"] = { italic = true },
    DiffChange = {
      bg = "#464414",
      fg = "none",
    },
    DiffAdd = {
      bg = "#103507",
      fg = "none",
    },
    DiffRemoved = {
      bg = "#461414",
      fg = "none",
    },
  },
}

M.ui = {
  statusline = {
    theme = "vscode_colored",
  },
}

M.nvdash = {
  load_on_startup = true,
  header = {
    "██████╗ ██╗   ██╗██████╗ ██████╗ ██╗     ███████╗",
    "██╔══██╗██║   ██║██╔══██╗██╔══██╗██║     ██╔════╝",
    "██████╔╝██║   ██║██████╔╝██████╔╝██║     █████╗  ",
    "██╔═══╝ ██║   ██║██╔══██╗██╔═══╝ ██║     ██╔══╝  ",
    "██║     ╚██████╔╝██║  ██║██║     ███████╗███████╗",
    "╚═╝      ╚═════╝ ╚═╝  ╚═╝╚═╝     ╚══════╝╚══════╝",
  },
}

-- :MasonInstallAll LSP-ებს მხოლოდ მაშინ ხედავს, როცა lspconfig უკვე ჩატვირთულია
-- (ფაილის გახსნის შემდეგ), ამიტომ Windows-ზე სია აქ ცხადადაა.
-- NixOS-ზე ეს ხელსაწყოები nix-იდან მოდის.
if vim.fn.has("win32") == 1 then
  local pkgs = {
    "lua-language-server",
    "pyright",
    "ruff",
    "typescript-language-server",
    "html-lsp",
    "css-lsp",
    "clangd",
  }
  local skip = {}
  if vim.fn.executable("go") == 1 then
    table.insert(pkgs, "gopls")
  else
    skip = { "gopls" } -- Mason-ის gopls-ს Go სჭირდება (install.ps1 -WithGo)
  end
  M.mason = { pkgs = pkgs, skip = skip }
end

return M
