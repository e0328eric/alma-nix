{
  config,
  lib,
  pkgs,
  ...
}:
let
  inputs = import ./.tack;
  nix_vars = import ./variables.nix;
  mainWm = nix_vars.mainWm or "niri";
  system = "x86_64-linux";
  isInstall = builtins.getEnv "ALMA_INSTALL" == "1";

  nixosHardwareModule = nix_vars.nixosHardwareModule or "lenovo-legion-16irx9h";
  nixosHardwareModules =
    if nixosHardwareModule == null || nixosHardwareModule == "" then
      [ ]
    else if builtins.hasAttr nixosHardwareModule inputs.nixos-hardware.nixosModules then
      [ inputs.nixos-hardware.nixosModules.${nixosHardwareModule} ]
    else
      throw "Unknown nixos-hardware module '${nixosHardwareModule}'. Check variables.nix.";
in
{
  imports = [
    ./hardware-configuration.nix
    inputs.stylix.nixosModules.stylix
    inputs.aagl.nixosModules.default
    inputs.mangowm.nixosModules.mango
    inputs.honkai-railway-grub-theme.nixosModules.${system}.default
    ./nix/root/overlays.nix
    #./nix/root/boot.nix
    ./nix/root/boot-honkai.nix
    ./nix/root/languages.nix
    ./nix/root/graphics.nix
    ./nix/root/fan.nix
    ./nix/root/fonts.nix
    ./nix/root/users.nix
    ./nix/root/bluetooth.nix
    ./nix/root/stylix.nix
    ./nix/root/services.nix
    ./nix/root/input.nix
    ./nix/root/python.nix
    ./nix/root/packages.nix
    ./nix/root/game.nix
    ./nix/root/gnome-keyring.nix
    ./nix/root/passkeys.nix
    ./nix/root/fhs
  ]
  ++ nixosHardwareModules
  ++ lib.optionals (!isInstall) [
    inputs.home-manager.nixosModules.home-manager
    ./nix/root/home-manager.nix
  ];

  # Make tack inputs available to every NixOS module as the `inputs` argument.
  _module.args.inputs = inputs;

  # set permitions for /game directory
  systemd.tmpfiles.rules = [
    "d /game 0755 almagest users -"
  ];

  nix.settings = {
    builders-use-substitutes = true;
  };

  networking.hostName = "almanixos";
  networking.networkmanager.enable = true;
  networking.networkmanager.wifi.powersave = false;

  time.timeZone = "Asia/Seoul";

  # Enable RealtimeKit to allow PipeWire to acquire realtime priority
  security.rtkit.enable = true;

  programs.hyprland = lib.mkIf (mainWm == "hyprland") {
    enable = true;
    xwayland.enable = true;
    #package = inputs.hyprland.packages.${pkgs.system}.hyprland;
    #portalPackage = inputs.hyprland.packages.${pkgs.system}.xdg-desktop-portal-hyprland;
  };
  programs.niri = lib.mkIf (mainWm == "niri") {
    enable = true;
  };
  programs.mango = lib.mkIf (mainWm == "mango") {
    enable = true;
  };

  systemd.services."home-manager-almagest" = {
    wants = [ "network-online.target" ];
    after = [ "network-online.target" ];
  };
  services.upower.enable = true;

  # dconf
  programs.dconf.enable = true;

  # Tack's resolver uses Nix's fetchTree support.
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  # enable to download vivaldi
  nixpkgs.config.allowUnfree = true;
  # gtk2 is marked broken (EOL); still needed by lutris' FHS env and the
  # matlab/mathematica FHS envs. Must be gone before NixOS 27.05.
  # Silenced (was "warn"); revisit when nixpkgs actually drops gtk2.
  nixpkgs.config.problems.handlers."gtk+".broken = "ignore";

  # aagl has no release-27.05 branch yet; release-26.11 is its latest.
  aagl.enableNixpkgsReleaseBranchCheck = false;

  # Open ports in the firewall.
  networking.firewall.enable = true;
  networking.firewall.allowedTCPPorts = [
    5000
    5001
  ];
  networking.firewall.allowedUDPPorts = [
    5000
    5001
  ];

  # open ports for kdeconnect
  networking.firewall.allowedTCPPortRanges = [
    {
      from = 1714;
      to = 1764;
    }
  ];
  networking.firewall.allowedUDPPortRanges = [
    {
      from = 1714;
      to = 1764;
    }
  ];

  # enable to run AppImage
  programs.appimage = {
    enable = true;
    binfmt = true;
  };

  # set gtk theme to null to supress evaluation warning
  #gtk.gtk4.theme = null;

  system.stateVersion = "25.11"; # Did you read the comment?
}
