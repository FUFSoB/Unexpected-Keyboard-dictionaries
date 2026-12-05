{
  description = "Dictionaries for Unexpected Keyboard";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" "x86_64-darwin" "aarch64-darwin" ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems
        (system: f nixpkgs.legacyPackages.${system});
    in {
      # Tools for build.sh and custom/build.sh.
      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShell {
          packages = with pkgs; [
            ocaml
            dune_3
            ocamlPackages.findlib
            ocamlPackages.cmdliner
            ocamlPackages.menhir
            ocamlPackages.astring
            ocamlPackages.bytesrw
            ocamlPackages.jsont
            ocamlPackages.re
            python3
            hunspell # unmunch
            curl
          ];
          HUNSPELL_RU = "${pkgs.hunspellDicts.ru_RU}/share/hunspell/ru_RU";
        };
      });
    };
}
