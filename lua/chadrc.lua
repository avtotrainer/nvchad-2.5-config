-- This file  needs to have same structure as nvconfig.lua
-- https://github.com/NvChad/NvChad/blob/v2.5/lua/nvconfig.lua

---@type ChadrcConfig
local M = {}

-- თემა — სისტემის პალიტრა (NixOS Flake: home/alacritty/alacritty.nix).
-- NvChad v2.5: theme / transparency / hl_override ეკუთვნის M.base46-ს (M.ui-ში იგნორირდება).
M.base46 = {
  theme = "gruvbox",
  transparency = true,

  -- #928374 = gruvbox gray, იგივე, რაც alacritty-ში (bright black). base46-ის ორიგინალები
  -- ფონზე თითქმის არ ჩანს:
  --   base03  (#484442) — ტერმინალის ფერი 8
  --   grey_fg (#4e4e4e) — Comment, @comment, cmp/blink ჩარჩოები, gitsigns blame, nvim-tree, dap, leap …
  changed_themes = {
    gruvbox = {
      base_16 = { base03 = "#928374" },
      base_30 = { grey_fg = "#928374" },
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

  -- ახალი ჯგუფები hl_add-ში (hl_override მხოლოდ base46-ში უკვე არსებულ ჯგუფებს ცვლის).
  hl_add = {
    -- Copilot-ის შეთავაზება — იგივე grey_fg, რაც კომენტარებს (ზემოთ changed_themes)
    CopilotSuggestion = { fg = "grey_fg", italic = true },
  },
}

M.ui = {
  statusline = {
    theme = "vscode_colored",
  },
}

M.nvdash = {
  load_on_startup = false, -- ხელით: :Nvdash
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
