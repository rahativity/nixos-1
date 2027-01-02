{
  config,
  inputs,
  self,
  ...
}: let
  zenColors = self.lib.state.generatedPath config.xdg.stateHome "zen-colors.css";
  # zen-colors.css exposes --nixos-* tokens on :root and scopes chrome-only
  # variables under @-moz-document url-prefix("chrome://"), url-prefix("about:").
  chromeCss = ''
    @import url("file://${zenColors}");
  '';
  contentCss = ''
    @import url("file://${zenColors}");
  '';
in {
  imports = [inputs.custom-packages.homeModules.zen-browser];

  programs.zen-browser = {
    enable = true;
    setAsDefaultBrowser = true;

    profiles.default = {
      isDefault = true;
      settings = {
        "toolkit.legacyUserProfileCustomizations.stylesheets" = true;
        "gfx.webrender.all" = true;
        "general.smoothScroll" = true;
        "widget.use-xdg-desktop-portal.file-picker" = 1;
        "browser.tabs.unloadOnLowMemory" = true;
        "browser.cache.memory.capacity" = 131072; # 128 MiB cap
        "browser.sessionhistory.max_total_viewers" = 2;
        # Disable Ctrl+T / URL bar history, top sites, and trending suggestions
        "browser.urlbar.suggest.topsites" = false;
        "browser.urlbar.suggest.history" = false;
        "browser.urlbar.suggest.recentsearches" = false;
        "browser.urlbar.suggest.trending" = false;
        "browser.urlbar.suggest.quicksuggest.nonsponsored" = false;
        "browser.urlbar.suggest.quicksuggest.sponsored" = false;
        "browser.urlbar.quicksuggest.enabled" = false;
        "browser.urlbar.showSearchSuggestionsFirst" = false;
        "browser.newtabpage.activity-stream.feeds.topsites" = false;
        "browser.newtabpage.activity-stream.showSponsoredTopSites" = false;
      };
      userChrome = chromeCss;
      userContent = contentCss;
    };
  };
}
