-- AstroCore provides a central place to modify mappings, vim options, autocommands, and more!
-- Configuration documentation can be found with `:h astrocore`
-- NOTE: We highly recommend setting up the Lua Language Server (`:LspInstall lua_ls`)
--       as this provides autocomplete and documentation while editing

---@type LazySpec
return {
  "AstroNvim/astrocore",
  ---@type AstroCoreOpts
  opts = {
    -- vim options can be configured here
    options = {
      opt = { -- vim.opt.<key>
        relativenumber = true, -- sets vim.opt.relativenumber
        number = true, -- sets vim.opt.number
        signcolumn = "yes", -- sets vim.opt.signcolumn to yes
      },
    },
    -- mappings can be configured here (see `:h astrocore-mappings`)
    mappings = {
      n = {
        -- GitHub (snacks `gh` module) — remote actions, distinct from the
        -- local `<Leader>g` git maps. `<Leader>gp` is taken (Preview Git hunk).
        ["<Leader>gh"] = { desc = "󰊤 GitHub" },
        ["<Leader>ghp"] = { function() Snacks.picker.gh_pr() end, desc = "Pull requests (open)" },
        ["<Leader>ghP"] = { function() Snacks.picker.gh_pr { state = "all" } end, desc = "Pull requests (all)" },
        ["<Leader>ghi"] = { function() Snacks.picker.gh_issue() end, desc = "Issues (open)" },
        ["<Leader>ghI"] = { function() Snacks.picker.gh_issue { state = "all" } end, desc = "Issues (all)" },
        -- gh_diff requires a PR number (bare call errors), so prompt for one
        ["<Leader>ghd"] = {
          function()
            vim.ui.input({ prompt = "PR number: " }, function(n)
              n = tonumber(n)
              if n then Snacks.picker.gh_diff { pr = n } end
            end)
          end,
          desc = "PR diff (by number)",
        },
        ["<Leader>yr"] = {
          function()
            local ok, node = pcall(vim.treesitter.get_node)
            if not ok or not node then
              vim.notify("No tree-sitter parser for this buffer", vim.log.levels.WARN)
              return
            end
            local function name_of(n) return vim.treesitter.get_node_text(n:field("name")[1], 0) end
            local class_types = {
              class_declaration = true,
              interface_declaration = true,
              trait_declaration = true,
              enum_declaration = true,
            }
            local member, class
            local n = node
            while n do
              local t = n:type()
              if not member and (t == "method_declaration" or t == "function_definition") then
                member = name_of(n)
              elseif class_types[t] then
                class = name_of(n)
                break
              end
              n = n:parent()
            end
            local ns
            local row = vim.api.nvim_win_get_cursor(0)[1] - 1
            for child in node:tree():root():iter_children() do
              if child:type() == "namespace_definition" and child:start() <= row then ns = name_of(child) end
            end
            if not (class or member) then
              vim.notify("Cursor is not inside a class or function", vim.log.levels.WARN)
              return
            end
            local parts = {}
            if ns then table.insert(parts, ns) end
            if class then table.insert(parts, class) end
            if member and not class then table.insert(parts, member .. "()") end
            local ref = "\\" .. table.concat(parts, "\\")
            if member and class then ref = ref .. "::" .. member .. "()" end
            vim.fn.setreg("+", ref)
            vim.notify("Copied " .. ref)
          end,
          desc = "Copy PHP reference",
        },
      },
    },
  },
}
