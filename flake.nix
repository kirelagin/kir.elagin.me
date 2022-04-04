# SPDX-FileCopyrightText: 2021 Kirill Elagin <https://kir.elagin.me/>
#
# SPDX-License-Identifier: CC0-1.0

{
  inputs = {
    flake-utils.url = "github:numtide/flake-utils";
    haskell-nix = {
      url = "github:input-output-hk/haskell.nix";
      inputs.hackage.follows = "hackage";
      inputs.stackage.follows = "stackage";
    };
    nixpkgs.follows = "haskell-nix/nixpkgs-unstable";
    hackage = {
      url = "github:input-output-hk/hackage.nix";
      flake = false;
    };
    stackage = {
      url = "github:input-output-hk/stackage.nix";
      flake = false;
    };
    serokell-nix = {
      url = "github:serokell/serokell.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, flake-utils, serokell-nix, haskell-nix, hackage, stackage }:
    flake-utils.lib.eachSystem [ "x86_64-linux" ] (system:
      let
        pkgs = nixpkgs.legacyPackages.${system}.extend haskell-nix.overlay;

        flake =
          serokell-nix.lib.haskell.makeFlake pkgs.haskell-nix pkgs.haskell-nix.stackProject {
            src = ./.;
            ghcVersions = [];
            modules = [ serokell-nix.lib.haskell.ciBuildOptions ];
          };
      in flake // {
          checks.reuse = pkgs.runCommand "reuse-lint" {} ''
            ${pkgs.reuse}/bin/reuse --root "${./.}" lint > "$out"
          '';

          defaultPackage = flake.packages."kir-elagin-me:exe:site";
          defaultApp = flake.apps."kir-elagin-me:exe:site";

          apps = flake.apps // {
            firebase = {
              type = "app";
              program = "${pkgs.lib.getBin pkgs.nodePackages.firebase-tools}/bin/firebase";
            };
          };
        }
    );
}
