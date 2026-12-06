{
  inputs = {
    # caliga
    nix-caliga.url = "path:..";
    nix-caliga.inputs.nixpkgs.follows = "nixpkgs";
    # nixpkgs
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-25.11";
    # prefetcher
    bootc-image-prefetcher.url = "github:nix-caliga/bootc-image-prefetcher";
    # home manager
    home-manager.url = "github:nix-community/home-manager/release-25.11";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    # agenix
    agenix.url = "github:ryantm/agenix";
    agenix.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs =
    {
      nixpkgs,
      nix-caliga,
      bootc-image-prefetcher,
      home-manager,
      agenix,
      ...
    }:
    let
      pkgs = import nixpkgs {
        system = "x86_64-linux";
        config.allowUnfree = true;
      };
      tests = import ./default.nix {
        inherit pkgs;
        caliga = nix-caliga;
        pins = bootc-image-prefetcher.pins;
        inherit home-manager agenix;
      };
    in
    {
      legacyPackages.x86_64-linux = tests.legacyPackages;
    };
}
