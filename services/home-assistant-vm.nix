# Home Assistant OS in a QEMU VM, bridged onto the LAN so it can discover and
# advertise devices (mDNS, HomeKit, ESPHome) like any other host there.
#
# State lives in /var/lib/home-assistant-vm. To reach the VM's console:
#   sudo nc -U /var/lib/home-assistant-vm/console.sock
{ pkgs, ... }:

let
  qemu = pkgs.qemu;
  stateDir = "/var/lib/home-assistant-vm";

  # The host interface the VM bridges onto. en1 is Wi-Fi; change this to en0
  # if the Mac moves to Ethernet.
  hostInterface = "en1";

  # A fixed MAC address, so the router gives the VM the same IP every boot.
  macAddress = "52:54:00:79:22:6f";

  # Seeds the disk the first time the VM starts. HAOS updates itself in place
  # after that, so changing this does nothing to an existing VM.
  seedImage = pkgs.fetchurl {
    url = "https://github.com/home-assistant/operating-system/releases/download/18.4/haos_generic-aarch64-18.4.qcow2.xz";
    hash = "sha256-FhbdNoVCWR97FE/Esh+uUcjR0jtFRaWzkEAR0R7XJKM=";
  };

  start = pkgs.writeShellScript "home-assistant-vm" ''
    set -euo pipefail
    umask 077
    mkdir -p ${stateDir}
    cd ${stateDir}

    if [ ! -e disk.qcow2 ]; then
      ${pkgs.xz}/bin/xz -dc ${seedImage} > disk.qcow2.tmp
      mv disk.qcow2.tmp disk.qcow2
    fi
    if [ ! -e efi-vars.fd ]; then
      cp ${qemu}/share/qemu/edk2-arm-vars.fd efi-vars.fd.tmp
      chmod 600 efi-vars.fd.tmp
      mv efi-vars.fd.tmp efi-vars.fd
    fi

    # bootindex pins the disk as the first boot device. Without it, the
    # firmware falls back to network boot whenever the device layout changes
    # under the boot entry it saved.
    ${qemu}/bin/qemu-system-aarch64 \
      -name home-assistant \
      -machine virt -accel hvf -cpu host -smp 4 -m 4096 \
      -drive if=pflash,format=raw,readonly=on,file=${qemu}/share/qemu/edk2-aarch64-code.fd \
      -drive if=pflash,format=raw,file=efi-vars.fd \
      -drive if=none,id=disk,format=qcow2,file=disk.qcow2,discard=unmap \
      -device virtio-blk-pci,drive=disk,bootindex=0 \
      -netdev vmnet-bridged,id=lan,ifname=${hostInterface} \
      -device virtio-net-pci,netdev=lan,mac=${macAddress} \
      -device virtio-rng-pci \
      -device virtio-serial-pci \
      -chardev socket,id=qga,path=qga.sock,server=on,wait=off \
      -device virtserialport,chardev=qga,name=org.qemu.guest_agent.0 \
      -chardev socket,id=console,path=console.sock,server=on,wait=off,logfile=console.log \
      -serial chardev:console \
      -monitor unix:monitor.sock,server=on,wait=off \
      -display none &
    qemu=$!

    # launchd stops the daemon with SIGTERM, which would make QEMU cut the
    # VM's power. Ask HAOS to shut down through its guest agent instead (it
    # ignores the ACPI power button) and wait for QEMU to exit. ExitTimeOut
    # below bounds how long that can take. nc has to hold the connection
    # open for a moment, or the request is dropped before the guest reads it.
    shutdown() {
      {
        echo '{"execute":"guest-shutdown","arguments":{"mode":"powerdown"}}'
        /bin/sleep 5
      } | /usr/bin/nc -U qga.sock >/dev/null || true
      wait "$qemu"
    }
    trap shutdown TERM INT

    wait "$qemu"
  '';
in
{
  launchd.daemons.home-assistant-vm = {
    command = "${start}";
    serviceConfig = {
      RunAtLoad = true;
      # Restart QEMU if it crashes, but not after HAOS shuts itself down.
      KeepAlive.SuccessfulExit = false;
      ExitTimeOut = 120;
      StandardOutPath = "/var/log/home-assistant-vm.log";
      StandardErrorPath = "/var/log/home-assistant-vm.log";
    };
  };
}
