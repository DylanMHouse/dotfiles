{ inputs, pkgs, ... }:

let
  zen = inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.beta.override {
    policies = {
      DisableAppUpdate = true;
      DisableTelemetry = true;
    };
  };

  associations = builtins.listToAttrs (map (mime: {
    name = mime;
    value = "zen-beta.desktop";
  }) [
    "application/x-extension-shtml"
    "application/x-extension-xhtml"
    "application/x-extension-html"
    "application/x-extension-xht"
    "application/x-extension-htm"
    "x-scheme-handler/unknown"
    "x-scheme-handler/mailto"
    "x-scheme-handler/chrome"
    "x-scheme-handler/about"
    "x-scheme-handler/https"
    "x-scheme-handler/http"
    "application/xhtml+xml"
    "application/json"
    "text/plain"
    "text/html"
  ]);
in
{
  packages = [ zen ];

  xdg.mime-apps.added-associations = associations;
  xdg.mime-apps.default-applications = associations;

  environment.sessionVariables.BROWSER = "zen-beta";
}
