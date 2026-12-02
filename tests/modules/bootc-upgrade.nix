{ pins, ... }:
{
  host = true;

  bats = {
    "bootc switch upgrades from one pinned hash to another" = ''
      target="quay.io/fedora/fedora-bootc@${pins.fedora-bootc."44".imageDigest}"

      before="$(bcvk libvirt ssh "$VM" -- bootc status --format json | jq -r '.status.booted.image.imageDigest')"
      [ "$before" != "null" ]

      bcvk libvirt ssh "$VM" -- bootc switch "$target"
      bcvk libvirt ssh "$VM" -- systemctl reboot || true

      sleep 10
      for _ in $(seq 1 60); do
        if bcvk libvirt ssh "$VM" -- true 2>/dev/null; then
          break
        fi
        sleep 5
      done

      after="$(bcvk libvirt ssh "$VM" -- bootc status --format json | jq -r '.status.booted.image.imageDigest')"
      ref="$(bcvk libvirt ssh "$VM" -- bootc status --format json | jq -r '.spec.image.image')"
      [ "$before" != "$after" ]
      [ "$ref" = "$target" ]
    '';
  };
}
