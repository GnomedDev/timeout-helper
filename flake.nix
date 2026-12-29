{
  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixos-unstable-small/nixexprs.tar.zst";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs =
    {
      nixpkgs,
      flake-utils,
      ...
    }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        lib = pkgs.lib;
        pkgs = import nixpkgs {
          inherit system;
        };

        pkgDesc = (lib.importTOML ./Cargo.toml).package;
        timeoutHelperPkg = pkgs.rustPlatform.buildRustPackage {
          pname = pkgDesc.name;
          version = pkgDesc.version;
          meta.mainProgram = pkgDesc.name;

          src = lib.sources.cleanSource ./.;
          cargoLock = {
            lockFile = ./Cargo.lock;
            outputHashes = {
              "serenity-0.12.5" = "sha256-/XA2y1QsqzLZM4vpCvJWUxPieAsDu6PdSBb7GjdUpiU=";
              "poise-0.7.1" = "sha256-D65/2gBUShk7DhRDKz5UrQ7HqAIMIXiMVhQtjmTfIro=";
            };
          };

          buildInputs = with pkgs; [
            aws-lc
            zstd
          ];
          nativeBuildInputs = with pkgs; [
            makeWrapper
            pkg-config
          ];
        };
      in
      {
        packages.default = timeoutHelperPkg;
        devShell = pkgs.mkShell {
          inputsFrom = [ timeoutHelperPkg ];
          buildInputs = (
            with pkgs;
            [
              rustfmt
              clippy
            ]
          );

          RUST_SRC_PATH = pkgs.rustPlatform.rustLibSrc;
        };
      }
    );
}
