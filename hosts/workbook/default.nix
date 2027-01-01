# Template Host definition — never built directly (hosts/default is excluded
# from flake.nix auto-discovery). Copy this directory to hosts/<hostname>/ or
# run ./install-nixos.sh to generate a real Host with hardware.nix.
{lib, ...}: let
  vars = import ./variables.nix;
in {
  imports = [
    # Pick one Profile:
    #   intel | amd | nvidia | nvidia-laptop | amd-nvidia-hybrid | vm
    ../../profiles/amd
    ./hardware.nix
    ./applications.nix
  ];

  # Uncomment after creating secrets/secrets.yaml with `sops secrets/secrets.yaml`:
  # sops.defaultSopsFile = ../../secrets/secrets.yaml;

  nixos = {
    host = vars.host;
    user = vars.user;
    userFullName = vars.userFullName;

    locale = {
      timeZone = vars.timeZone;
      keyMap = vars.consoleKeyMap;
    };

    network.hotspot.enable = vars.hotspotEnable;

    git = {
      userName = vars.gitUsername;
      userEmail = vars.gitEmail;
    };

    power.backend = vars.powerBackend;
    nix = {
      maxJobs = vars.nixMaxJobs;
      cores = vars.nixCores;
    };
    hardware.smartd.enable = vars.smartdEnable;
    terminal = {
      default = vars.defaultTerminal;
      opacity = vars.terminalOpacity;
    };
    security = {
      fingerprint.enable = vars.fingerprintEnable;
      fprintTui.enable = vars.fprintTuiEnable;
      faceAuth = {
        enable = vars.faceAuthEnable;
        devicePath = vars.faceAuthDevicePath;
        lockscreen.enable = vars.faceAuthLockscreenEnable or true;
        sudoPolkit.enable = vars.faceAuthSudoPolkitEnable;
      };
      githubAccessToken.enable = vars.githubAccessTokenEnable;
      wallhavenApiKey.enable = vars.wallhavenApiKeyEnable;
    };
    idle.enable = vars.idleEnable;
    swap.hibernation = {
      enable = vars.hibernationEnable;
      sizeGB = vars.hibernationSizeGB;
      swapfilePath = vars.hibernationSwapfilePath;
      resumeDevice = vars.hibernationResumeDevice;
      resumeOffset = vars.hibernationResumeOffset;
      ramGB = vars.hibernationRamGB;
    };
    bar = vars.bar;
    weather = vars.weather;
    theme = vars.theme;
    desktopShell = vars.desktopShell;

    # Required when using nvidia-laptop or amd-nvidia-hybrid Profiles (PCI:B:D:F decimal):
    # hardware.nvidia.prime = {
    #   intelBusId = "PCI:0:2:0"; # for nvidia-laptop
    #   # amdgpuBusId = "PCI:5:0:0"; # for amd-nvidia-hybrid
    #   nvidiaBusId = "PCI:1:0:0";
    # };

    # Login Screen (SDDM) & Lockscreen (qylock)
    boot.consoleTheme.enable = vars.bootConsoleThemeEnable or true;
    login = {
      enable = vars.loginEnable;
      theme = vars.loginTheme;
      themeOptions = vars.loginThemeOptions;
    };

    hyprland = {
      monitors = vars.monitors;
      keyboardLayout = vars.keyboardLayout;
      keyboardVariant = vars.keyboardVariant;
      keyboardOptions = vars.keyboardOptions or "";
      blur.enable = vars.hyprBlurEnable;
      shadow.enable = vars.hyprShadowEnable;
      animations.enable = vars.hyprAnimationsEnable;
      touchpad.enable = vars.hyprTouchpadEnable;
      gapsIn = vars.hyprGapsIn;
      gapsOut = vars.hyprGapsOut;
      borderSize = vars.hyprBorderSize;
      rounding = vars.hyprRounding;
    };

    services = {
      openssh.enable = vars.opensshEnable;
      cloudflareWarp.enable = vars.cloudflareWarpEnable;
      docker.enable = vars.dockerEnable;
      kdeconnect.enable = vars.kdeconnectEnable;
      modemManager.enable = vars.modemManagerEnable;
      crashWatch.enable = vars.crashWatchEnable;
      avahi.enable = vars.avahiEnable;
      gvfs.enable = vars.gvfsEnable;
      udisks2.enable = vars.udisks2Enable;
      printing.enable = vars.printingEnable;
      steam.enable = vars.steamEnable;
      virtManager.enable = vars.virtManagerEnable;
      nfs.enable = vars.nfsEnable;
      syncthing.enable = vars.syncthingEnable;
      thunar.enable = vars.thunarEnable;
    };
  };

  # HP EliteBook 845 G10 (AMD Ryzen 5 PRO 7545U / Radeon 740M / MediaTek MT7922)
  # Tuned TLP profile from backup config (battery health, cool thermals, quiet fans).
  services.tlp.settings = lib.mkForce {
    TLP_AUTO_SWITCH = 1;
    TLP_DEFAULT_MODE = "AC";

    # AMD P-State CPPC ('active' + 'powersave' lets EPP govern frequency scaling)
    CPU_DRIVER_OPMODE_ON_AC = "active";
    CPU_DRIVER_OPMODE_ON_BAT = "active";
    CPU_DRIVER_OPMODE_ON_SAV = "active";

    CPU_SCALING_GOVERNOR_ON_AC = "powersave";
    CPU_SCALING_GOVERNOR_ON_BAT = "powersave";
    CPU_SCALING_GOVERNOR_ON_SAV = "powersave";

    CPU_ENERGY_PERF_POLICY_ON_AC = "balance_power";
    CPU_ENERGY_PERF_POLICY_ON_BAT = "power";
    CPU_ENERGY_PERF_POLICY_ON_SAV = "power";

    CPU_MIN_PERF_ON_AC = 0;
    CPU_MAX_PERF_ON_AC = 80;
    CPU_MIN_PERF_ON_BAT = 0;
    CPU_MAX_PERF_ON_BAT = 80;
    CPU_MIN_PERF_ON_SAV = 0;
    CPU_MAX_PERF_ON_SAV = 80;

    CPU_BOOST_ON_AC = 0;
    CPU_BOOST_ON_BAT = 0;
    CPU_BOOST_ON_SAV = 0;

    CPU_HWP_DYN_BOOST_ON_AC = 0;
    CPU_HWP_DYN_BOOST_ON_BAT = 0;
    CPU_HWP_DYN_BOOST_ON_SAV = 0;

    PLATFORM_PROFILE_ON_AC = "balanced";
    PLATFORM_PROFILE_ON_BAT = "low-power";
    PLATFORM_PROFILE_ON_SAV = "low-power";

    # AMD Radeon 740M iGPU
    AMDGPU_DPM_PERF_LEVEL_ON_AC = "auto";
    AMDGPU_DPM_PERF_LEVEL_ON_BAT = "auto";
    AMDGPU_ABM_LEVEL_ON_AC = 0;
    AMDGPU_ABM_LEVEL_ON_BAT = 2;

    # PCIe ASPM & Runtime PM (exclude MT7922 Wi-Fi PCIe 01:00.0)
    PCIE_ASPM_ON_AC = "powersupersave";
    PCIE_ASPM_ON_BAT = "powersupersave";
    RUNTIME_PM_ON_AC = "auto";
    RUNTIME_PM_ON_BAT = "auto";
    RUNTIME_PM_DENYLIST = "01:00.0";

    # NVMe / SATA / I/O scheduler
    NVM_EXPRESS_PM_ON_AC = 1;
    NVM_EXPRESS_PM_ON_BAT = 1;
    SATA_LINKPWR_ON_AC = "med_power_with_dipm";
    SATA_LINKPWR_ON_BAT = "med_power_with_dipm";
    DISK_IOSCHED = "mq-deadline";

    # Audio power saving
    SOUND_POWER_SAVE_ON_AC = 1;
    SOUND_POWER_SAVE_ON_BAT = 1;
    SOUND_POWER_SAVE_CONTROLLER = "Y";

    # Wi-Fi (MT7922) power save off for stable latency & BT coexistence
    WIFI_PWR_ON_AC = "off";
    WIFI_PWR_ON_BAT = "off";

    # USB autosuspend (exclude BT and MT7922 USB 0e8d:223c)
    USB_AUTOSUSPEND = 1;
    USB_EXCLUDE_BTUSB = 1;
    USB_DENYLIST = "0e8d:223c";

    # Radios
    DEVICES_TO_ENABLE_ON_STARTUP = "wifi bluetooth";
    DEVICES_TO_DISABLE_ON_BAT_NOT_IN_USE = "nfc wwan";
  };
}
