{
  community,
  lib,
  config,
  ...
}:

let
  # seatd related helpers
  seatd = config.stack.session == "seatd";
  seat = config.services.seatd.group;
in
{
  imports = [ community.flatpak ];

  services.flatpak = {
    enable = true;
    uninstallUnmanaged = true;
    extraGroups = lib.optionals seatd [ seat ];

    packages = [
      "com.github.tchx84.Flatseal"
      "io.github.nozwock.Packet"
      "com.discordapp.Discord"
      "sh.cider.Cider"
      "io.github.alainm23.planify"
      "com.collaboraoffice.Office"
      "md.obsidian.Obsidian"
      "com.usebottles.bottles"
    ];

    overrides = {
      # fix un-themed cursor in some Wayland apps
      global.Environment.XCURSOR_PATH = "/run/host/user-share/icons:/run/host/share/icons";

      # allow bottles to make desktop entries
      "com.usebottles.bottles".Context.filesystems = [
        "xdg-data/applications:create"
        "xdg-desktop:create"
      ];
    };
  };

}
