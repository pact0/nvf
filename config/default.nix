{lib, ...}: let
  inherit (lib.options) mkEnableOption;
in {
  imports = [
    ./vim.nix
    ./config.nix
    ./keymaps.nix
  ];

  options = {
    theme = lib.mkOption {
      default = "catppuccin";
      type = lib.types.str;
    };

    colors = lib.mkOption {
      default = null;
      type = lib.types.nullOr (lib.types.attrsOf lib.types.str);
      description = "Base16 palette (base00..base0F) used for the Neovim theme instead of the built-in gruvbox theme.";
    };

    color = lib.mkOption {
      default = arg: "require('base16-colorscheme').colors." + arg;
      # type = lib.types.attrsOf (lib.types.str);
    };

    aiTools = {
      enable = mkEnableOption "GTK theming options";
    };

    assistant = lib.mkOption {
      default = "copilot";
      type = lib.types.enum [
        "copilot"
        "none"
      ];
    };
  };
}
