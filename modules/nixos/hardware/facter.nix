{
  hardware.facter.detected = {
    # NetworkManager does it
    dhcp.enable = false;

    # Loading the GPU driver in the initrd slows the boot by a second
    boot.graphics.kernelModules = [ ];
  };
}
