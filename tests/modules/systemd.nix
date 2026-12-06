{ ... }:
{
  modules = [
    (
      { pkgs, ... }:
      {
        caliga.core.systemd.enable = true;

        systemd.services.caliga-test = {
          wantedBy = [ "multi-user.target" ];
          aliases = [ "caliga-test-alias.service" ];
          serviceConfig.Type = "oneshot";
          script = "touch /run/caliga-test";
        };

        systemd.defaultUnit = "multi-user.target";

        systemd.services."test-template@".serviceConfig.ExecStart = "${pkgs.coreutils}/bin/sleep infinity";
        systemd.services."test-template@managed" = {
          overrideStrategy = "asDropin";
          serviceConfig.Environment = "TEST_VAR=1";
        };

        systemd.services.oncalendar-test = {
          startAt = "Wed 10:00 Europe/Berlin";
          script = "true";
        };

        systemd.units."user-1000.slice.d/limits.conf".text = ''
          [Slice]
          TasksMax=100
        '';
      }
    )
  ];
  bats = {
    "systemd - service ran" = "[ -e /run/caliga-test ]";
    "systemd - alias" = ''[ "$(systemctl show -p Id --value caliga-test-alias.service)" = caliga-test.service ]'';
    "systemd - defaultUnit" = ''[ "$(systemctl get-default)" = multi-user.target ]'';
    "systemd - asDropin template instance" = "systemctl show -p Environment --value test-template@managed.service | grep -w TEST_VAR=1";
    "systemd - startAt timer" = "systemctl show -p TimersCalendar --value oncalendar-test.timer | grep 'OnCalendar=Wed .* 10:00:00 Europe/Berlin'";
    "systemd - units drop-in" = ''[ "$(systemctl show --property TasksMax --value user-1000.slice)" = 100 ]'';
  };
}
