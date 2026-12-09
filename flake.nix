{
  description = "Mareno's NixOS machines";

  inputs = {
    # Stable release: keeps working after months untouched. Bump both lines together
    # when a new release comes out (every May and November).
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Community hardware tweaks (Intel graphics, laptop power, SSD trim, ...)
    nixos-hardware.url = "github:NixOS/nixos-hardware";
  };

  outputs = { nixpkgs, home-manager, nixos-hardware, ... }: {
    # Build/switch with: sudo nixos-rebuild switch --flake ~/nixos#yoga
    nixosConfigurations.yoga = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = [
        ./hosts/yoga/configuration.nix

        nixos-hardware.nixosModules.lenovo-thinkpad
        nixos-hardware.nixosModules.common-cpu-intel
        nixos-hardware.nixosModules.common-pc-laptop
        nixos-hardware.nixosModules.common-pc-laptop-ssd

        # Home Manager as a NixOS module: one rebuild does system + home
        home-manager.nixosModules.home-manager
        {
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;
          home-manager.backupFileExtension = "hm-backup";
          home-manager.users.mareno = import ./home/mareno.nix;
        }
      ];
    };
  };
}
