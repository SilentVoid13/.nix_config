{
  config,
  lib,
  pkgs,
  modulesPath,
  ...
}:
{
  hardware.graphics.extraPackages = with pkgs; [
    intel-media-driver
    intel-compute-runtime
    nvidia-vaapi-driver
  ];

  networking = {
    hostName = "jet";
  };

  powerManagement.cpuFreqGovernor = "performance";

  ## steam config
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

  services.xserver.videoDrivers = [ "nvidia" ];

  # services.thermald.enable = true;
  services.throttled.enable = true;
  services.upower.enable = true;

  # Register Intel DTT "passive policy 1" with the firmware (ACPI _OSC on IETM).
  # Without a registered policy the Dell EC falls back to a 20 W package clamp
  # once the NGFF sensor reaches ~67 °C, whatever the RAPL limits say.
  # Re-run after resume in case firmware resets it.
  systemd.services.dtt-passive-uuid = {
    description = "Register DTT passive policy UUID with firmware";
    wantedBy = [
      "multi-user.target"
      "post-resume.target"
    ];
    after = [ "post-resume.target" ];
    serviceConfig.Type = "oneshot";
    script = ''
      echo 42A441D6-AE6A-462b-A84B-4A8CE79027D3 > /sys/devices/platform/INTC1041:00/uuids/current_uuid
    '';
  };

  hardware.nvidia = {
    # Modesetting is required.
    modesetting.enable = true;

    # Nvidia power management. Experimental, and can cause sleep/suspend to fail.
    powerManagement.enable = false;
    # Fine-grained power management. Turns off GPU when not in use.
    # Experimental and only works on modern Nvidia GPUs (Turing or newer).
    powerManagement.finegrained = false;

    # Use the NVidia open source kernel module (not to be confused with the
    # independent third-party "nouveau" open source driver).
    open = true;

    dynamicBoost.enable = true;

    # Enable the Nvidia settings menu,
    # accessible via `nvidia-settings`.
    nvidiaSettings = true;

    # Optionally, you may need to select the appropriate driver version for your specific GPU.
    # https://www.nvidia.com/en-us/drivers/unix/
    # https://github.com/NixOS/nixpkgs/blob/master/pkgs/os-specific/linux/nvidia-x11/default.nix
    # package = config.boot.kernelPackages.nvidiaPackages.production;
    package = config.boot.kernelPackages.nvidiaPackages.latest;
    # package = config.boot.kernelPackages.nvidiaPackages.beta;

    # Nvidia PRIME
    prime = {
      offload = {
        enable = true;
        enableOffloadCmd = true;
      };
      nvidiaBusId = "PCI:1:0:0";
      intelBusId = "PCI:0:2:0";
    };
  };

  ## auto-gen

  imports = [
    (modulesPath + "/installer/scan/not-detected.nix")
  ];

  boot.initrd.availableKernelModules = [
    "xhci_pci"
    "thunderbolt"
    "vmd"
    "nvme"
    "usb_storage"
    "usbhid"
    "sd_mod"
  ];
  boot.initrd.kernelModules = [ "dm-snapshot" ];
  boot.kernelModules = [ "kvm-intel" ];
  boot.extraModulePackages = [ ];

  # Enables DHCP on each ethernet and wireless interface. In case of scripted networking
  # (the default) this is the recommended approach. When using systemd-networkd it's
  # still possible to use this option, but it's recommended to use it in conjunction
  # with explicit per-interface declarations with `networking.interfaces.<interface>.useDHCP`.
  networking.useDHCP = lib.mkDefault true;
  # networking.interfaces.wlp0s20f3.useDHCP = lib.mkDefault true;

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
  hardware.cpu.intel.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
}
