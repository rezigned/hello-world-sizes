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
          zig = pkgs.stdenv.mkDerivation {
            pname = "hello-zig";
            version = pkgs.zig.version;
            src = ./.;
            nativeBuildInputs = [ pkgs.zig ];
            buildPhase = ''
              zig build-exe \
                --global-cache-dir $(mktemp -d) \
                -O ReleaseSmall \
                -fstrip \
                -femit-bin=hello \
                main.zig
            '';
            installPhase = ''
              mkdir -p $out/bin
              mv hello $out/bin/hello-zig
              zig version > $out/bin/hello-zig.version
            '';
          };
        }
      );

      #   defaultPackage = self.perSystem."${builtins.currentSystem}";
      #
      #   devShell.default = let
      #     pkgs = multiverse.multiverse.${builtins.currentSystem}.tip;
      #   in
      #   pkgs.mkShell {
      #     name = "zig-dev";
      #     packages = [ pkgs.zig ];
      #   };
    };
}
