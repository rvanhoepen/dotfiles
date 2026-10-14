local opencode_cmd = "opencode"

local terminal_opts = {
  env = {
    OPENCODE_CLI_CONFIG_CONTENT = '{"mouse":false}',
  },
  win = {
    position = "right",
    enter = false,
  },
}

return {
  {
    "nickjvandyke/opencode.nvim",
    -- Use main branch for OpenCode v2
    dependencies = {
      {
        "folke/snacks.nvim",
        optional = true,
        opts = {
          input = {},
          picker = {
            actions = {
              opencode_send = function(picker)
                local items = vim.tbl_map(function(item)
                  return item.file
                      and require("opencode").format({
                        path = item.file,
                        from = item.pos,
                        to = item.end_pos,
                      })
                    or item.text
                end, picker:selected({ fallback = true }))

                require("opencode").prompt(table.concat(items, ", ") .. " ")
              end,
            },
            win = {
              input = {
                keys = {
                  ["<a-a>"] = { "opencode_send", mode = { "n", "i" } },
                },
              },
            },
          },
        },
      },
    },

    init = function()
      ---@type opencode.Opts
      vim.g.opencode_opts = {
        server = {
          start = function()
            require("snacks.terminal").open(opencode_cmd, terminal_opts)
          end,
        },
      }

      vim.o.autoread = true

      local selection_group = vim.api.nvim_create_augroup("OpenCodeTerminalSelection", { clear = true })
      vim.api.nvim_create_autocmd("TermOpen", {
        group = selection_group,
        pattern = "*opencode*",
        callback = function(event)
          local function send_to_opencode(keys)
            local job_id = vim.b[event.buf].terminal_job_id
            if job_id then
              vim.api.nvim_chan_send(job_id, keys)
            end
          end

          vim.keymap.set({ "n", "x", "t" }, "<LeftRelease>", function()
            vim.schedule(function()
              local mode = vim.fn.mode()
              if mode == "v" or mode == "V" or mode == "\22" then
                vim.cmd('normal! "+y')
              end
            end)
            return "<LeftRelease>"
          end, {
            buffer = event.buf,
            expr = true,
            silent = true,
          })

          vim.keymap.set({ "n", "t" }, "<ScrollWheelUp>", function()
            send_to_opencode("\27\25")
          end, {
            buffer = event.buf,
            silent = true,
            desc = "Scroll OpenCode up",
          })

          vim.keymap.set({ "n", "t" }, "<ScrollWheelDown>", function()
            send_to_opencode("\27\5")
          end, {
            buffer = event.buf,
            silent = true,
            desc = "Scroll OpenCode down",
          })
        end,
      })

      vim.keymap.set("n", "+", "<C-a>", {
        desc = "Increment under cursor",
        noremap = true,
      })

      vim.keymap.set("n", "-", "<C-x>", {
        desc = "Decrement under cursor",
        noremap = true,
      })
    end,

    keys = {
      {
        "<C-a>",
        function()
          require("opencode").ask("@this: ")
        end,
        mode = { "n", "x" },
        desc = "Ask OpenCode",
      },
      {
        "<C-x>",
        function()
          require("opencode").select()
        end,
        mode = { "n", "x" },
        desc = "Execute OpenCode action",
      },
      {
        "<C-.>",
        function()
          require("snacks.terminal").toggle(opencode_cmd, terminal_opts)
        end,
        mode = { "n", "t" },
        desc = "Toggle OpenCode",
      },
      {
        "go",
        function()
          return require("opencode").operator("@this ")
        end,
        mode = { "n", "x" },
        expr = true,
        desc = "Add range to OpenCode",
      },
      {
        "goo",
        function()
          return require("opencode").operator("@this ") .. "_"
        end,
        expr = true,
        desc = "Add line to OpenCode",
      },
      {
        "<S-C-u>",
        function()
          require("opencode").command("session.half.page.up")
        end,
        desc = "Scroll OpenCode up",
      },
      {
        "<S-C-d>",
        function()
          require("opencode").command("session.half.page.down")
        end,
        desc = "Scroll OpenCode down",
      },
    },
  },
}
