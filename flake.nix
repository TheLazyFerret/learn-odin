{
  description = "The odin programming language development shell flake.";

  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixpkgs-unstable/nixexprs.tar.zst";
  };

  outputs = {nixpkgs, ...}: let
    system = "x86_64-linux";
    pkgs = nixpkgs.legacyPackages.${system};
  in {
    devShells.${system}.default = pkgs.mkShell.override {
      stdenv = pkgs.clangStdenv;
    } {
      name = "odin";

      packages = with pkgs; [
        # Odin language stuff.
        odin
        lldb
        git
        valgrind

        # Nix tools.
        nixd
        nil
      ];
      
    };
  };
}
