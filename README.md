<!--
SPDX-FileCopyrightText: 2021 Kirill Elagin <https://kir.elagin.me/>

SPDX-License-Identifier: CC-BY-SA-4.0
-->

This is the source of the [kir.elagin.me](https://kir.elagin.me/) website.

## Usage

Install [Nix] with flakes enabled.

* `nix build` generates a preview in `result/` without Google Analytics and with
  `noindex` on every HTML page. Use `nix build .#production` for the live site.
* `nix run . -- watch` serves the preview and rebuilds it as you edit `pages/`.
* `nix develop` provides GHC, Cabal, and the generator’s dependencies.
  Run `cabal run site -- build` to generate `_preview/` or
  `cabal run site -- --production build` to generate `_site/`.

[Nix]: https://nixos.org/download/


## Colophon

* I generate the static website using [Hakyll][hakyll]
* and host it for free on [Firebase][firebase].
* I used [HTML5 Boilerplate][h5bp] as a starting point.
* The beautiful icons come from [Font Awesome][fa].

[hakyll]: https://jaspervdj.be/hakyll/
[firebase]: https://firebase.google.com
[h5bp]: https://html5boilerplate.com
[fa]: https://fontawesome.io


## Licence

![Creative Commons Attribution-ShareAlike 4.0 International License](https://licensebuttons.net/l/by-sa/4.0/80x15.png)
This work is licensed under a [Creative Commons Attribution-ShareAlike 4.0 International License](https://creativecommons.org/licenses/by-sa/4.0/).

![Creative Commons Zero 1.0](https://licensebuttons.net/p/zero/1.0/80x15.png)
Additionally, to the extent possible under law, I have waived all copyright
and related or neighboring rights to the code.
