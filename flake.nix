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
    ytm-rs = {
      url = "github:grapedjuice/ytm-rs";
      flake = false;
    };
    omen-space = {
      url = "github:omenspace/omen-space";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nur = {
       url = "github:nix-community/NUR";
       inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, home-manager, ... }@inputs:
    let
      system = "x86_64-linux";
      username = "thief";
      # Where this repo is checked out; linked dotfiles point here.
      flakeDir = "/home/${username}/nixos";
      pkgs = import nixpkgs { inherit system; };
      
      mkHost = hostname: nixpkgs.lib.nixosSystem {
        inherit system;
        specialArgs = { inherit hostname inputs username; };
        modules = [
          ./modules/common.nix
          ./hosts/${hostname}
          home-manager.nixosModules.home-manager
          {
            networking.hostName = hostname;
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.backupFileExtension = "bak";
            home-manager.extraSpecialArgs = { inherit hostname flakeDir; };
            home-manager.users.${username} = import ./hosts/${hostname}/home.nix;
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
