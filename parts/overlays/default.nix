{inputs, ...}: {
  # Use the Neovim build from the nightly overlay instead of nixpkgs' pinned
  # version. nvf defaults `vim.package` to `pkgs.neovim-unwrapped`, so this
  # makes the wrapped configuration run the newest Neovim.
  flake.overlays.neovim = inputs.neovim-nightly-overlay.overlays.default;

  # nixpkgs' `spdx` and `language-docker` Haskell packages have upper bounds
  # that are too strict for the GHC 9.12 package set in current
  # nixos-unstable. `hadolint` depends on both, so it fails to build.
  #
  # Relax the version bounds until nixpkgs ships compatible packages.
  # Remove this overlay once `nix run nixpkgs#hadolint` works again.
  flake.overlays.default = _final: prev: let
    haskellPackages = prev.haskellPackages.override {
      overrides = _hself: hsuper: {
        spdx = prev.haskell.lib.doJailbreak hsuper.spdx;
        language-docker = prev.haskell.lib.doJailbreak hsuper.language-docker;
      };
    };
  in {
    hadolint = prev.haskell.lib.justStaticExecutables haskellPackages.hadolint;
  };
}
