{
  config,
  pkgs,
  user,
  ...
}: {
  boot = {
    plymouth.enable = true;

    # Follow the latest stable kernel.
    kernelPackages = pkgs.linuxPackages_latest;
    kernelModules = ["kvm-intel"];
    kernelParams = [
      "copytoram"
      "quiet"
      "nvidia.NVreg_EnableGpuFirmware=0"
      # Allow GPU profiling for non-root users.
      "nvidia.NVreg_RestrictProfilingToAdminUsers=0"
    ];

    supportedFilesystems = ["nfs"];

    loader.grub = {
      enable = true;
      device = "nodev";
      enableCryptodisk = true;
      efiSupport = true;

      # Save EFI binary as EFI/BOOT/BOOTX64.EFI. This is not really
      # necessary, but this way the system can boot even if NVRAM entries get
      # wiped for whatever reason: just boot from removable device as usual.
      efiInstallAsRemovable = true;

      # Lately the initial ram disk has grown quite a bit.
      # Maybe some kernel module that is included transitively is too big?
      configurationLimit = 5;

      useOSProber = false;
      extraEntries = ''
        menuentry 'UEFI Firmware Settings' { fwsetup }
      '';
    };

    initrd = {
      kernelModules = ["nvidia"];
      availableKernelModules = [
        "ahci"
        "nvme"
        "r8169"
        "usb_storage"
        "usbhid"
        "xhci_pci"
      ];
      luks.devices = let
        luksDev = ctrl: {
          device = "/dev/nvme${toString ctrl}n1"; # 2T
          allowDiscards = true;
        };
      in {
        crypta = luksDev 0; # 2T
        cryptb = luksDev 1; # 2T
      };
      clevisLuksAskpass = {
        enable = true;
        useTang = true;
      };
      services.lvm.enable = true;
      network = {
        flushBeforeStage2 = true;
        ssh = {
          enable = true;
          port = 2222;
          hostKeys = ["/etc/secrets/initrd/ssh_host_mldsa44_ed25519_key"];
          authorizedKeys = config.users.users.${user.username}.openssh.authorizedKeys.keys;
          extraConfig = ''
            DisableForwarding yes
            ForceCommand /bin/systemd-tty-ask-password-agent --watch
          '';
        };
      };
      systemd.network = {
        enable = true;
        networks."10-enp7s0" = {
          matchConfig.Name = "enp7s0";
          networkConfig.DHCP = "ipv4";
        };
      };
    };
    tmp = {
      useTmpfs = true;
      cleanOnBoot = true;
      tmpfsSize = "24G";
    };
  };
}
