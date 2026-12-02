{
  config,
  pkgs,
  lib,
  ...
}: let
  inherit (lib.generators) mkLuaInline;
in {
  programs.nvf.settings.vim = {
    theme = {
      enable = true;
      base16-colors = import ../../../../lib/base16-default-dark.nix;
      name = "base16";
    };

    ui = {
      ui2.enable = true;
      borders.enable = true;
      borders.plugins = {
        which-key.enable = true;
      };

      nvim-highlight-colors.enable = true;
      colorful-menu-nvim.enable = true;
      modes-nvim.enable = true;
    };

    statusline.lualine = {
      enable = true;
      setupOpts = {
        options = {
          disabled_filetypes.statusline = [
            "snacks_dashboard"
            "snacks_picker_list"
            "snacks_picker_input"
            "dashboard"
            "alpha"
          ];

          section_separators = {
            left = "";
            right = "";
          };
          component_separators = {
            left = "";
            right = "";
          };
        };
        extensions = lib.mkForce [
          (mkLuaInline ''
            {
              sections = {
                lualine_a = {
                  function()
                    local colors = require("base16-colorscheme").colors
                    local ft = vim.bo.filetype
                    if ft == "AvanteInput" then
                      return _G.pills.left("󰌌", "Input", colors.base0B, colors.base00)
                    elseif ft == "AvanteSelectedCode" then
                      return _G.pills.left("", "Code", colors.base0A, colors.base00)
                    else
                      return _G.pills.left("󰭹", "Chat", colors.base0D, colors.base00)
                    end
                  end
                },
                lualine_b = {},
                lualine_c = {},
                lualine_x = {},
                lualine_y = {},
                lualine_z = {}
              },
              inactive_sections = {
                lualine_a = {
                  function()
                    local colors = require("base16-colorscheme").colors
                    local ft = vim.bo.filetype
                    if ft == "AvanteInput" then
                      return _G.pills.left("󰌌", "Input", colors.base03, colors.base00, colors.base01, colors.base04)
                    elseif ft == "AvanteSelectedCode" then
                      return _G.pills.left("", "Code", colors.base03, colors.base00, colors.base01, colors.base04)
                    else
                      return _G.pills.left("󰭹", "Chat", colors.base03, colors.base00, colors.base01, colors.base04)
                    end
                  end
                },
                lualine_b = {},
                lualine_c = {},
                lualine_x = {},
                lualine_y = {},
                lualine_z = {}
              },
              filetypes = { "Avante", "AvanteInput", "AvanteSelectedCode", "AvanteSelectedFiles", "AvanteTodos" }
            }
          '')
          "quickfix"
        ];
        sections = {
          lualine_a = [
            (mkLuaInline ''
              function()
                local colors = require("base16-colorscheme").colors
                local mode_map = {
                  ['n'] = { name = 'NORMAL', color = colors.base0D },
                  ['no'] = { name = 'O-PENDING', color = colors.base0D },
                  ['nov'] = { name = 'O-PENDING', color = colors.base0D },
                  ['noV'] = { name = 'O-PENDING', color = colors.base0D },
                  ['no\22'] = { name = 'O-PENDING', color = colors.base0D },
                  ['niI'] = { name = 'NORMAL', color = colors.base0D },
                  ['niR'] = { name = 'NORMAL', color = colors.base0D },
                  ['niV'] = { name = 'NORMAL', color = colors.base0D },
                  ['nt'] = { name = 'NORMAL', color = colors.base0D },
                  ['ntT'] = { name = 'NORMAL', color = colors.base0D },
                  ['v'] = { name = 'VISUAL', color = colors.base0E },
                  ['vs'] = { name = 'VISUAL', color = colors.base0E },
                  ['V'] = { name = 'V-LINE', color = colors.base0E },
                  ['Vs'] = { name = 'V-LINE', color = colors.base0E },
                  ['\22'] = { name = 'V-BLOCK', color = colors.base0E },
                  ['\22s'] = { name = 'V-BLOCK', color = colors.base0E },
                  ['s'] = { name = 'SELECT', color = colors.base0E },
                  ['S'] = { name = 'S-LINE', color = colors.base0E },
                  ['\19'] = { name = 'S-BLOCK', color = colors.base0E },
                  ['i'] = { name = 'INSERT', color = colors.base0B },
                  ['ic'] = { name = 'INSERT', color = colors.base0B },
                  ['ix'] = { name = 'INSERT', color = colors.base0B },
                  ['R'] = { name = 'REPLACE', color = colors.base08 },
                  ['Rc'] = { name = 'REPLACE', color = colors.base08 },
                  ['Rx'] = { name = 'REPLACE', color = colors.base08 },
                  ['Rv'] = { name = 'V-REPLACE', color = colors.base08 },
                  ['Rvc'] = { name = 'V-REPLACE', color = colors.base08 },
                  ['Rvx'] = { name = 'V-REPLACE', color = colors.base08 },
                  ['c'] = { name = 'COMMAND', color = colors.base0A },
                  ['cv'] = { name = 'EX', color = colors.base0A },
                  ['ce'] = { name = 'EX', color = colors.base0A },
                  ['r'] = { name = 'PROMPT', color = colors.base0C },
                  ['rm'] = { name = 'MORE', color = colors.base0C },
                  ['r?'] = { name = 'CONFIRM', color = colors.base0C },
                  ['!'] = { name = 'SHELL', color = colors.base08 },
                  ['t'] = { name = 'TERMINAL', color = colors.base0D },
                }
                local mode = vim.api.nvim_get_mode().mode
                local info = mode_map[mode] or { name = mode, color = colors.base0D }
                return _G.pills.mode(info.name, info.color, colors.base00)
              end
            '')
          ];
          lualine_b = [
            {
              "@1" = mkLuaInline ''
                function()
                  local colors = require("base16-colorscheme").colors
                  local branch = vim.b.gitsigns_head or vim.g.loaded_fugitive and vim.fn.FugitiveHead() or ""
                  if branch == "" then
                    local ok, head = pcall(function() return vim.fn.system("git rev-parse --abbrev-ref HEAD 2>/dev/null"):gsub("\n", "") end)
                    if ok and head ~= "" and not head:find("fatal") then branch = head end
                  end
                  if branch == "" then return "" end
                  return _G.pills.left("", branch, colors.base0E, colors.base00)
                end
              '';
              on_click = mkLuaInline ''
                function()
                  Snacks.picker.git_branches()
                end
              '';
            }
          ];
          lualine_c = [
            {
              "@1" = "diff";
              colored = false;
              symbols = {
                added = "+ ";
                modified = "~ ";
                removed = "- ";
              };
            }
            ["diagnostics"]
          ];
          lualine_x = [
            (mkLuaInline ''
              function()
                if vim.v.hlsearch == 0 then return "" end
                local colors = require("base16-colorscheme").colors
                local s = vim.fn.searchcount({ recompute = 1, maxcount = 999 })
                if not s or s.total == 0 then return "" end
                return _G.pills.right(string.format("%d/%d", s.current, s.total), "", colors.base0A, colors.base00)
              end
            '')
          ];
          lualine_y = [];
          lualine_z = [];
        };
        inactive_sections = {
          lualine_a = [];
          lualine_b = [];
          lualine_c = [];
          lualine_x = [];
          lualine_y = [];
          lualine_z = [];
        };
      };
    };

    lazy.plugins = {
      "incline.nvim" = {
        lazy = false;
        package = pkgs.vimPlugins.incline-nvim;
        setupModule = "incline";
        setupOpts = {
          hide = {
            cursorline = false;
            focused_win = false;
            only_win = false;
          };
          ignore = {
            buftypes = "special";
            filetypes = [
              "snacks_dashboard"
              "snacks_picker_list"
              "snacks_picker_input"
              "dashboard"
              "alpha"
              "help"
            ];
            floating_wins = true;
            unlisted_buffers = true;
            wintypes = "special";
          };
          window = {
            padding = 0;
            margin = {
              horizontal = 1;
              vertical = 0;
            };
            placement = {
              horizontal = "right";
              vertical = "top";
            };
            options = {
              signcolumn = "no";
              wrap = false;
            };
            winhighlight = {
              active = {
                EndOfBuffer = "None";
                Normal = "Normal";
                Search = "None";
              };
              inactive = {
                EndOfBuffer = "None";
                Normal = "NormalNC";
                Search = "None";
              };
            };
          };
          render = mkLuaInline ''
            function(props)
              local fname = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(props.buf), ":t")
              if fname == "" then fname = "[No Name]" end

              local icon = "󰈚"
              local ok, mini_icons = pcall(require, "mini.icons")
              if ok then
                local i = mini_icons.get("file", fname)
                if i and i ~= "" then icon = i end
              end

              if vim.bo[props.buf].modified then fname = fname .. " " end
              if vim.bo[props.buf].readonly then fname = fname .. " " end

              local colors = require("base16-colorscheme").colors
              local accent = props.focused and colors.base0D or colors.base03
              local content_bg = props.focused and "${config.styles.pills.charcoal}" or colors.base01
              local content_fg = props.focused and "${config.styles.pills.charcoalFg}" or colors.base04

              return _G.pills.incline.left(icon, fname, accent, content_bg, content_fg)
            end
          '';
        };
      };
    };

    luaConfigRC.wallustAndLualine = ''
      package.path = package.path .. ";" .. vim.fn.expand("${config.xdg.configHome}/nvf/lua/?.lua")
      local ok, wallust = pcall(require, "wallust")
      if ok then
        wallust.setup()
      end

      _G.pills = _G.pills or {}

      local function get_contrast_fg(hex, dark_fg, light_fg)
        dark_fg = dark_fg or "#000000"
        light_fg = light_fg or "#ffffff"
        if not hex or type(hex) ~= "string" or #hex < 7 or hex:sub(1, 1) ~= "#" then
          return dark_fg
        end
        local r = tonumber(hex:sub(2, 3), 16) or 0
        local g = tonumber(hex:sub(4, 5), 16) or 0
        local b = tonumber(hex:sub(6, 7), 16) or 0
        local luminance = (0.299 * r + 0.587 * g + 0.114 * b) / 255
        return luminance >= 0.55 and dark_fg or light_fg
      end

      _G.pills.get_contrast_fg = get_contrast_fg

      local function clean_id(s)
        if not s then return "none" end
        return (tostring(s):gsub("[^%w_]", ""))
      end

      _G.pills.mode = function(content, color, bar_bg)
        if not content or content == "" then return "" end
        color = color or "#7677aa"
        bar_bg = bar_bg or "#000000"
        local fg = get_contrast_fg(color, "#000000", "#ffffff")

        local hl_id = "PillMode_" .. clean_id(color) .. "_" .. clean_id(fg) .. "_" .. clean_id(bar_bg)
        vim.api.nvim_set_hl(0, hl_id .. "_Cap",  { fg = color, bg = bar_bg })
        vim.api.nvim_set_hl(0, hl_id .. "_Body", { fg = fg, bg = color, bold = true })

        return string.format("%%#%s_Cap#${config.styles.pills.symbols.left}%%#%s_Body# %s %%#%s_Cap#${config.styles.pills.symbols.right}",
          hl_id, hl_id, content, hl_id)
      end

      _G.pills.left = function(icon, content, accent, bar_bg, content_bg, content_fg)
        if not content or content == "" then return "" end
        accent = accent or "#7677aa"
        bar_bg = bar_bg or "#000000"
        content_bg = content_bg or "${config.styles.pills.charcoal}"
        content_fg = content_fg or "${config.styles.pills.charcoalFg}"
        local icon_fg = get_contrast_fg(accent, "#000000", "#ffffff")

        local icon_str = tostring(icon or "")
        if not icon_str:match("%s$") then
          icon_str = icon_str .. " "
        end

        local hl_id = "PillLeft_" .. clean_id(accent) .. "_" .. clean_id(content_bg) .. "_" .. clean_id(bar_bg) .. "_" .. clean_id(content_fg) .. "_" .. clean_id(icon_fg)
        vim.api.nvim_set_hl(0, hl_id .. "_LeftCap",  { fg = accent, bg = bar_bg })
        vim.api.nvim_set_hl(0, hl_id .. "_Icon",     { fg = icon_fg, bg = accent })
        vim.api.nvim_set_hl(0, hl_id .. "_Body",     { fg = content_fg, bg = content_bg })
        vim.api.nvim_set_hl(0, hl_id .. "_RightCap", { fg = content_bg, bg = bar_bg })

        return string.format("%%#%s_LeftCap#${config.styles.pills.symbols.left}%%#%s_Icon#%s%%#%s_Body# %s %%#%s_RightCap#${config.styles.pills.symbols.right}",
          hl_id, hl_id, icon_str, hl_id, content, hl_id)
      end

      _G.pills.right = function(content, icon, accent, bar_bg, content_bg, content_fg)
        if not content or content == "" then return "" end
        accent = accent or "#7677aa"
        bar_bg = bar_bg or "#000000"
        content_bg = content_bg or "${config.styles.pills.charcoal}"
        content_fg = content_fg or "${config.styles.pills.charcoalFg}"
        local icon_fg = get_contrast_fg(accent, "#000000", "#ffffff")

        local icon_str = tostring(icon or "")
        if not icon_str:match("^%s") then
          icon_str = " " .. icon_str
        end

        local hl_id = "PillRight_" .. clean_id(accent) .. "_" .. clean_id(content_bg) .. "_" .. clean_id(bar_bg) .. "_" .. clean_id(content_fg) .. "_" .. clean_id(icon_fg)
        vim.api.nvim_set_hl(0, hl_id .. "_LeftCap",  { fg = content_bg, bg = bar_bg })
        vim.api.nvim_set_hl(0, hl_id .. "_Body",     { fg = content_fg, bg = content_bg })
        vim.api.nvim_set_hl(0, hl_id .. "_Icon",     { fg = icon_fg, bg = accent })
        vim.api.nvim_set_hl(0, hl_id .. "_RightCap", { fg = accent, bg = bar_bg })

        return string.format("%%#%s_LeftCap#${config.styles.pills.symbols.left}%%#%s_Body# %s %%#%s_Icon#%s%%#%s_RightCap#${config.styles.pills.symbols.right}",
          hl_id, hl_id, content, hl_id, icon_str, hl_id)
      end

      _G.pills.incline = {
        left = function(icon, content, accent, content_bg, content_fg, icon_fg)
          if not content or content == "" then return "" end
          accent = accent or "#7677aa"
          content_bg = content_bg or "${config.styles.pills.charcoal}"
          content_fg = content_fg or "${config.styles.pills.charcoalFg}"
          icon_fg = icon_fg or get_contrast_fg(accent, "#000000", "#ffffff")

          local icon_str = tostring(icon or "")
          if not icon_str:match("%s$") then
            icon_str = icon_str .. " "
          end

          return {
            { "${config.styles.pills.symbols.left}", guifg = accent },
            { icon_str, guifg = icon_fg, guibg = accent },
            { " " .. content .. " ", guifg = content_fg, guibg = content_bg },
            { "${config.styles.pills.symbols.right}", guifg = content_bg },
          }
        end,

        right = function(content, icon, accent, content_bg, content_fg, icon_fg)
          if not content or content == "" then return "" end
          accent = accent or "#7677aa"
          content_bg = content_bg or "${config.styles.pills.charcoal}"
          content_fg = content_fg or "${config.styles.pills.charcoalFg}"
          icon_fg = icon_fg or get_contrast_fg(accent, "#000000", "#ffffff")

          local icon_str = tostring(icon or "")
          if not icon_str:match("^%s") then
            icon_str = " " .. icon_str
          end

          return {
            { "${config.styles.pills.symbols.left}", guifg = content_bg },
            { " " .. content .. " ", guifg = content_fg, guibg = content_bg },
            { icon_str, guifg = icon_fg, guibg = accent },
            { "${config.styles.pills.symbols.right}", guifg = accent },
          }
        end,
      }

      setmetatable(_G.pills.incline, {
        __call = function(_, ...)
          return _G.pills.incline.left(...)
        end,
      })
      _G.mk_pill = _G.pills.left

      _G.update_lualine_theme = function()
        local colors = require("base16-colorscheme").colors
        local lualine_theme = {
          normal = {
            a = { fg = colors.base07, bg = colors.base00 },
            b = { fg = colors.base07, bg = colors.base00 },
            c = { fg = colors.base05, bg = colors.base00 },

            x = { fg = colors.base07, bg = colors.base00 },
            y = { fg = colors.base07, bg = colors.base00 },
            z = { fg = colors.base07, bg = colors.base00 },
          },
          insert = { a = { fg = colors.base07, bg = colors.base00 } },
          visual = { a = { fg = colors.base07, bg = colors.base00 } },
          replace = { a = { fg = colors.base07, bg = colors.base00 } },
          command = { a = { fg = colors.base07, bg = colors.base00 } },

          inactive = {
            a = { fg = colors.base07, bg = colors.base00 },
            b = { fg = colors.base07, bg = colors.base00 },
            c = { fg = colors.base07, bg = colors.base00 },

            x = { fg = colors.base07, bg = colors.base00 },
            y = { fg = colors.base07, bg = colors.base00 },
            z = { fg = colors.base07, bg = colors.base00 },
          },
        }
        local ok_l, lualine = pcall(require, "lualine")
        if ok_l then
          local cfg = lualine.get_config()
          cfg.options = cfg.options or {}
          cfg.options.theme = lualine_theme
          cfg.options.section_separators = ""
          cfg.options.component_separators = ""
          lualine.setup(cfg)
        end
      end

      _G.update_lualine_theme()
    '';
  };

  programs.wallust.settings = {
    templates.nvim = {
      template = "nvim-colors.lua";
      target = "${config.xdg.configHome}/nvf/lua/wallust.lua";
    };
    hooks.nvim = "${pkgs.procps}/bin/pkill -SIGUSR1 nvim || true";
  };
}
