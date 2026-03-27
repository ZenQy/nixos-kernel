{
  description = "ZenQy's nixos configuration";

  inputs.nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

  outputs =
    { self, nixpkgs }:

    let
      system = "x86_64-linux";

      pkgs = import nixpkgs {
        localSystem = system;
        crossSystem.system = "aarch64-linux";
      };

    in
    {

      packages.${system}.default = pkgs.callPackage ./default.nix { };

      devShells.${system} = {
        kernel = self.packages.${system}.default;
        fhs =
          let
            pkgs = import nixpkgs {
              inherit system;
            };
          in
          (pkgs.buildFHSEnv {
            name = "kernel-build-env";
            targetPkgs =
              pkgs: with pkgs; [
                pkg-config
                ncurses.dev
                gcc
                flex
                bison
              ];
            runScript = pkgs.writeScript "init.sh" ''
              # set the cross-compilation environment variables.
              export ARCH=arm64
              export PKG_CONFIG_PATH="${pkgs.ncurses.dev}/lib/pkgconfig:"
              exec bash
            '';
          }).env;
      };
    };
}
