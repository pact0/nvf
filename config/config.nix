{
  pkgs,
  lib,
  config,
  ...
}: let
  base16Keys = [
    "base00"
    "base01"
    "base02"
    "base03"
    "base04"
    "base05"
    "base06"
    "base07"
    "base08"
    "base09"
    "base0A"
    "base0B"
    "base0C"
    "base0D"
    "base0E"
    "base0F"
  ];
in {
  config.vim = {
    clipboard = {
      enable = true;
      registers = "unnamedplus";
      providers = {
        xclip.enable = true;
        wl-copy.enable = true;
      };
    };
    options = {
      foldenable = false;
      foldmethod = "manual";
    };

    globals.vim_markdown_folding_disable = 1;

    # smart-splits needs to know the multiplexer *before* it lazy-loads: it
    # sets tmux's `@pane-is-vim` pane option during startup, and without that
    # option tmux cannot tell a Neovim pane from a shell pane. Setting it via
    # `setupOpts` is too late because setup runs after startup.
    luaConfigPre = ''
      if vim.env.TMUX then
        vim.g.smart_splits_multiplexer_integration = "tmux"
      end
    '';

    luaConfigRC.nativeUi2 = ''
      -- Native Neovim 0.12+ cmdline/message UI (replaces noice).
      pcall(function()
        require('vim._core.ui2').enable({ enable = true })
      end)
    '';

    viAlias = true;
    vimAlias = true;

    searchCase = "smart";

    hideSearchHighlight = true;
    syntaxHighlighting = true;
    undoFile.enable = true;

    theme =
      if config.colors == null
      then {
        enable = true;
        name = "gruvbox";
        style = "dark";
        # transparent = true;
      }
      else {
        enable = true;
        name = "base16";
        base16-colors = lib.genAttrs base16Keys (key: config.colors.${key});
      };

    statusline = {
      lualine = {
        enable = true;
        integrations = {
          breadcrumbs.nvim-navic.enable = true;
          breadcrumbs.navbuddy.enable = true;
        };
      };
    };

    filetree.neo-tree.enable = true;

    treesitter = {
      enable = true;
      autotagHtml = true;
      context.enable = true;
      fold = true;
      grammars = pkgs.vimPlugins.nvim-treesitter.allGrammars;

      textobjects = {
        enable = true;
        setupOpts = {
          # select = {
          #   enable = true;
          #   keymaps = {
          #     af = "@function.outer";
          #   };
          #   lookahead = true;
          # };
        };
      };
    };

    autocomplete.enableSharedCmpSources = true;
    # autocomplete.blink-cmp.enable = true;
    # autocomplete.blink-cmp.friendly-snippets.enable = true;

    autocomplete.nvim-cmp.enable = true;

    spellcheck = {
      enable = true;
      languages = [
        "en"
        "pl"
      ];
      # programmingWordlist.enable = true;
    };

    autopairs.nvim-autopairs.enable = true;

    binds.whichKey = {
      enable = true;
      register = {
        "<leader>t" = "Test";
        "<leader>td" = "Debug";
      };
    };

    comments.comment-nvim.enable = true;
    debugger = {
      nvim-dap = {
        enable = true;
        ui.enable = true;
        ui.autoStart = true;

        presets = {
          codelldb.enable = true;
          lldb.enable = true;
        };
      };
    };

    diagnostics = {
      enable = true;
      config = {
        signs = lib.generators.mkLuaInline ''
          {
            [vim.diagnostic.severity.ERROR] = "󰅚 ",
            [vim.diagnostic.severity.WARN] = "󰀪 ",
            [vim.diagnostic.severity.INFO] = "󰅡 ",
            [vim.diagnostic.severity.HINT] = "󰌩 ",
          }
        '';
        virtual_text = true;
        underline = true;
        update_in_insert = false;
        severity_sort = true;
      };

      presets = {
        clangtidy.enable = true;
        cpplint.enable = true;

        deadnix.enable = true;

        dotenv-linter.enable = true;
        eslint_d.enable = true;
        htmlhint.enable = true;
      };

      nvim-lint.enable = true;
      nvim-lint.linters = {
        "cpp" = {};
      };
    };
    formatter = {
      conform-nvim = {
        # filetree.neo-tree.enable = true;
        enable = true;
        setupOpts.formatters_by_ft = {
          cmake = ["cmake_format"];
          # lisp = ["sbcl"];
        };

        presets = {
          biome-check.enable = true;
          biome-organize-imports.enable = true;
          biome.enable = true;

          clang-format.enable = true;

          dockerfmt.enable = true;
          just.enable = true;

          sbcl.enable = true;
          shfmt.enable = true;
        };
      };
    };

    git = {
      enable = true;
      neogit.enable = true;
    };

    lsp = {
      enable = true;
      formatOnSave = true;
      inlayHints.enable = true;
      lspSignature.enable = true;
      lspconfig.enable = true;
      lspkind.enable = true;
      lspsaga.enable = false;
      nvim-docs-view.enable = true;
      trouble.enable = true;

      presets = {
        tailwindcss-language-server.enable = true;
        typescript-language-server.enable = true;

        bash-language-server.enable = true;
        clangd.enable = true;
        docker-language-server.enable = true;
        gitlab-ci-ls.enable = true;
        just-lsp.enable = true;
        marksman.enable = true;
        rust-analyzer.enable = true;
        sqls.enable = true;
      };

      servers.typescript-language-server.settings = {
        typescript.updateImportsOnFileMove.enabled = "always";
        javascript.updateImportsOnFileMove.enabled = "always";
      };

      otter-nvim.enable = true;
    };

    repl.conjure.enable = true;

    mini = {
      ai.enable = true;
      align.enable = true;
      move = {
        enable = true;
        # Configure through setupOpts, not a second `require('mini.move').setup()`
        # later. mini.move never unregisters mappings between setup calls, so a
        # second setup would leave its default <M-h/j/k/l> line-moving maps
        # active and they would shadow smart-splits' pane navigation.
        setupOpts = {
          mappings = {
            left = "<C-h>";
            right = "<C-l>";
            down = "<C-j>";
            up = "<C-k>";

            line_left = "<C-h>";
            line_right = "<C-l>";
            line_down = "<C-j>";
            line_up = "<C-k>";
          };
          options.reindent_linewise = true;
        };
      };
      basics.enable = true;
      bracketed.enable = true;
      cursorword.enable = true;
      trailspace.enable = true;
      surround.enable = true;
      pick = {
        enable = true;
        setupOpts = {
          mappings = {
            "scroll_down" = "<C-j>";
            "scroll_up" = "<C-k>";
            "scroll_left" = "<C-h>";
            "scroll_right" = "<C-l>";

            "refine" = "<C-f>";
            "refine_marked" = "<M-f>";
          };
        };
      };
      extra.enable = true;
    };

    navigation.harpoon = {
      enable = true;
      mappings = {
        file1 = "<M-a>";
        file2 = "<M-s>";
        file3 = "<M-d>";
        file4 = "<M-f>";
      };
    };

    notes.obsidian = {
      enable = true;
      setupOpts = {
        "workspaces" = [
          {
            name = "personal";
            path = "~/Vaults/Vault";
          }
        ];

        templates = {
          folder = "~/Vaults/Vault/Templates";
        };

        daily_notes = {
          enabled = true;
          folder = "200 Personal/Daily";
          template = "~/Vaults/Vault/Templates/Daily Note Template";
        };
      };
    };

    notes.todo-comments.enable = true;

    projects.project-nvim.enable = true;

    session = {
      nvim-session-manager = {
        enable = true;
        setupOpts.autoload_mode = "GitSession";
        setupOpts.autosave_last_session = true;
      };
    };

    snippets.luasnip.enable = true;

    languages = {
      enableDAP = true;
      enableExtraDiagnostics = true;
      enableFormat = true;
      enableTreesitter = true;

      nix.enable = true;

      clojure.enable = true;

      docker = {
        enable = true;
        extraDiagnostics.enable = true;
      };

      assembly.enable = true;
      astro.enable = true;
      lua.enable = true;

      clang = {
        enable = true;

        cHeader = true;
        extraDiagnostics.enable = false; # TODO: check if annoying format warnings are gone
        dap.enable = true;
      };
      make.enable = true;
      cmake.enable = true;

      python.enable = true;
      python.dap.enable = true;

      bash.enable = true;
      css.enable = true;
      html.enable = true;

      typescript = {
        enable = true;
        treesitter.enable = true;
        extraDiagnostics.enable = true;
        extensions.ts-error-translator.enable = true;

        extraDiagnostics.types = [
          "biomejs"
          "eslint_d"
        ];
        format.type = ["biome"];
      };

      tsx = {
        enable = true;
        treesitter.enable = true;
        extraDiagnostics.enable = true;
        extraDiagnostics.types = ["biomejs"];
        format.type = ["biome"];
      };

      sql.enable = true;
      yaml.enable = true;
      json = {
        enable = true;
        format.type = ["biome"];
      };
      just.enable = true;
      xml.enable = true;

      lisp = {
        enable = true;

        format = {
          enable = true;
          type = ["emacs"];
        };
      };

      markdown = {
        enable = true;
        # languages.markdown.extensions.markview-nvim.enable = true;
        extensions.render-markdown-nvim.enable = true;
        lsp.enable = true;
        treesitter.enable = true;
      };
      tex.enable = true;
      toml.enable = true;

      rust = {
        enable = true;
        dap.enable = true;
        extensions.crates-nvim.enable = true;
      };
    };

    telescope = {
      enable = true;

      extensions = [
        {
          name = "fzf";
          packages = [pkgs.vimPlugins.telescope-fzf-native-nvim];
          setup = {
            fzf = {
              fuzzy = true;
            };
          };
        }
      ];
    };

    terminal = {
      toggleterm.enable = true;
      toggleterm.lazygit.enable = true;
    };

    ui = {
      # ui2 is enabled via luaConfigRC.nativeUi2: NVF's vim.ui.ui2 module still
      # passes `msg.msg.timeout` / `msg.cmd.height`, which 0.13 rejects.
      borders = {
        enable = true;
        globalStyle = "rounded";
      };
      colorful-menu-nvim.enable = true;
      colorizer.enable = true;

      fastaction.enable = true;
      # noice.enable = true;
      nvim-ufo.enable = true;
      smartcolumn.enable = true;
      nvim-highlight-colors.enable = true;
      nvim-highlight-colors.setupOpts.render = "virtual";
    };

    utility = {
      diffview-nvim.enable = true;
      direnv.enable = true;
      outline.aerial-nvim.enable = true;

      images.img-clip.enable = true;

      leetcode-nvim = {
        enable = true;
        setupOpts.image_support = false;
        setupOpts.lang = "cpp";
      };

      mkdir.enable = true;

      crazy-coverage.enable = true;

      csvview = {
        enable = true;
        autoEnable = true;
      };

      preview.markdownPreview.enable = true;

      motion.flash-nvim.enable = true;

      oil-nvim.enable = true;

      snacks-nvim = {
        enable = true;
        setupOpts = {
          image.enabled = true;
          notifier.enabled = true;
        };
      };
      smart-splits = {
        enable = true;
        keymaps = {
          # Match the tmux pane-navigation bindings.
          move_cursor_left = "<M-h>";
          move_cursor_down = "<M-j>";
          move_cursor_up = "<M-k>";
          move_cursor_right = "<M-l>";

          # Resize cannot share <M-h/j/k/l> with focus, so use Alt+arrows.
          resize_left = "<M-Left>";
          resize_down = "<M-Down>";
          resize_up = "<M-Up>";
          resize_right = "<M-Right>";
        };
      };

      undotree.enable = true;

      yazi-nvim.enable = true;

      grug-far-nvim.enable = true;
    };

    visuals = {
      fidget-nvim.enable = true;
      indent-blankline = {
        enable = true;
        setupOpts = {
          scope = {
            show_end = true;
            show_exact_scope = true;
            show_start = true;
          };
        };
      };
      nvim-web-devicons.enable = true;
      rainbow-delimiters.enable = true;
    };

    luaConfigPost = ''
      vim.treesitter.language.add('commonlisp', { filetypes = { 'lisp' } })

      vim.lsp.config("cl_lsp", {
        cmd = { "cl-lsp" },
        filetypes = { "lisp" },
        root_markers = { ".git" },
      })

      vim.lsp.enable("cl_lsp")

      local gen_spec = require('mini.ai').gen_spec
      require('mini.ai').setup({
        custom_textobjects = {
          -- Tweak argument to be recognized only inside `()` between `;`
          a = gen_spec.argument({ brackets = { '%b()' }, separator = ';' }),

          -- Tweak function call to not detect dot in function name
          f = gen_spec.function_call({ name_pattern = '[%w_]' }),

          -- Function definition (needs treesitter queries with these captures)
          F = gen_spec.treesitter({ a = '@function.outer', i = '@function.inner' }),

          -- Make `|` select both edges in non-balanced way
          ['|'] = gen_spec.pair('|', '|', { type = 'non-balanced' }),
        }
      })
      -- Clear native multicursors (and the search highlight) on <Esc>, so
      -- <C-l> can stay bound to its existing window/move mappings.
      local mc_ns = vim.api.nvim_create_namespace('nvim.multicursor')
      vim.keymap.set('n', '<Esc>', function()
        vim.api.nvim_buf_clear_namespace(0, mc_ns, 0, -1)
        vim.bo.follow = false
        vim.cmd('nohlsearch')
      end, { silent = true, desc = 'Clear multicursors and search highlight' })

      local externals_patterns = { 'externals', 'externals_m' }
      local function toggle_externals_filter()
        local values = require('telescope.config').values
        local current = values.file_ignore_patterns or {}
        local present = {}
        local has_externals = false
        for _, pat in ipairs(current) do
          local is_external = false
          for _, ext in ipairs(externals_patterns) do
            if pat == ext then
              is_external = true
              has_externals = true
            end
          end
          if not is_external then
            table.insert(present, pat)
          end
        end
        if not has_externals then
          for _, ext in ipairs(externals_patterns) do
            table.insert(present, ext)
          end
        end
        values.file_ignore_patterns = present
        vim.notify('Telescope: externals filter ' .. (has_externals and 'OFF' or 'ON'))
      end
      vim.keymap.set('n', '<leader>fe', toggle_externals_filter, { desc = 'Toggle externals filter in Telescope' })
    '';

    extraPackages = with pkgs; [
      cargo-nextest
      mermaid-cli
    ];

    extraPlugins = {
      overseer = {
        package = pkgs.vimPlugins.overseer-nvim;
        setup = "require('overseer').setup {}";
      };

      nvim-nio = {
        package = pkgs.vimPlugins.nvim-nio;
      };
      plenary-nvim = {
        package = pkgs.vimPlugins.plenary-nvim;
      };

      neotest = {
        package = pkgs.vimPlugins.neotest;
        setup = ''
          local neotest = require("neotest")

          neotest.setup({
            adapters = {
              require("neotest-vitest"),
              -- require("neotest-bun"),
              require("neotest-rust")({ args = { "--no-capture" } }),
              require("neotest-gtest").setup({}),
              require("neotest-ctest").setup({}),
            },
          })

          local map = vim.keymap.set

          map("n", "<leader>tn", function()
            neotest.run.run()
          end, { desc = "Run nearest test" })

          map("n", "<leader>tf", function()
            neotest.run.run(vim.fn.expand("%"))
          end, { desc = "Run file tests" })

          map("n", "<leader>ta", function()
            neotest.run.run(vim.uv.cwd())
          end, { desc = "Run all tests" })

          map("n", "<leader>ts", function()
            neotest.summary.toggle()
          end, { desc = "Toggle test summary" })

          map("n", "<leader>to", function()
            neotest.output.open({ enter = true })
          end, { desc = "Open test output" })

          map("n", "<leader>tdn", function()
            neotest.run.run({ strategy = "dap" })
          end, { desc = "Debug nearest test" })

          map("n", "<leader>tdf", function()
            neotest.run.run(vim.fn.expand("%"), { strategy = "dap" })
          end, { desc = "Debug file tests" })
        '';
      };
      neotest-vitest = {
        package = pkgs.vimPlugins.neotest-vitest;
      };
      # neotest-bun = {
      #   package = pkgs.vimPlugins.neotest-bun;
      # };
      neotest-rust = {
        package = pkgs.vimPlugins.neotest-rust;
      };
      neotest-gtest = {
        package = pkgs.vimPlugins.neotest-gtest;
      };
      neotest-ctest = {
        package = pkgs.vimPlugins.neotest-ctest;
      };
    };
  };
}
