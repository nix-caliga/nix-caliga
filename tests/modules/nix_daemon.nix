{ ... }:
{
  modules = [
    (
      { pkgs, ... }:
      {
        nix.enable = true;
        caliga.core.etc-usr.enable = true;
        caliga.core.systemd.enable = true;
        caliga.core.tmpfiles.enable = true;
        caliga.core.users.enable = true;

        nix.settings.extra-nix-path = [ "extra=/etc/value.nix" ];
        environment.etc."value.nix".text = "42";

        environment.etc."test.nix".text = ''
          derivation {
            name = "test";
            builder = "/bin/sh";
            args = [ "-c" "echo succeeded > $out" ];
            system = "${pkgs.stdenv.hostPlatform.system}";
          }
        '';

        users.users.nix-test.isNormalUser = true;
        # puts jo in the image store without adding it to PATH
        environment.etc."jo-path".text = "${pkgs.jo}";
      }
    )
  ];
  bats = {
    "nix_daemon - socket" = "systemctl is-active nix-daemon.socket";
    "nix_daemon - overlay" = ''
      [ "$(findmnt -no FSTYPE /nix/store)" = overlay ]
      [ -w /nix/store ]
    '';
    "nix_daemon - image store paths" = ''nix path-info --store daemon "$(command -v nix)"'';
    "nix_daemon - add to upper store" = ''
      echo hi > "$BATS_TEST_TMPDIR/f"
      grep -x hi "$(nix-store --store daemon --add "$BATS_TEST_TMPDIR/f")"
    '';
    "nix_daemon - nix-path" = ''
      env -u NIX_PATH nix-instantiate --find-file extra
      env -u NIX_PATH nix-instantiate --find-file nixpkgs
    '';
    "nix_daemon - build" = "grep -x succeeded \"$(nix-build --no-out-link /etc/test.nix)\"";
    "nix_daemon - profile as user" = "runuser -l nix-test -c \"nix profile add $(cat /etc/jo-path) && jo -v\"";
    "nix_daemon - upper store reset" = ''
      echo reset > "$BATS_TEST_TMPDIR/r"
      path="$(nix-store --store daemon --add "$BATS_TEST_TMPDIR/r")"
      systemctl start nix-upper-store-reset
      [ ! -e "$path" ]
      nix-store --store daemon --add "$BATS_TEST_TMPDIR/r"
    '';
  };
}
