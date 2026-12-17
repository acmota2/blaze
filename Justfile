install-host HOST:
  nixos-anywhere \
    --flake .#{{ HOST }} \
    --generate-hardware-config nixos-generate-config hosts/{{ HOST }}/hardware.nix \
    --build-on-remote \
    nixos@{{ HOST }}.blaze.voldemota.xyz
