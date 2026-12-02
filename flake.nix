{
  outputs =
    { self }:
    let
      nixpkgs = (import ./.tack).nixpkgs;
    in
    {
      nixosConfigurations.almanixos = nixpkgs.lib.nixosSystem {
        modules = [ ./configuration.nix ];
      };
    };
}
