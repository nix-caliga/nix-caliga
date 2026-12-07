{ ... }:
{
  modules = [
    (
      { pkgs, ... }:
      {
        caliga.core.etc-usr.enable = true;
        caliga.core.systemd.enable = true;
        caliga.core.tmpfiles.enable = true;
        caliga.core.users.enable = true;

        users.users.wrapper-test = {
          isSystemUser = true;
          uid = 1600;
          group = "wrapper-test";
        };
        users.groups.wrapper-test.gid = 1600;

        security.wrappers.caliga-wrapper = {
          owner = "wrapper-test";
          group = "wrapper-test";
          setuid = true;
          source = "${pkgs.busybox.override { extraConfig = "CONFIG_FEATURE_SUID n"; }}/bin/busybox";
        };
      }
    )
  ];
  bats = {
    "security_wrappers - runs as owner" = ''[ "$(runuser -u nobody -- /run/wrappers/bin/caliga-wrapper id -u)" = 1600 ]'';
  };
}
