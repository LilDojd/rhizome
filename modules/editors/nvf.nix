{ inputs, config, ... }:
{
  flake-file.inputs.nvf = {
    url = "github:notashelf/nvf";
    inputs = {
      nixpkgs.follows = "nixpkgs";
      flake-compat.follows = "dedupe_flake-compat";
    };
  };

  flake.modules.nixos.foundation.environment.persistence."/persistent".users.${config.flake.meta.owner.username}.directories =
    [
      ".local/state/nvim"
      ".cache/nvim"
    ];
  flake.modules.homeManager.base =
    hmArgs@{ pkgs, ... }:
    {
      imports = [ inputs.nvf.homeModules.default ];

      # TODO: re-enable when Stylix uses vim.theme.themes.
      stylix.targets.nvf.enable = false;

      programs.nvf = {
        enable = true;

        settings.vim = {
          theme = {
            enable = true;
            default = "mini-base16";
            themes.mini-base16 = {
              enable = true;
              setupOpts = pkgs.lib.filterAttrs (
                name: _: builtins.match "base0[0-9A-F]" name != null
              ) hmArgs.config.lib.stylix.colors.withHashtag;
            };
          };

          lsp.enable = true;
          vimAlias = true;
          viAlias = true;
          withNodeJs = true;
          lineNumberMode = "relNumber";
          enableLuaLoader = true;
          preventJunkFiles = true;
          options = {
            tabstop = 4;
            shiftwidth = 2;
            wrap = false;
          };

          clipboard = {
            enable = true;
            registers = "unnamedplus";
            providers = {
              wl-copy.enable = pkgs.stdenv.hostPlatform.isLinux;
              xsel.enable = pkgs.stdenv.hostPlatform.isLinux;
            };
          };

          diagnostics = {
            enable = true;
            config = {
              virtual_lines.enable = true;
              underline = true;
            };
          };

          keymaps = [
            {
              key = "<leader>e";
              mode = [ "n" ];
              action = "<CMD>Neotree toggle<CR>";
              silent = false;
            }
            {
              key = "jk";
              mode = [ "i" ];
              action = "<ESC>";
              desc = "Exit insert mode";
            }
            {
              key = "<leader>nh";
              mode = [ "n" ];
              action = ":nohl<CR>";
              desc = "Clear search highlights";
            }
            {
              key = "<leader>ff";
              mode = [ "n" ];
              action = "<cmd>Telescope find_files<cr>";
              desc = "Search files by name";
            }
            {
              key = "<leader>lg";
              mode = [ "n" ];
              action = "<cmd>Telescope live_grep<cr>";
              desc = "Search files by contents";
            }
            {
              key = "<leader>fe";
              mode = [ "n" ];
              action = "<cmd>Neotree toggle<cr>";
              desc = "File browser toggle";
            }
            {
              key = "<C-h>";
              mode = [ "i" ];
              action = "<Left>";
              desc = "Move left in insert mode";
            }
            {
              key = "<C-j>";
              mode = [ "i" ];
              action = "<Down>";
              desc = "Move down in insert mode";
            }
            {
              key = "<C-k>";
              mode = [ "i" ];
              action = "<Up>";
              desc = "Move up in insert mode";
            }
            {
              key = "<C-l>";
              mode = [ "i" ];
              action = "<Right>";
              desc = "Move right in insert mode";
            }
          ];

          telescope.enable = true;

          spellcheck = {
            enable = true;
            languages = [ "en" ];
            programmingWordlist.enable = true;
          };

          lsp = {
            formatOnSave = true;
            lspkind.enable = false;
            lightbulb.enable = false;
            lspsaga.enable = false;
            trouble.enable = true;
            lspSignature.enable = true;
            otter-nvim.enable = false;
            nvim-docs-view.enable = false;
          };

          languages = {
            enableFormat = true;
            enableTreesitter = true;
            enableExtraDiagnostics = true;
            nix.enable = true;
            rust.enable = true;
            clang.enable = true;
            zig.enable = true;
            python.enable = true;
            markdown.enable = true;
            lua.enable = true;
            typst.enable = true;
          };
          visuals = {
            nvim-web-devicons.enable = true;
            nvim-cursorline.enable = true;
            cinnamon-nvim.enable = true;
            fidget-nvim.enable = true;
            highlight-undo.enable = true;
            indent-blankline.enable = true;
            rainbow-delimiters.enable = true;
          };

          statusline.lualine = {
            enable = true;
            setupOpts.options.theme = "base16";
            integrations.breadcrumbs = {
              navbuddy.enable = false;
              nvim-navic.enable = false;
            };
          };

          autopairs.nvim-autopairs.enable = true;
          autocomplete.nvim-cmp.enable = true;
          snippets.luasnip.enable = true;
          tabline.nvimBufferline.enable = true;
          treesitter.context.enable = false;
          binds = {
            whichKey.enable = true;
            cheatsheet.enable = true;
          };
          git = {
            enable = true;
            gitsigns.enable = true;
            gitsigns.codeActions.enable = false;
          };
          projects.project-nvim.enable = true;
          dashboard.dashboard-nvim.enable = true;
          filetree.neo-tree.enable = true;
          notify = {
            nvim-notify.enable = true;
            nvim-notify.setupOpts.background_colour = "#${hmArgs.config.lib.stylix.colors.base01}";
          };
          utility = {
            preview.markdownPreview.enable = true;
            ccc.enable = false;
            vim-wakatime.enable = false;
            icon-picker.enable = false;
            surround.enable = true;
            diffview-nvim.enable = true;
            motion = {
              hop.enable = false;
              leap.enable = true;
              precognition.enable = false;
            };
            images = {
              image-nvim.enable = false;
            };
          };
          ui = {
            borders.enable = true;
            noice.enable = true;
            colorizer.enable = true;
            illuminate.enable = true;
            smartcolumn = {
              enable = true;
            };
            fastaction.enable = true;
          };

          session = {
            nvim-session-manager.enable = false;
          };
          comments = {
            comment-nvim.enable = false;
          };
        };
      };
    };
}
