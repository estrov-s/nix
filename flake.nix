{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    valhalla-dots = {
        url = "github:happyzxzxz/valhallaDots";
        flake = false;  
    };
    omen-space = {
      url = "github:omenspace/omen-space";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, home-manager, ... }@inputs:
    let
      system = "x86_64-linux";

      # Every account this flake manages. To add a user: add an entry here
      # and create users/<name>/home.nix (see users/thief/). Hosts extend an
      # account with users.users.<name>.* in their default.nix.
      users = {
        thief = {
          description = "Thief";
          extraGroups = [ "networkmanager" "wheel" ];
        };
        user_97 = {
          description = "Test User";
          extraGroups = [ "networkmanager" "wheel" ];
        };
      };

      # Primary user and the checkout path on their machines; both are read
      # back by scripts/push-x201.sh from the `lib` output below.
      username = "thief";
      flakeDir = "/home/${username}/nixos";
      # Same unfree policy as nixpkgs.config in modules/common.nix.
      pkgs = import nixpkgs { inherit system; config.allowUnfree = true; };
      
      mkHost = hostname: nixpkgs.lib.nixosSystem {
        inherit system;
        specialArgs = { inherit hostname inputs users; };
        modules = [
          ./modules/common.nix
          inputs.sops-nix.nixosModules.sops
          ./hosts/${hostname}
          home-manager.nixosModules.home-manager
          {
            networking.hostName = hostname;
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.backupFileExtension = "bak";
            home-manager.extraSpecialArgs = { inherit hostname; };
            home-manager.users = nixpkgs.lib.mapAttrs
              (name: _: import ./users/${name}/home.nix)
              users;
          }
        ];
      };
    in {
      # Read by scripts/push-x201.sh
      lib = { inherit username flakeDir; };

      nixosConfigurations =
        nixpkgs.lib.mapAttrs (name: _: mkHost name)
          (nixpkgs.lib.filterAttrs (_: type: type == "directory")
            (builtins.readDir ./hosts));
    } // import ./packages/sunbird.nix {inherit pkgs;};
}
