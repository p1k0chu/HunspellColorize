{
  description = "A very basic flake";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
  };

  outputs =
    { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs { inherit system; };
    in
    {
      packages.${system}.default = pkgs.stdenv.mkDerivation (finalAttrs: {
        pname = "huncolor";
        version = "0.1.0";

        src = ./.;

        dontConfigure = true;

        installPhase = ''
          mkdir -p $out/bin
          install huncolor $out/bin
        '';

        postFixup = ''
          # nix doesn't *automatically* understand
          # that this app needs hunspellDicts.en_US
          wrapProgram $out/bin/huncolor \
            --prefix XDG_DATA_DIRS : ${pkgs.hunspellDicts.en_US}/share
        '';

        nativeBuildInputs = with pkgs; [
          pkg-config
          makeWrapper
        ];
        buildInputs = with pkgs; [
          hunspell
        ];
      });

      devShells.${system}.default = pkgs.mkShell {
        packages = with pkgs; [
          hunspell
          hunspellDicts.en_US

          pkg-config
          clang-tools
          intercept-build
          valgrind
        ];
      };
    };
}
