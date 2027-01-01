{ pkgs, ... }:

with pkgs;
let
  default-python = python3.withPackages (python-packages:
    with python-packages; [
      pip
      black
      flake8
      setuptools
      wheel
      twine
      flake8
      virtualenv
    ]);
in {
  nixpkgs.config.allowUnfree = true;
  home.packages = with pkgs; [
    # UI
#    (pkgs.nerdfonts.override { fonts = [ "FiraCode" "DroidSansMono" ]; })
    nerd-fonts.fira-code
    nerd-fonts.droid-sans-mono
    cascadia-code
    font-awesome
    arandr
    telegram-desktop
    brightnessctl
    xsct
    xhost
    transmission_4-gtk
    brave
    gcc
    gdb
    gnumake
    pulseaudio
    tor-browser
    # Special
    lm_sensors
    cachix
    # TERMINAL
    btop
    zigfetch
    zip
    unrar
    unzip
    tree
    gnupg
    aria2
    imagemagick
    # DEVELOPMENT
    nixfmt
    default-python
    bat
    fd
    yazi
    devpod
    just
    kubernetes-helm
    # DEFAULT
    pavucontrol
    # Fonts
    emacs-all-the-icons-fonts
    clinfo
    kubectl
    nixd
    nil
    wl-clipboard
    imv
  ];

}
