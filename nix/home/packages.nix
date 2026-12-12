# packages installed only on almagest user using home-manager

{
  inputs,
  lib,
  pkgs,
  ...
}:
let
  synologyDriveClient = pkgs.callPackage ./synology-drive.nix { };
  inherit (import ./codex.nix { inherit inputs lib pkgs; }) codexCli codexDesktop;
  comfyui = pkgs.callPackage ./comfyui.nix { };
in
{
  home.packages = with pkgs; [
    #aegisub
    android-file-transfer
    brave
    brightnessctl
    (btop.override { cudaSupport = true; })
    cdecl
    cloc
    claude-code
    codexCli
    codexDesktop
    discord
    dunst
    eza
    fastfetch
    ffmpeg
    fzf
    gdb
    herdr
    iconv
    imagemagick
    kdePackages.kdeconnect-kde
    lazygit
    lenovo-legion
    man-pages
    mimeo
    nerd-fonts.departure-mono
    nerd-fonts.d2coding
    nerd-fonts.jetbrains-mono
    nixfmt
    nix-search-tv
    nixpkgs-fmt
    nodejs
    obs-studio
    oh-my-posh
    pamixer
    pavucontrol
    qutebrowser
    sane-airscan # driverless scan
    simple-scan
    signal-desktop
    slurp
    starship
    streamlink
    swayimg
    synologyDriveClient
    tack
    texliveFull
    thunderbird-latest
    tree-sitter
    typst
    unzip
    upx
    vicinae
    vlc
    wlroots
    yt-dlp
    zathura
    zathuraPkgs.zathura_djvu
    zathuraPkgs.zathura_pdf_mupdf
    zenity
    zip
    (pkgs.writeShellScriptBin "ns" (builtins.readFile "${pkgs.nix-search-tv.src}/nixpkgs.sh"))
    python313Packages.black
  ];
}
