{
  description = "Neovim configuration with plugins and LSP setup";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    (flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
        
        # Import the neovim configuration
        neovimConfig = import ./default.nix { 
          config = {}; 
          inherit pkgs; 
          lib = pkgs.lib;
        };
      in
      {
        # Package output - configured neovim
        packages.default = pkgs.neovim.override {
          configure = neovimConfig.programs.neovim;
        };

        # Alternative package name
        packages.neovim = self.packages.${system}.default;

        # Development shell with neovim
        devShells.default = pkgs.mkShell {
          buildInputs = [ self.packages.${system}.default ];
        };

      })) // {
        # Home Manager module output (not system-specific)
        homeManagerModules.default = ./default.nix;

        # NixOS module output (not system-specific)
        nixosModules.default = ./default.nix;
      };
}
