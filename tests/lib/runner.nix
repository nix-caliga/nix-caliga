# name + test image + test file
{ pkgs, lib }:
{
  mkRunner =
    {
      name,
      image,
      bats,
      ...
    }:
    pkgs.writeShellApplication {
      name = "caliga-test-${name}";
      runtimeInputs = [
        pkgs.podman
        pkgs.coreutils
        pkgs.gnugrep
      ];
      text = ''
        VM="caliga-test-${name}"
        IMAGE="localhost/caliga-tests:${name}"

        # distrobox: export CONTAINER_HOST=unix:///run/user/$(id -u)/podman/podman.sock
        bcvk() {
          if [ -n "''${CONTAINER_ID:-}" ] && command -v distrobox-host-exec >/dev/null 2>&1; then
            local args
            printf -v args '%q ' "$@"
            distrobox-host-exec env -u CONTAINER_HOST bash -lc "export PATH=/var/home/$USER/.local/bin:\$PATH; bcvk $args"
          else
            env -u CONTAINER_HOST bcvk "$@"
          fi
        }

        testdir="$(mktemp -d /tmp/caliga-test-${name}.XXXXXXXXXX)"
        cp ${bats} "$testdir/test.bats"

        # shellcheck disable=SC2329
        cleanup() {
          podman rm -f "$VM" >/dev/null 2>&1 || true
          rm -rf "$testdir"
        }
        trap cleanup EXIT

        podman rm -f "$VM" >/dev/null 2>&1 || true

        echo "Streaming image into podman"
        ${image} | podman load -q

        echo "Booting $VM & executing ${name}"

        bcvk ephemeral run --detach --name "$VM" \
          --ro-bind "$testdir:tests" \
          --execute "sh -c 'bats /run/virtiofs-mnt-tests/test.bats; rc=\$?; echo CALIGA_TEST_EXIT:\$rc; poweroff -f'" \
          "$IMAGE"

        podman wait "$VM" >/dev/null 2>&1 || true
        logs="$(podman logs "$VM" 2>&1)"
        echo "$logs"

        if [ -n "''${CALIGA_TEST_LOG:-}" ]; then
          echo "$logs" > "$CALIGA_TEST_LOG"
        fi

        rc="$(grep -oP 'CALIGA_TEST_EXIT:\K[0-9]+' <<< "$logs" | tail -1)"
        exit "$rc"
      '';
    };

  mkLibvirtRunner =
    {
      name,
      image,
      bats,
      # if host=true, tests run via bcvk libvirt ssh "$VM"
      host ? false,
    }:
    pkgs.writeShellApplication {
      name = "caliga-test-libvirt-${name}";
      runtimeInputs = [
        pkgs.podman
        pkgs.coreutils
      ]
      ++ lib.optionals host [
        pkgs.bats
        pkgs.jq
      ];
      text = ''
        VM="caliga-test-libvirt-${name}"
        IMAGE="localhost/caliga-tests:${name}"

        # shellcheck disable=SC2329
        cleanup() {
          bcvk libvirt rm --force "$VM" >/dev/null 2>&1 || true
        }
        trap cleanup EXIT
        bcvk libvirt rm --force "$VM" >/dev/null 2>&1 || true

        echo "Streaming image into podman"
        ${image} | podman load -q

        echo "Booting $VM & executing ${name}"
        bcvk libvirt run --name "$VM" --filesystem ext4 --root-size 10G "$IMAGE"

        echo "Polling SSH..."
        for _ in $(seq 1 60); do
          if bcvk libvirt ssh "$VM" -- true 2>/dev/null; then
            break
          fi
          sleep 5
        done

        set +e
        ${
          if host then
            ''
              export VM
              logs="$(bats ${bats} 2>&1)"
            ''
          else
            ''
              bcvk libvirt ssh "$VM" -- bash -c "cat > /tmp/test.bats" < ${bats}
              logs="$(bcvk libvirt ssh "$VM" -- bats /tmp/test.bats 2>&1)"
            ''
        }
        rc=$?
        set -e
        echo "$logs"

        if [ -n "''${CALIGA_TEST_LOG:-}" ]; then
          echo "$logs" > "$CALIGA_TEST_LOG"
        fi

        exit "$rc"
      '';
    };
}
