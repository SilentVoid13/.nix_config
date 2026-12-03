{
  config,
  lib,
  pkgs,
  modulesPath,
  ...
}:

{
  networking.hostName = "spike";

  zramSwap.enable = true;

  # AMD: let amd-pstate-epp + power-profiles-daemon manage it instead of pinning "performance"
  services.power-profiles-daemon.enable = true;

  # early KMS: native resolution at the LUKS prompt
  hardware.amdgpu.initrd.enable = true;

  services.fwupd.enable = true;

  environment.systemPackages = with pkgs; [
    nvtopPackages.amd
    amdgpu_top
    kdiskmark
    lm_sensors
  ];

  programs.steam = {
    enable = true;
    package = pkgs.steam.override {
      extraPkgs =
        pkgs: with pkgs; [
          gamemode
        ];
      extraLibraries = pkgs: [ pkgs.gperftools ];
    };
  };
  programs.gamemode.enable = true;

  ## auto-gen

  imports = [
    (modulesPath + "/installer/scan/not-detected.nix")
  ];

  boot.initrd.availableKernelModules = [
    "nvme"
    "ahci"
    "xhci_pci_prom21"
    "xhci_pci"
    "usbhid"
    "usb_storage"
    "sd_mod"
  ];
  boot.initrd.kernelModules = [ "dm-snapshot" ];
  boot.kernelModules = [ "kvm-amd" ];
  boot.extraModulePackages = [ ];

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
  hardware.cpu.amd.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
}
