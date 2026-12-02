{ inputs, ... }:
{
  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    extraSpecialArgs = { inherit inputs; };
    users.almagest = {
      imports = [ ../../home.nix ];
      stylix.enableReleaseChecks = false;
    };
    backupFileExtension = "backup";
  };
}
