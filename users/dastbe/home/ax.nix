# AX, and its web app at http://127.0.0.1:8080. The app starts at login and
# listens on this Mac only. The cluster it shows needs `colima start`.
{
  config,
  lib,
  pkgs,
  ...
}:

let
  ax = pkgs.callPackage ../../../packages/ax { };
  ax-studio = pkgs.callPackage ../../../packages/ax-studio { };
in
{
  home.packages = [
    ax
    ax-studio
  ];

  launchd.agents.ax-studio = {
    enable = true;
    config = {
      # --ax-bin: Studio otherwise prefers ~/.ax/bin/ax over PATH.
      ProgramArguments = [
        (lib.getExe ax-studio)
        "--no-open"
        "--port=8080"
        "--ax-bin=${lib.getExe ax}"
      ];
      # launchd's PATH has none of the tools Studio and ax call.
      EnvironmentVariables.PATH = lib.concatStringsSep ":" [
        (lib.makeBinPath [
          pkgs.docker-client
          pkgs.kind
          pkgs.kubectl
        ])
        "/usr/bin:/bin:/usr/sbin:/sbin"
      ];
      RunAtLoad = true;
      KeepAlive = true;
      StandardOutPath = "${config.home.homeDirectory}/Library/Logs/ax-studio.log";
      StandardErrorPath = "${config.home.homeDirectory}/Library/Logs/ax-studio.log";
    };
  };
}
