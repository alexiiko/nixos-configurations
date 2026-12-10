{
  description = "nixos-hyprland";
  ################################################
  # Inputs
  ################################################
  inputs = {
    # Core
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    # Home Manager
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Neovim
    nixvim = {
      url = "github:nix-community/nixvim";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Claude Code Updated Every Hour
    claude-code-nix = {
      url = "github:sadjow/claude-code-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Claude Desktop
    claude-desktop = {
      url = "github:aaddrick/claude-desktop-debian/v3.3.23+claude18.57950.1";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Life OS (own app, local repo: only committed changes are built)
    life-os = {
      url = "git+file:///home/alex/Programming/applications/life-dashboard";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };
  ################################################
  # Outputs
  ################################################
  outputs = { nixpkgs, home-manager, ... } @ inputs:
  {
    ################################################
    # Templates
    ################################################
    templates.rust = {
      path = ./templates/rust;
      description = "Rust dev shell with pkg-config and native libs";
    };

    nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
      specialArgs = { inherit inputs; };
      modules = [
        ./configuration.nix
        ./hardware-configuration.nix
        ################################################
        # Custom Overlays
        ################################################
        ({ pkgs, ... }: {
          nixpkgs.overlays = [
            inputs.claude-desktop.overlays.default
          ];
          environment.systemPackages = [ 
            pkgs.claude-desktop-fhs 
          ];
        })
        ################################################
        # Home Manager
        ################################################
        home-manager.nixosModules.home-manager {
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;
          # a stray real file in $HOME is moved aside instead of failing the
          # whole activation (which leaves Hyprland, quickshell etc. unconfigured)
          home-manager.backupFileExtension = "hm-backup";
          home-manager.users.alex = import ./home.nix;
          home-manager.sharedModules = [
            inputs.nixvim.homeModules.nixvim
          ];
          home-manager.extraSpecialArgs = { inherit inputs; };
        }
      ];
    };
  };
}
