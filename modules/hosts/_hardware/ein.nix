{
  config,
  lib,
  pkgs,
  modulesPath,
  ...
}:

{
  networking.hostName = "ein";

  zramSwap.enable = true;

  # AMD: let amd-pstate-epp + power-profiles-daemon manage it instead of pinning "performance"
  services.power-profiles-daemon.enable = true;

  # early KMS: native resolution at the LUKS prompt
  hardware.amdgpu.initrd.enable = true;
  # optional, counterpart of intel-compute-runtime if you used OpenCL:
  # hardware.amdgpu.opencl.enable = true;

  services.fwupd.enable = true;
  services.upower.enable = true;

  environment.systemPackages = with pkgs; [
    nvtopPackages.amd
    amdgpu_top
    kdiskmark
  ];

  ## auto-gen

  imports = [
    (modulesPath + "/installer/scan/not-detected.nix")
  ];

  boot.initrd.availableKernelModules = [
    "nvme"
    "xhci_pci"
    "thunderbolt"
    "usbhid"
    "usb_storage"
    "uas"
    "sd_mod"
  ];
  boot.initrd.kernelModules = [ "dm-snapshot" ];
  boot.kernelModules = [ "kvm-amd" ];
  boot.extraModulePackages = [ ];

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
  hardware.cpu.amd.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
}
