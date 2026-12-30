{
  description = "Crystal Hello World";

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
      version = "1.24";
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
          crystal = pkgs.stdenv.mkDerivation {
            pname = "hello-crystal";
            version = version;
            src = ./.;
            nativeBuildInputs = [ pkgs.crystal ];
            buildPhase = ''
              crystal build main.cr -o hello --static
            '';
            installPhase = ''
              mkdir -p $out/bin
              mv hello $out/bin/hello-cr
              crystal --version > $out/bin/hello-cr.version
            '';
          };
        }
      );
    };
}
