{
  config,
  pkgs,
  inputs,
  gila,
  ...
}:
let
  pkgsUnstable = import inputs.nixpkgs-unstable {
    inherit (pkgs.stdenv.hostPlatform) system;
    inherit (config.nixpkgs) config;
  };
in
{
  imports = [
    ./../../modules/nixos/kde-config.nix
  ];

  nixosModules = {
    kdeConfig.enable = true;
  };

  nixpkgs.config.allowUnfree = true;

  nix = {
    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 7d";
    };
    settings = {
      auto-optimise-store = true;
      experimental-features = [
        "nix-command"
        "flakes"
      ];
    };
  };

  boot = {
    # This is to fix frequent Bluetooth audio dropouts.
    extraModprobeConfig = ''
      # Keep Bluetooth coexistence disabled for better BT audio stability
      options iwlwifi bt_coex_active=0

      # Enable software crypto (helps BT coexistence sometimes)
      options iwlwifi swcrypto=1

      # Disable power saving on Wi-Fi module to reduce radio state changes that might disrupt BT
      options iwlwifi power_save=0

      # Disable Unscheduled Automatic Power Save Delivery (U-APSD) to improve BT audio stability
      options iwlwifi uapsd_disable=1

      # Disable D0i3 power state to avoid problematic power transitions
      options iwlwifi d0i3_disable=1

      # Set power scheme for performance (iwlmvm)
      options iwlmvm power_scheme=1
    '';
    # Bootloader.
    loader = {
      systemd-boot.enable = true;
      efi.canTouchEfiVariables = true;
    };

    kernelPackages = pkgs.linuxPackages_latest;
  };

  documentation = {
    enable = true;
    man = {
      enable = true;
    };
  };

  system = {
    stateVersion = "26.11";
  };

  hardware = {
    # Enable bluetooth
    bluetooth = {
      enable = true;
      powerOnBoot = true;
      settings = {
        General = {
          Experimental = true;
          FastConnectable = true;
        };
        Policy = {
          AutoEnable = true;
        };
      };
    };

    # OpenGL
    graphics.enable = true;
    # Most wayland compositors need this
    nvidia.modesetting.enable = true;
  };

  networking = {
    firewall = {
      # Open ports in the firewall.
      allowedTCPPorts = [ ];
      allowedUDPPorts = [ ];
      allowedTCPPortRanges = [
        {
          from = 1714;
          to = 1764;
        }
      ];
      allowedUDPPortRanges = [
        {
          from = 1714;
          to = 1764;
        }
      ];
    };

    hostName = baseNameOf (toString ./.); # Defines the hostname based off of the name of the parent directory

    networkmanager.enable = true; # Enable networking
  };

  services = {
    blueman.enable = true;

    # Enable tlp for laptop power management
    tlp = {
      enable = true;
      settings = {
        #   CPU_SCALING_GOVERNOR_ON_AC = "performance";
        CPU_SCALING_GOVERNOR_ON_BAT = "powersave";
        #
        # CPU_ENERGY_PERF_POLICY_ON_AC = "performance";
        CPU_ENERGY_PERF_POLICY_ON_BAT = "powersave";

        CPU_MIN_PERF_ON_AC = 0;
        CPU_MAX_PERF_ON_AC = 100;
        CPU_MIN_PERF_ON_BAT = 0;
        CPU_MAX_PERF_ON_BAT = 80;

        # Optional helps save long term battery health
        START_CHARGE_THRESH_BAT0 = 80; # and below it starts to charge
        STOP_CHARGE_THRESH_BAT0 = 90; # and above it stops charging
      };
    };

    pipewire = {
      enable = true;
      audio.enable = true;
      pulse.enable = true;
      socketActivation = true;
      wireplumber.enable = true;
    };

    # Enable CUPS to print documents.
    printing.enable = true;

    # File system management
    gvfs.enable = true;
    udisks2.enable = true;
  };

  # Enable system power management
  powerManagement.enable = true;

  # Set your time zone.
  time.timeZone = "America/Chicago";

  # Select internationalisation properties.
  i18n = {
    defaultLocale = "en_DK.UTF-8";
    extraLocaleSettings = {
      LC_ADDRESS = "en_DK.UTF-8";
      LC_IDENTIFICATION = "en_DK.UTF-8";
      LC_MEASUREMENT = "en_DK.UTF-8";
      LC_MONETARY = "en_DK.UTF-8";
      LC_NAME = "en_DK.UTF-8";
      LC_NUMERIC = "en_DK.UTF-8";
      LC_PAPER = "en_DK.UTF-8";
      LC_TELEPHONE = "en_DK.UTF-8";
      LC_TIME = "en_DK.UTF-8";
    };
  };

  # Enable sound with pipewire.
  security.rtkit.enable = true;

  # Fonts
  fonts.packages = with pkgs; [ nerd-fonts.roboto-mono ];

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users."${gila.username}" = {
    description = "Gila";
    extraGroups = [
      "audio"
      "cdrom"
      "dialout"
      "jackaudio"
      "networkmanager"
      "plugdev"
      "video"
      "wheel"
    ];
    isNormalUser = true;
    initialPassword = "drowssap"; # It's 'password' spelled backwards
    shell = pkgs.zsh;
  };

  programs = {
    kdeconnect.enable = true;
    steam.enable = true;
    zsh.enable = true;
  };

  xdg.portal = {
    enable = true;
    extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
  };

  environment = {
    systemPackages =
      let
        dmenu = pkgs.writeShellScriptBin "dmenu" ''
          exec ${pkgs.rofi}/bin/rofi -dmenu -- "$@"
        '';

        gnome-disks-exfatprogs = (
          pkgs.gnome-disk-utility.overrideAttrs (prev: {
            buildInputs = prev.buildInputs ++ (with pkgs; [ exfatprogs ]);
          })
        );

        nvim = inputs.nvim.packages.${pkgs.hostPlatform.system}.default;
      in
      [
        dmenu
        gnome-disks-exfatprogs
        nvim
      ]
      ++ (with pkgs; [
        firefox
        git # The distributed VCS
        kitty # Terminal Emulator
        lazygit # TUI for `git`
        prismlauncher
      ])
      ++ (with pkgsUnstable; [
        discord-development
      ]);

    variables = {
      SUDO_EDITOR = "nvim";
      EDITOR = "nvim";
      VISUAL = "nvim";
      SYSTEMD_EDITOR = "nvim";
      TERM = "kitty";
      TERMINAL = "kitty.desktop";
      PKG_CONFIG_PATH = "${pkgs.openssl.dev}/lib/pkgconfig";
    };
  };
}
