{
  lib,
  pkgs,
  checkLib,
}: let
  inherit (checkLib) vmCfg physicalCfg mkHostOverride failedMessages pkgNamesOf hasPkgExactOrPrefix;

  workbookCfg = physicalCfg;
  workbookUser = workbookCfg.nixos.user;
  workbookGroup = workbookCfg.users.users.${workbookUser}.group;

  vmFailed = failedMessages vmCfg;
  workbookFailed = failedMessages workbookCfg;

  vmSysPkgNames = pkgNamesOf vmCfg.environment.systemPackages;
  workbookSysPkgNames = pkgNamesOf workbookCfg.environment.systemPackages;

  customCfg =
    (mkHostOverride [
      {
        nixos.network.hotspot = {
          enable = true;
          defaults = {
            ssid = "lab-hotspot";
            security = "wpa2-wpa3-mixed";
            band = "2.4ghz";
            maxClients = 4;
            autoOffEnabled = false;
            autoOffSeconds = 600;
          };
        };
      }
    ]).config;
  customFailed = failedMessages customCfg;
  customDrv = builtins.unsafeDiscardStringContext customCfg.system.build.toplevel.drvPath;
  vmDrv = builtins.unsafeDiscardStringContext vmCfg.system.build.toplevel.drvPath;
  workbookDrv = builtins.unsafeDiscardStringContext workbookCfg.system.build.toplevel.drvPath;

  hasBroadPasswordlessSudo = cfg:
    lib.any (
      rule:
        lib.any (
          cmd:
            (cmd.command or "")
            == "ALL"
            && lib.elem "NOPASSWD" (cmd.options or [])
        )
        (rule.commands or [])
    ) (cfg.security.sudo.extraRules or []);

  hotspotSocket = workbookCfg.systemd.sockets.nixos-hotspotd or null;
  hotspotService = workbookCfg.systemd.services.nixos-hotspotd or null;
in {
  eval-hotspot =
    assert lib.assertMsg (vmFailed == []) "vm failed assertions: ${lib.concatStringsSep "; " vmFailed}";
    assert lib.assertMsg (workbookFailed == []) "workbook failed assertions: ${lib.concatStringsSep "; " workbookFailed}";
    assert lib.assertMsg (customFailed == []) "custom hotspot failed assertions: ${lib.concatStringsSep "; " customFailed}";
    # Defaults to false on generic/VM hosts with no hotspot units or packages
    assert lib.assertMsg (!vmCfg.nixos.network.hotspot.enable) "hotspot must default to false on vm host";
    assert lib.assertMsg (!(vmCfg.systemd.services ? nixos-hotspotd)) "vm host must not declare nixos-hotspotd service";
    assert lib.assertMsg (!(vmCfg.systemd.sockets ? nixos-hotspotd)) "vm host must not declare nixos-hotspotd socket";
    assert lib.assertMsg (!(hasPkgExactOrPrefix "nixos-hotspot" vmSysPkgNames)) "vm host must not install nixos-hotspot";
    assert lib.assertMsg (!(hasPkgExactOrPrefix "dnsmasq" vmSysPkgNames)) "vm host must not install dnsmasq when hotspot disabled";
    # Enabled on workbook with required runtime packages
    assert lib.assertMsg workbookCfg.nixos.network.hotspot.enable "workbook must enable nixos.network.hotspot";
    assert lib.assertMsg (hasPkgExactOrPrefix "dnsmasq" workbookSysPkgNames) "workbook must install dnsmasq";
    assert lib.assertMsg (hasPkgExactOrPrefix "hostapd" workbookSysPkgNames) "workbook must install hostapd";
    assert lib.assertMsg (hasPkgExactOrPrefix "iptables" workbookSysPkgNames) "workbook must install iptables";
    assert lib.assertMsg (hasPkgExactOrPrefix "iw" workbookSysPkgNames) "workbook must install iw";
    assert lib.assertMsg (hasPkgExactOrPrefix "nixos-hotspot" workbookSysPkgNames) "workbook must install nixos-hotspot CLI";
    # Privileged helper daemon + socket with scoped authorization (no broad passwordless sudo)
    assert lib.assertMsg (hotspotService != null) "workbook must declare systemd.services.nixos-hotspotd";
    assert lib.assertMsg (hotspotSocket != null) "workbook must declare systemd.sockets.nixos-hotspotd";
    assert lib.assertMsg ((hotspotSocket.socketConfig.SocketMode or "") == "0660") "nixos-hotspotd socket mode must be 0660";
    assert lib.assertMsg ((hotspotSocket.socketConfig.SocketUser or "") == "root") "nixos-hotspotd socket user must be root";
    assert lib.assertMsg ((hotspotSocket.socketConfig.SocketGroup or "") == workbookGroup) "nixos-hotspotd socket group must match host user group";
    assert lib.assertMsg ((hotspotService.serviceConfig.User or "root") == "root") "nixos-hotspotd service must run as root";
    assert lib.assertMsg (!(hasBroadPasswordlessSudo workbookCfg)) "workbook must not grant broad passwordless sudo (NOPASSWD ALL)";
    assert lib.assertMsg (!(hasBroadPasswordlessSudo customCfg)) "custom hotspot host must not grant broad passwordless sudo (NOPASSWD ALL)";
    # No top-bar icon keys introduced (ADR-0016 / ADR-0019)
    assert lib.assertMsg (!(workbookCfg.nixos.bar.show ? hotspot)) "nixos.bar.show must not contain hotspot";
    assert lib.assertMsg (!(lib.elem "hotspot" workbookCfg.nixos.bar.clockActions)) "nixos.bar.clockActions must not contain hotspot";
    # Optional declarative seed defaults evaluate cleanly
    assert lib.assertMsg (customCfg.nixos.network.hotspot.defaults.ssid == "lab-hotspot") "custom hotspot default ssid mismatch";
    assert lib.assertMsg (customCfg.nixos.network.hotspot.defaults.security == "wpa2-wpa3-mixed") "custom hotspot default security mismatch";
    assert lib.assertMsg (customCfg.nixos.network.hotspot.defaults.maxClients == 4) "custom hotspot default maxClients mismatch";
    assert lib.assertMsg (!customCfg.nixos.network.hotspot.defaults.autoOffEnabled) "custom hotspot default autoOffEnabled mismatch";
    assert lib.assertMsg (customCfg.nixos.network.hotspot.defaults.autoOffSeconds == 600) "custom hotspot default autoOffSeconds mismatch";
      pkgs.runCommand "eval-hotspot" {} ''
        printf '%s\n%s\n%s\n' \
          ${lib.escapeShellArg vmDrv} \
          ${lib.escapeShellArg workbookDrv} \
          ${lib.escapeShellArg customDrv} > $out
      '';
}
