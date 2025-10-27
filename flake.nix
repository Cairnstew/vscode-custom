{
  inputs = {
    nix-vscode-extensions.url = "github:nix-community/nix-vscode-extensions";
    flake-utils.url = "github:numtide/flake-utils";
    nixpkgs.follows = "nix-vscode-extensions/nixpkgs";
  };

  outputs = inputs:
    inputs.flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = import inputs.nixpkgs {
          inherit system;
          config.allowUnfree = true;
          overlays = [ inputs.nix-vscode-extensions.overlays.default ];
        };

        inherit (pkgs) vscode-with-extensions vscodium;

        # 🎯 Build a VSCodium with preinstalled extensions
        vscodeCustom = vscode-with-extensions.override {
          vscode = vscodium;
          vscodeExtensions = [
            #pkgs.vscode-marketplace.golang.go
            #pkgs.open-vsx-release.rust-lang.rust-analyzer
            # unfree
            pkgs.vscode-marketplace.ms-python.vscode-pylance
        
          ];
        };
      in {
        packages.default = vscodeCustom;

        # 🧠 Development shells (optional helpers)
        devShells.default = pkgs.mkShell {
          shellHook = ''
            printf "Run VSCodium using:\n"
            printf "  nix run .#    # Launches custom VSCodium\n"
          '';
        };

        devShells.vscodium = pkgs.mkShell {
          buildInputs = [ vscodeCustom ];
          shellHook = ''
            echo "Available VSCodium extensions:"
            codium --list-extensions
          '';
        };

        # 🚀 Explicit app definition
        apps.default = {
          type = "app";
          program = "${vscodeCustom}/bin/codium";
        };
      });
}
