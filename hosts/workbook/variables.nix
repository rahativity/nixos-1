# Host variables template (consumed by hosts/default/default.nix).
{
  # ── Identity & Locale ───────────────────────────────────────────────────────
  host = "workbook";
  user = "rahat";
  userFullName = "rahat";
  timeZone = "Asia/Dhaka";
  consoleKeyMap = "us";

  # Optional Git identity (null to skip)
  gitUsername = "rahat";
  gitEmail = "rahatbabu122@gmail.com";

  # ── System Defaults ─────────────────────────────────────────────────────────
  # Power manager: "ppd" | "tlp" | "auto-cpufreq" | "none"
  # "tlp" has zero resident daemon; "ppd" is a small C daemon with shell UI switching.
  powerBackend = "tlp";

  # Optional cap on Nix build parallelism (null uses Nix defaults).
  nixMaxJobs = null;
  nixCores = null;

  # Default terminal: "alacritty" | "kitty" | "ghostty"
  defaultTerminal = "alacritty";
  terminalOpacity = 0.92; # 0.0 (transparent) – 1.0 (opaque)

  # Security & idle
  fingerprintEnable = true;
  fprintTuiEnable = true;
  faceAuthEnable = true;
  faceAuthDevicePath = "/dev/v4l/by-path/pci-0000:c3:00.4-usb-0:1:1.2-video-index0"; # HP IR Camera (video2)
  faceAuthLockscreenEnable = false;
  faceAuthSudoPolkitEnable = true;
  # Set to true after creating /var/lib/sops-nix/key.txt, .sops.yaml, secrets/secrets.yaml,
  # and uncommenting sops.defaultSopsFile in default.nix.
  githubAccessTokenEnable = false;
  # Set to true after adding `wallhaven_api_key` to secrets/secrets.yaml.
  wallhavenApiKeyEnable = false;
  idleEnable = true;

  # Swap & hibernation (ZRAM priority 100 + CoW-disabled btrfs swapfile priority 10).
  hibernationEnable = false;
  hibernationSizeGB = 20;
  hibernationSwapfilePath = "/swap/swapfile";
  hibernationResumeDevice = "";
  hibernationResumeOffset = null;
  hibernationRamGB = 16;

  # Login Screen (SDDM) & Lockscreen (qylock)
  loginEnable = true;
  loginTheme = "material-you-dark"; # any directory under qylock's themes/
  loginThemeOptions = {}; # optional per-theme tweaks (e.g. clockwork.orbital, terraria, Genshin, osu)
  bootConsoleThemeEnable = false; # false keeps classic black background + green [ OK ] boot text

  # ── Top Bar (strictly declarative) ──────────────────────────────────────────
  bar = {
    # Layout & Geometry
    height = 28;
    clock24h = false;
    topMargin = 0;
    sideMargin = 4;
    spacing = 4;
    contentScale = 1.0; # 0.75 – 1.5
    popupGap = 4;

    # Grouping & Styles (read-only at runtime)
    joinedGroups = [
      ["wifi" "bluetooth" "brightness" "audio" "battery"]
    ];
    clockActions = ["screenshot" "ocr" "record" "warp" "stayAwake" "lidGuard"];

    styles = {
      clock = "inline"; # "accent" | "inline" | "stacked"
      tray = "icons"; # "icons" | "collapsed"
      notifications = "dot"; # "dot" | "badge"
    };

    # Item Visibility
    show = {
      # Left
      launcher = true;
      workspaces = true;

      # Center
      clockActions = true;
      clock = true;
      updates = true;
      weather = false; # hidden until WeatherService has data

      # Right (utility & notifications)
      indicators = true;
      tray = true;
      notifications = true;
      todo = false;

      # Right (Status Group: left-click flyout, right-click quick-toggle; brightness opens Control Center)
      wifi = true;
      bluetooth = true;
      brightness = true; # hidden when BrightnessService has no backlight device
      audio = true;
      battery = true;
    };
  };

  # ── Weather ─────────────────────────────────────────────────────────────────
  weather = {
    city = ""; # empty uses IP geolocation
    fahrenheit = false;
    intervalMin = 15;
  };

  # ── Theme Engine (scheme/transparency/transition declarative; wallpaper & mode stay live) ─
  theme = {
    mode = "dark"; # initial seed ("dark" | "light"); mutable at runtime
    scheme = "tonal-spot"; # "tonal-spot" | "vibrant" | "expressive" | "fidelity" | "content" | "neutral" | "monochrome" | "rainbow" | "fruit-salad"
    transparencyEnabled = true;
    transitionKind = "slanted"; # "slanted" | "crossfade" | "instant"
  };

  # ── Desktop Shell (strictly declarative) ────────────────────────────────────
  desktopShell = {
    font = "Google Sans Flex"; # "Google Sans Flex" | "Inter"
    reduceMotion = false;

    controlCenter = {
      layout = "two-columns"; # "classic" | "column" | "two-columns" | "wide"
      cardBehindBlocks = false;
      styles = {
        sliders = "plain"; # "bold" | "plain" | "thin" | "wavy"
        bigTiles = "shapes"; # "pill" | "shapes" | "compact" | "outline"
        tiles = "shapes"; # "round" | "shapes" | "icons" | "square"
        gauges = "tiles"; # "rings" | "bars" | "tiles" | "compact" | "graph" | "dial"
      };
    };

    launcher = {
      provider = "quickshell"; # "quickshell" | "vicinae"
      modes = true;
      width = "wide"; # "compact" | "standard" | "wide"
      density = "compact"; # "compact" | "comfortable"
      searchPosition = "bottom"; # "top" | "bottom"
      modeBar = false;
    };

    notifications = {
      showIcons = true;
      progress = false;
      inlineReply = true;
    };
  };

  # ── Hyprland ────────────────────────────────────────────────────────────────
  monitors = ["eDP-1, 1920x1200@60, 0x0, 1.20"];
  keyboardLayout = "us";
  keyboardVariant = "";
  keyboardOptions = "grp:alt_caps_toggle,caps:super";

  hyprBlurEnable = true;
  hyprShadowEnable = true;
  hyprAnimationsEnable = true;
  hyprTouchpadEnable = true;

  hyprGapsIn = 2;
  hyprGapsOut = 0;
  hyprBorderSize = 0;
  hyprRounding = 10;

  # ── Services ────────────────────────────────────────────────────────────────
  hotspotEnable = true;
  opensshEnable = false;
  cloudflareWarpEnable = false;
  dockerEnable = false;
  kdeconnectEnable = true;
  modemManagerEnable = false;
  crashWatchEnable = false;
  avahiEnable = false;
  gvfsEnable = true;
  udisks2Enable = true;
  smartdEnable = false;
  printingEnable = false;
  steamEnable = false;
  virtManagerEnable = false;
  nfsEnable = false;
  syncthingEnable = false;
  thunarEnable = false;
}
