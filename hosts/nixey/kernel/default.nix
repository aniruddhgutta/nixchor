{
  pkgs,
  ...
}:

let
  stock = pkgs.linuxPackages_6_12.kernel;
  llvm = pkgs.llvmPackages.override {
    bootBintools = null;
    bootBintoolsNoLibc = null;
  };

  kfw = pkgs.runCommand "kfw" { } ''
    o=$out/firmware-extra
    fw=${pkgs.linux-firmware}/lib/firmware
    sof=${pkgs.sof-firmware}/lib/firmware/intel
    mkdir -p $o/intel/sof-ipc4/arl $o/intel/sof-ace-tplg $o/intel-ucode $o/i915
    cp $fw/iwlwifi-gl-c0-fm-c0-92.ucode $fw/iwlwifi-gl-c0-fm-c0.pnvm $o/
    cp $fw/intel/ibt-0291-0291.sfi $fw/intel/ibt-0291-0291.ddc $o/intel/
    cp $sof/sof-ipc4/arl/sof-arl.ri $o/intel/sof-ipc4/arl/
    cp $sof/sof-ace-tplg/sof-hda-generic-2ch.tplg $o/intel/sof-ace-tplg/
    cp $fw/i915/mtl_dmc.bin $fw/i915/mtl_gsc_1.bin $fw/i915/mtl_guc_70.bin $fw/i915/mtl_huc_gsc.bin $o/i915/
    cp ${pkgs.wireless-regdb}/lib/firmware/regulatory.db* $o/
    cp ${pkgs.microcode-intel.src}/intel-ucode/06-c5-02 $o/intel-ucode/
  '';

  initramfsList = pkgs.writeText "initramfs.list" ''
    dir /dev 0755 0 0
    nod /dev/console 0600 0 0 c 5 1
    dir /root 0700 0 0
    dir /kernel 0755 0 0
    dir /kernel/firmware 0755 0 0
    dir /kernel/firmware/acpi 0755 0 0
    file /kernel/firmware/acpi/xh.aml ${./xh.aml} 0644 0 0
  '';

  kernel =
    ((pkgs.linuxManualConfig.override { stdenv = llvm.stdenv; }) {
      inherit (stock) version src modDirVersion;
      configfile = ./config;
    }).overrideAttrs
      (o: {
        postPatch = (o.postPatch or "") + "cp -r ${kfw}/firmware-extra firmware-extra\n";
        postConfigure = (o.postConfigure or "") + "cp ${initramfsList} $buildRoot/initramfs.list\n";

        # CONFIG_MODULES=n: stub tree so harmonix's aggregateModules/depmod has a kernel version dir
        postInstall = (o.postInstall or "") + ''
          d=$out/lib/modules/${stock.modDirVersion}
          mkdir -p $d
          touch $d/modules.order $d/modules.builtin $d/modules.builtin.modinfo $d/modules.cer
        '';
      });
in
{
  boot = {
    # custom kernel (initrd-less)
    kernelPackages = pkgs.linuxPackagesFor kernel;
    initrd.enable = false;

    # silent boot to desktop
    kernelParams = [ "quiet" "loglevel=0" "vt.global_cursor_default=0" ];
  };

  # disable modprobe altogether
  programs.modprobe.enable = false;
}
