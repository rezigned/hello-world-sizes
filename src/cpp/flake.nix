{
  inputs = {
    multiverse.url = "github:fzakaria/nixpkgs-multiverse";
    systems.url = "github:nix-systems/default";
  };

  outputs =
    {
      self,
      multiverse,
      systems,
    }:
    let
      name = "cpp";
      eachSystem =
        f:
        builtins.listToAttrs (
          map (system: {
            name = system;
            value = f system;
          }) (import systems)
        );
    in
    {
      packages = eachSystem (
        system:
        let
          arch = builtins.elemAt (builtins.split "-" system) 0;
          pkgs = multiverse.multiverse.${system}.tip;
          pkg =
            libc: attrs:
            pkgs.stdenv.mkDerivation (
              rec {
                pname = "hello-${name}-${libc}";
                version = "1.0";
                src =
                  with pkgs.lib.fileset;
                  toSource {
                    root = ../.;
                    fileset = union ./. ../check.sh;
                  };
                sourceRoot = "${src.name}/${name}";
                nativeBuildInputs = [ ];
                doCheck = true;
                buildPhase = "echo 'Building with musl'; exit 1";
                checkPhase = "../check.sh";
                installPhase = "mkdir -p $out/bin; mv hello $out/bin/hello-${name}-${libc}";
              }
              // attrs
            );
        in
        {
          "${name}-musl" = pkg "musl" {
            nativeBuildInputs = [ pkgs.zig ];
            buildPhase = ''
              export ZIG_GLOBAL_CACHE_DIR="$(mktemp -d)"

              zig c++ -target ${arch}-linux-musl -Os -static -s main.cpp -o hello
            '';
            installPhase = ''
              mkdir -p $out/bin
              mv hello $out/bin/hello-${name}-musl
              zig version > $out/bin/hello-${name}-musl.version
            '';
          };
          "${name}-glibc" = pkg "glibc" {
            nativeBuildInputs = [
              pkgs.gcc
              pkgs.glibc.static
            ];
            buildPhase = ''
              ${pkgs.gcc}/bin/g++ -Os -static -s main.cpp -o hello
            '';
            installPhase = ''
              mkdir -p $out/bin
              mv hello $out/bin/hello-${name}-glibc
              ${pkgs.gcc}/bin/g++ --version | head -n1 > $out/bin/hello-${name}-glibc.version
            '';
          };
        }
      );
    };
}
