{ ghc }:

with (import <nixpkgs> { });

haskell.lib.buildStackProject {
  name = "kir-elagin-me";
  src = null;

  inherit ghc;
  nativeBuildInputs = lib.optionals stdenv.isDarwin
    (with darwin.apple_sdk.frameworks; [ Cocoa CoreServices ]);
  buildInputs = [ zlib ];
}
