---@type LazySpec
return {
  {
    "axkirillov/unified.nvim",
    cmd = "Unified",
    opts = {
      signs = { add = "▎", delete = "▎", change = "▎" },
      -- AstroNvim's GitAdd/GitDelete/GitChange Nerd Font glyphs, byte-escaped because
      -- tools that strip Private Use Area characters silently blank them. Not taken
      -- from astroui.get_icon: the plugin appends a space and sign text caps at 2 cells,
      -- so astroui's no-Nerd-Font fallbacks ("[+]") would make nvim_buf_set_extmark throw.
      line_symbols = { add = "\239\131\190", delete = "\239\133\134", change = "\239\133\139" },
      -- These groups color the gutter sign; the line backgrounds come from the
      -- UnifiedDiff* groups linked in the astroui spec below.
      highlights = { add = "GitSignsAdd", delete = "GitSignsDelete", change = "GitSignsChange" },
    },
  },
  {
    "AstroNvim/astroui",
    ---@type AstroUIOpts
    opts = {
      highlights = {
        -- unified.nvim links these to `highlights.*` with `:hi default link`, which a
        -- colorscheme switch (auto-dark-mode) clears; astroui reapplies these on every switch.
        init = {
          UnifiedDiffAdd = { link = "DiffAdd" },
          UnifiedDiffDelete = { link = "DiffDelete" },
          UnifiedDiffChange = { link = "DiffChange" },
        },
      },
    },
  },
}
