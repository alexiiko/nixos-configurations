{
  description = "nixos-hyprland";
  ################################################
  # Inputs
  ################################################
  inputs = {
    # Core
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    # Hyprland pinned to 0.56.2: 0.57 removed the hyprlang (.conf) config this
    # repo is written in. Drop once the config is ported to Lua.
    nixpkgs-hyprland.url = "github:NixOS/nixpkgs/55bfb4d7437bd4e09ab7cba58a43bd68eb310044";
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
      url = "github:aaddrick/claude-desktop-debian/v2.0.13+claude1.8555.2";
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
