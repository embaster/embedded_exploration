# 1. Create a new directory for your embedded project.
# 2. Place this file in that directory.
# 3. Run `nix develop` to enter the environment.

{
  description = "A development environment for Embedded ARMv7-M";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = import nixpkgs {
          inherit system;
        };
      in
      {
        devShells.default = pkgs.mkShell {
          name = "embedded-shell";
          # The build inputs are all the tools needed for compilation and debugging.
          packages = with pkgs; [
            # ARM toolchain for cross-compilation
            gcc-arm-embedded
            cmake
            gnumake
            git
            openocd
            hexedit
          ];

          # This hook runs when you enter the shell.
          shellHook = ''
            # Only modify PS1 if we haven't already
            if [[ "$PS1" != *"embedded-dev"* ]]; then
              export PS1="(embedded-dev) $PS1"
            fi
          '';
        };
      }
    );
}


