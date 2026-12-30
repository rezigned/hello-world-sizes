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
      name = "v";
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
          pkgs = multiverse.multiverse.${system}.tip;
        in
        {
          ${name} = pkgs.stdenv.mkDerivation rec {
            pname = "hello-${name}";
            version = "1.0";
            src =
              with pkgs.lib.fileset;
              toSource {
                root = ../.;
                fileset = union ./. ../check.sh;
              };
            sourceRoot = "${src.name}/${name}";
            nativeBuildInputs = [
              pkgs.vlang
              pkgs.glibc.static
            ];
            doCheck = true;
            buildPhase = ''
              export VCACHE=$(mktemp -d)/cache
              mkdir -p $VCACHE

              # Compile
              ${pkgs.vlang}/bin/v -prod -cflags "-static" -o hello main.v
            '';
            checkPhase = "../check.sh";
            installPhase = ''
              mkdir -p $out/bin
              mv hello $out/bin/hello-${name}
              v version > $out/bin/hello-${name}.version
            '';
          };
        }
      );
    };
}
