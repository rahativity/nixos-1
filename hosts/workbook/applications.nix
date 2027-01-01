# Per-Host applications, dev toolchains, and Flatpak packages for workbook.
# Imported by ./default.nix so variables.nix stays focused on Host settings and services.
{
  config,
  pkgs,
  ...
}: {
  nixos = {
    toolchains.enable = true;
    apps = {
      vscode.enable = true;
      localsend.enable = true;
    };
  };

  home-manager.users.${config.nixos.user}.home.packages = with pkgs; [
    freerdp
    google-antigravity-ide
    kdePackages.krdc
    kdePackages.okular
    libreoffice
    t3code
    telegram-desktop
  ];
}
