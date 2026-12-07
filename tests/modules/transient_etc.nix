{ ... }:
{
  # bcvk ephemeral mounts its own /etc overlay
  host = true;
  modules = [
    {
      bootc.ostree-prepare-root.transientEtc = true;
      bootc.ostree-prepare-root.additionalConf = ''
        [composefs]
        enabled = yes
        [sysroot]
        readonly = true
        [root]
        transient = true
      '';
      caliga.core.containerfile.enable = true;
      caliga.core.systemd.enable = true;
      caliga.core.etc-usr.enable = true;
    }
  ];
  bats = {
    "transient_etc - etc is an overlay" = ''[ "$(bcvk libvirt ssh "$VM" -- findmnt -no FSTYPE /etc)" = overlay ]'';
    "transient_etc - additionalConf" = ''bcvk libvirt ssh "$VM" -- touch /caliga-transient-root'';
  };
}
