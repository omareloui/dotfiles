{pkgs, ...}: {
  # Give the logged-in user access to Espressif (ESP32) USB serial devices.
  # Must sort before 73-seat-late.rules, which turns the uaccess tag into an ACL,
  # so it can't live in extraRules (99-local.rules).
  services.udev.packages = [
    (pkgs.writeTextFile {
      name = "esp-udev-rules";
      destination = "/etc/udev/rules.d/70-esp.rules";
      text = ''
        SUBSYSTEM=="tty", ATTRS{idVendor}=="303a", TAG+="uaccess"
      '';
    })
  ];
}
