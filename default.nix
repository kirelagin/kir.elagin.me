let
  sources = import ./nix/sources.nix {};
  haskell-nix = import sources."haskell.nix" {};
  nixpkgsSrc = haskell-nix.sources.nixpkgs-default;
  pkgs = import nixpkgsSrc { inherit (haskell-nix) config overlays; };

  project = pkgs.haskell-nix.stackProject {
    src = pkgs.haskell-nix.haskellLib.cleanGit {
      name = "kir.elagin.me";
      src = ./.;
    };
  };

in

project."kir-elagin-me".components.exes.site
