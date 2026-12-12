# SPDX-FileCopyrightText: 2026 Kirill Elagin <https://kir.elagin.me/>
#
# SPDX-License-Identifier: CC0-1.0

{
  description = "Kirill Elagin’s personal website";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs";
  inputs.systems.url = "github:nix-systems/default";

  outputs = { self, nixpkgs, systems }:
    let
      inherit (nixpkgs) lib;
      forEachDefaultSystem = lib.genAttrs (import systems);
    in {
      packages = forEachDefaultSystem (system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          src = lib.fileset.toSource {
            root = ./.;
            fileset = lib.fileset.unions [ ./kir-elagin-me.cabal ./code ];
          };
          generator = pkgs.haskellPackages.mkDerivation {
            pname = "kir-elagin-me";
            version = "0.3.0.0";
            inherit src;
            isLibrary = false;
            isExecutable = true;
            executableHaskellDepends = with pkgs.haskellPackages; [
              aeson base bytestring filepath hakyll mtl optparse-applicative text yaml
            ];
            license = lib.licenses.cc0;
            mainProgram = "site";
          };
          buildSite = { flags ? "", output }: pkgs.runCommand "kir-elagin-me" {
            nativeBuildInputs = [ generator ];
          } ''
            export LANG=C.UTF-8
            ln -s ${./pages} pages
            site ${flags} build
            site ${flags} check --internal-links
            mv ${output} "$out"
          '';
          preview = buildSite { output = "_preview"; };
        in {
          inherit generator preview;
          default = preview;
          production = buildSite { flags = "--production"; output = "_site"; };
        });

      apps = forEachDefaultSystem (system: {
        default = {
          type = "app";
          meta.description = "Run the Hakyll site generator";
          program = "${self.packages.${system}.generator}/bin/site";
        };
      });

      devShells = forEachDefaultSystem (system:
        let pkgs = nixpkgs.legacyPackages.${system};
        in {
          default = pkgs.haskellPackages.shellFor {
            packages = _: [ self.packages.${system}.generator ];
            nativeBuildInputs = [ pkgs.cabal-install ];
          };
        });

      checks = forEachDefaultSystem (system:
        let pkgs = nixpkgs.legacyPackages.${system};
        in {
          inherit (self.packages.${system}) preview production;
          reuse = pkgs.runCommand "reuse-lint" { } ''
            ${pkgs.reuse}/bin/reuse --root ${./.} lint > "$out"
          '';
        });
    };
}
