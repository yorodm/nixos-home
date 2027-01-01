# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{
  config,
  lib,
  pkgs,
  ...
}:

{
  imports = [
    # Include the results of the hardware scan.
    ./hardware-configuration.nix
    ./services.nix
  ];

  # Use the systemd-boot EFI boot loader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.hostName = "machine-spirit"; # Define your hostname.
  # Pick only one of the below networking options.
  networking.wireless.enable = false; # Enables wireless support via wpa_supplicant.
  # networking.networkmanager.enable = true;  # Easiest to use and most distros use this by default.
  networking = {
    # enableB43Firmware = true;
    nameservers = [
      "127.0.0.1"
      "::1"
    ];
    firewall.allowedTCPPorts = [
      22
      6443 # k3s
      30932 # k3s headlamp
      4433 #  hister
      8443 # incus esto lleva correr sudo incus config set core.https_address=192.168.1.170:8443
      # sudo incus config trust add shiralad
      # en macos con el incus de homebrew incus remote add machine-spirit <TOKEN>

    ];
    firewall.enable = true;
    firewall.trustedInterfaces = [
      "tailscale0"
      "incusbr0" # DHCP/DNS and forwarded traffic from Incus instances
    ];
    networkmanager = {
      insertNameservers = [
        "127.0.0.1"
        "::1"
      ];
      enable = true;
      dns = "none";
      wifi.backend = "iwd";
    };
  };

  # Enable virtualization
  virtualisation.incus.enable = true;
  networking.nftables.enable = true; # required by the Incus module
  virtualisation.incus.preseed = {
    config."core.https_address" = "192.168.1.170:8443";
    networks = [
      {
        # Incus-managed bridge: incus runs dnsmasq on it and hands out DHCP
        # leases to instances in 10.0.100.0/24, NATing them out via br0.
        name = "incusbr0";
        type = "bridge";
        config = {
          "ipv4.address" = "10.0.100.1/24";
          "ipv4.nat" = "true";
          "ipv6.address" = "none";
        };
      }
    ];

    profiles = [
      {
        devices = {
          eth0 = {
            name = "eth0";
            network = "incusbr0";
            type = "nic";
          };

          root = {
            path = "/";
            pool = "default";
            size = "35GiB";
            type = "disk";
          };
        };

        name = "default";
      }
    ];

    storage_pools = [
      {
        config = {
          source = "/var/lib/incus/storage-pools/default";
        };
        driver = "dir";
        name = "default";
      }
    ];
  };

  systemd.services.NetworkManager-wait-online.enable = false;
  services.mbpfan = {
    enable = true;
    verbose = true;
    aggressive = true;
  };
  # Set your time zone.
  time.timeZone = "Europe/Sofia";

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";
  console = {
    font = "Lat2-Terminus16";
    useXkbConfig = true; # use xkb.options in tty.
  };

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.jadex = {
    isNormalUser = true;
    extraGroups = [
      "wheel"
      "networkmanager"
      "video"
      "kvm"
      "audio"
      "root"
      "docker"
      "incus-admin"
    ]; # Enable ‘sudo’ for the user.
  };

  # programs.firefox.enable = true;

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
    vim # Do not forget to add an editor to edit configuration.nix! The Nano editor is also installed by default.
    xf86-video-amdgpu
    wireguard-tools
    wget
    git
    mbpfan
  ];

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  programs.gnupg.agent = {
    enable = true;
    enableSSHSupport = true;
  };

  # List services that you want to enable:

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # Copy the NixOS configuration file and link it from the resulting system
  # (/run/current-system/configuration.nix). This is useful in case you
  # accidentally delete configuration.nix.
  # system.copySystemConfiguration = true;

  # This option defines the first version of NixOS you have installed on this particular machine,
  # and is used to maintain compatibility with application data (e.g. databases) created on older NixOS versions.
  #
  # Most users should NEVER change this value after the initial install, for any reason,
  # even if you've upgraded your system to a new NixOS release.
  #
  # This value does NOT affect the Nixpkgs version your packages and OS are pulled from,
  # so changing it will NOT upgrade your system - see https://nixos.org/manual/nixos/stable/#sec-upgrading for how
  # to actually do that.
  #
  # This value being lower than the current NixOS release does NOT mean your system is
  # out of date, out of support, or vulnerable.
  #
  # Do NOT change this value unless you have manually inspected all the changes it would make to your configuration,
  # and migrated your data accordingly.
  #
  # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
  system.stateVersion = "24.11"; # Did you read the comment?

}
