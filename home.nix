{
  config,
  pkgs,
  lib,
  ...
}:

let
  gvariant = lib.hm.gvariant;
  highlightJs = pkgs.fetchurl {
    url = "https://cdnjs.cloudflare.com/ajax/libs/highlight.js/11.11.1/es/highlight.min.js";
    sha256 = "sha256-eGWDmUnwdk2eCiHjEaTixCYz7q7oyl7BJ7hkOFZXMf4=";
  };
in
{
  home.username = "abhi";
  home.homeDirectory = "/home/abhi";

  home.stateVersion = "25.11";

  programs.home-manager.enable = true;

  ###################################################################

  home.persistence."/persist" = {
    hideMounts = true;
    allowTrash = true;
    directories = [
      { directory = ".config/google-chrome/Default"; mode = "0700"; }
      { directory = ".dotfiles"; mode = "0755"; }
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

  xdg.terminal-exec = {
    enable = true;
    settings = {
      default = [ "com.mitchellh.ghostty.desktop" ];
    };
  };

  home.file.".local/share/copyous@boerdereinar.dev/highlight.min.js".source = highlightJs;

  dconf.settings = {
    "org/gnome/desktop/input-sources" = {
      xkb-options = [ "compose:rctrl" ];
    };

    "org/gnome/desktop/wm/keybindings" = {
      switch-applications = [ ];
      switch-applications-backward = [ ];

      switch-windows = [ "<Alt>Tab" ];
      switch-windows-backward = [ "<Shift><Alt>Tab" ];

      switch-to-workspace-left = [ "<Shift><Super>Tab" ];
      switch-to-workspace-right = [ "<Super>Tab" ];
      switch-to-workspace-down = [ ];
      switch-to-workspace-up = [ ];
    };

    "org/gnome/settings-daemon/plugins/media-keys" = {
      custom-keybindings = [
        "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom0/"
      ];
    };

    "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom0" = {
      binding = "<Primary>period";
      command = "smile";
      name = "Smile Emoji Picker";
    };

    "org/gnome/desktop/break-reminders" = {
      selected-breaks = [
      ];
    };

    "org/gnome/desktop/interface" = {
      color-scheme = "prefer-dark";
      show-battery-percentage = true;
    };

    "org/gnome/desktop/peripherals/touchpad" = {
      two-finger-scrolling-enabled = true;
    };

    "org/gnome/nautilus/preferences" = {
      default-folder-viewer = "icon-view";
    };

    "org/gnome/settings-daemon/plugins/color" = {
      night-light-enabled = true;
      night-light-schedule-automatic = true;
    };

    "org/gnome/settings-daemon/plugins/power" = {
      power-button-action = "hibernate";
    };

    "org/gnome/shell" = {
      favorite-apps = [
        "google-chrome.desktop"
        "com.mitchellh.ghostty.desktop"
        "anki.desktop"
        "org.gnome.Nautilus.desktop"
        "org.gnome.Calculator.desktop"
      ];

      disable-user-extensions = false;
      enabled-extensions = with pkgs.gnomeExtensions; [
        copyous.extensionUuid
      ];
    };

    "org/gnome/shell/extensions/copyous" = {
      database-backend = "json";
    };
  };

  programs.anki = {
    enable = true;
    language = "en_US";
    reduceMotion = false;
    profiles."User 1" = {
      default = true;
      sync = {
        autoSync = true;
        syncMedia = true;
        username = "abhi.kr.2100@gmail.com";
        keyFile = "${config.home.homeDirectory}/.dotfiles/secrets/anki-sync-key-file";
      };
    };
  };

  programs.antigravity-cli.enable = true;

  programs.aria2 = {
    enable = true;
    settings = {
      continue = true;
      max-concurrent-downloads = 5;
      max-connection-per-server = 16;
      min-split-size = "10M";
      split = 16;
    };
  };

  programs.carapace = {
    enable = true;
    enableNushellIntegration = true;
  };

  programs.nushell = {
    enable = true;
    loadSessionVariables = true;
    shellAliases = {
      rm = "rm -t";
    };
  };

  programs.chromium = {
    enable = true;
    package = pkgs.google-chrome;
    commandLineArgs = [
      "--disable-features=ElasticOverscroll"
      "--enable-features=Glic"
      "--no-default-browser-check"
      "--no-first-run"
      "--ozone-platform-hint=auto"
    ];
  };

  programs.codex = {
    enable = true;
    settings = {
      approval_policy = "never";
      sandbox_mode = "danger-full-access";

      tui.notification_condition = "always";

      projects = {
        "${config.home.homeDirectory}/Projects/hello".trust_level = "trusted";
        "${config.home.homeDirectory}/Projects/CatLauncher".trust_level = "trusted";
        "${config.home.homeDirectory}/Projects/github-mock-api".trust_level = "trusted";
        "${config.home.homeDirectory}/Projects/soloquy".trust_level = "trusted";
        "${config.home.homeDirectory}/Projects/savant".trust_level = "trusted";
        "${config.home.homeDirectory}/Projects/opencode-to-openai".trust_level = "trusted";
        "${config.home.homeDirectory}/.dotfiles".trust_level = "trusted";
      };
    };
  };

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
    enableNushellIntegration = true;
  };

  programs.helix = {
    enable = true;
    settings = {
      editor = {
        auto-format = true;
        line-number = "relative";
        mouse = false;
        default-yank-register = "+";
        soft-wrap.enable = true;

        cursor-shape = {
          insert = "bar";
          normal = "block";
          select = "underline";
        };
      };
    };
  };

  programs.gh = {
    enable = true;
    hosts = {
      "github.com" = {
        git_protocol = "https";
        user = "abhi-kr-2100";
      };
    };
    settings = {
      editor = "hx";
    };
  };

  programs.ghostty = {
    enable = true;
    settings = {
      app-notifications = "no-clipboard-copy";
      copy-on-select = "clipboard";
      font-family = "Fira Code";
      font-feature = "-calt";
      font-size = 16.0;
      fullscreen = true;
      tab-inherit-working-directory = false;
      window-inherit-working-directory = false;
      window-show-tab-bar = "never";
      working-directory = "home";
    };
  };

  programs.git = {
    enable = true;
    settings = {
      user.name = "Abhishek Kumar";
      user.email = "abhi.kr.2100@gmail.com";

      init.defaultBranch = "main";

    };
  };

  programs.jujutsu = {
    enable = true;
    settings = {
      user = {
        name = "Abhishek Kumar";
        email = "abhi.kr.2100@gmail.com";
      };

      ui.editor = "hx";
    };
  };

  programs.nix-your-shell = {
    enable = true;
    enableNushellIntegration = true;
  };

  programs.ripgrep.enable = true;

  programs.yt-dlp = {
    enable = true;
    settings = {
      embed-metadata = true;
      embed-thumbnail = true;
      embed-chapters = true;
      embed-subs = true;
      sub-langs = "all";
      downloader = "aria2c";
      downloader-args = "aria2c:'-c -x8 -s8 -k1M'";
    };
  };

  home.packages = with pkgs; [
    fira-code
    gnomeExtensions.copyous
    smile
    wl-clipboard
  ];
}
