# Periodically rebalance every btrfs filesystem so partially-filled data chunks
# are compacted and space goes back to "unallocated". Without this, btrfs can
# allocate the whole device to data chunks and then fail to grow metadata,
# returning ENOSPC even though `df` still reports free space.
# https://marc.merlins.org/perso/btrfs/post_2014-05-04_Fixing-Btrfs-Filesystem-Full-Problems.html
{
  config,
  lib,
  pkgs,
  ...
}: let
  btrfsMounts = lib.unique (
    lib.mapAttrsToList (_: fs: fs.mountPoint)
    (lib.filterAttrs (_: fs: fs.fsType == "btrfs") config.fileSystems)
  );

  balance = mountPoint: ''
    echo "Balancing ${mountPoint}"
    btrfs balance start -dusage=10 ${lib.escapeShellArg mountPoint}
    btrfs balance start -dusage=50 -musage=50 ${lib.escapeShellArg mountPoint}
  '';
in {
  systemd.services.btrfs-balance = {
    description = "Rebalance btrfs filesystems to reclaim unallocated space";
    path = [pkgs.btrfs-progs];
    serviceConfig = {
      Type = "oneshot";
      Nice = 19;
      IOSchedulingClass = "idle";
    };
    script = lib.concatMapStringsSep "\n" balance btrfsMounts;
  };

  systemd.timers.btrfs-balance = {
    description = "Weekly btrfs balance";
    wantedBy = ["timers.target"];
    timerConfig = {
      OnCalendar = "weekly";
      Persistent = true;
      RandomizedDelaySec = "1h";
    };
  };
}
