{ config, lib, pkgs, ... }:

let
  calendarPath = "${config.directory}/.local/share/calendars/personal";

  settings = lib.generators.toINI { } {
    default = {
      highlight_event_days = true;
      default_calendar = "personal";
    };
    locale = {
      dateformat = "%x";
      timeformat = "%X";
      datetimeformat = "%c";
      longdateformat = "%x";
      longdatetimeformat = "%c";
      unicode_symbols = true;
      firstweekday = 0;
      weeknumbers = "off";
    };
  };
in
{
  packages = [ pkgs.khal ];

  xdg.config.files."khal/config".text = lib.concatStringsSep "\n" [
    "[calendars]"
    ""
    "[[personal]]"
    "path = ${calendarPath}/"
    "type = calendar"
    "priority = 10"
    ""
    settings
  ];
}
