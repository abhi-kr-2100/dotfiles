{ inputs, lib, pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
    inputs.preservation.nixosModules.preservation
  ];

  fileSystems."/" = lib.mkForce {
    device = "none";
    fsType = "tmpfs";
    options = [ "defaults" "mode=755" "size=25%" ];
  };

  fileSystems."/persist" = {
    device = "/dev/disk/by-uuid/f312d856-d9de-4eb3-979b-7c22b9972034";
    fsType = "ext4";
    neededForBoot = true;
  };

  fileSystems."/nix" = {
    device = "/persist/nix";
    fsType = "none";
    options = [ "bind" ];
    neededForBoot = true;
    depends = [ "/persist" ];
  };

  preservation = {
    enable = true;
    preserveAt."/persist" = {
      commonMountOptions = [
        "x-gvfs-hide"
      ];
      directories = [
        { directory = "/var/lib/nixos"; inInitrd = true; user = "root"; group = "root"; mode = "0755"; }
        { directory = "/etc/NetworkManager/system-connections"; user = "root"; group = "root"; mode = "0700"; }
      ];
      files = [
        { file = "/etc/machine-id"; inInitrd = true; }
      ];
      users.abhi = {
        commonMountOptions = [
          "x-gvfs-trash"
        ];
        directories = [
          { directory = ".config/google-chrome/Default"; mode = "0700"; }
          { directory = ".dotfiles"; mode = "0755"; }
          { directory = ".local/share/Anki2/User 1"; mode = "0700"; }
          { directory = ".local/share/keyrings"; mode = "0700"; }
          { directory = "Desktop"; mode = "0755"; }
          { directory = "Documents"; mode = "0755"; }
          { directory = "Downloads"; mode = "0755"; }
          { directory = "Music"; mode = "0755"; }
          { directory = "Pictures"; mode = "0755"; }
          { directory = "Projects"; mode = "0755"; }
          { directory = "Videos"; mode = "0755"; }
        ];
      };
    };
  };

  systemd.suppressedSystemUnits = [ "systemd-machine-id-commit.service" ];

  services.journald.settings.Journal = {
    Storage = "volatile";
    RuntimeMaxUse = "100M";
  };
  systemd.coredump.settings.Coredump.MaxUse = "100M";

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.hostName = "box";
  networking.networkmanager.enable = true;

  time.timeZone = "Asia/Kolkata";
  i18n.defaultLocale = "en_IN";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_IN";
    LC_IDENTIFICATION = "en_IN";
    LC_MEASUREMENT = "en_IN";
    LC_MONETARY = "en_US.UTF-8";
    LC_NAME = "en_IN";
    LC_NUMERIC = "en_US.UTF-8";
    LC_PAPER = "en_IN";
    LC_TELEPHONE = "en_IN";
    LC_TIME = "en_DK.UTF-8";
  };

  services.xserver.enable = true;
  services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true;
  services.xserver.xkb = {
    options = "compose:rctrl";
    layout = "us";
    variant = "";
  };

  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  environment.shells = [ pkgs.nushell ];

  system.stateVersion = "25.11";

  ###################################################################

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    extraPackages = with pkgs; [
      intel-media-driver
    ];
  };

  systemd.services."systemd-backlight@backlight:intel_backlight" = {
    overrideStrategy = "asDropin";
    restartIfChanged = false;
    serviceConfig = {
      ExecStart = [
        ""
        (pkgs.writeShellScript "set-max-backlight" ''
          ${pkgs.coreutils}/bin/cat /sys/class/backlight/intel_backlight/max_brightness > /sys/class/backlight/intel_backlight/brightness
        '')
      ];
      ExecStop = [ "" ];
      StateDirectory = [ "" ];
    };
  };

  boot.kernel.sysctl = {
    "fs.inotify.max_user_watches" = 10485760;
  };

  users.mutableUsers = false;
  users.users.abhi = {
    isNormalUser = true;
    description = "Abhishek Kumar";
    hashedPasswordFile = "/persist/passwords/abhi";
    shell = pkgs.nushell;
    extraGroups = [
      "docker"
      "kvm"
      "networkmanager"
      "wheel"
    ];
  };

  nixpkgs.config.allowUnfree = true;

  # Workaround for nixpkgs anki 26.11 omitting meteorjson from UV_FIND_LINKS
  # after python3Packages.orjson became a shim depending on meteorjson.
  nixpkgs.overlays = [
    (final: prev: {
      anki = prev.anki.overrideAttrs (old: {
        env = old.env // {
          UV_FIND_LINKS = final.runCommand "uv-wheels-with-meteorjson" { } ''
            mkdir -p $out
            ln -s ${old.env.UV_FIND_LINKS}/* $out/
            ln -s ${prev.anki.python.pkgs.meteorjson.dist}/*.whl $out/
          '';
        };
      });
    })
  ];

  networking.nftables.enable = true;

  programs.dconf.enable = true;

  programs.chromium = {
    enable = true;
    extensions = [
      "ddkjiahejlhfcafbddmgiahcphecmpfh;https://clients2.google.com/service/update2/crx" # uBlock Origin Lite
    ];
    extraOpts = {
      MetricsReportingEnabled = false;
    };
  };

  programs.localsend.enable = true;
  programs.vlc.enable = true;

  services.keyd = {
    enable = true;
    keyboards.default = {
      ids = [ "*" ];
      settings.main = {
        rightalt = "backspace";
        capslock = "leftshift";
        rightcontrol = "rightcontrol";
      };
    };
  };

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];
  nix.extraOptions = "!include /home/abhi/.dotfiles/secrets/nix.conf";

  environment.gnome.excludePackages = (
    with pkgs;
    [
      baobab
      cheese
      epiphany
      gedit
      gnome-calendar
      gnome-clocks
      gnome-connections
      gnome-contacts
      gnome-console
      gnome-font-viewer
      gnome-logs
      gnome-maps
      gnome-music
      gnome-text-editor
      gnome-tour
      gnome-user-docs
      gnome-weather
      showtime
      simple-scan
      snapshot
      totem
      xterm
    ]
  );
}
