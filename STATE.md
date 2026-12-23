# ntfs-dirty — Windows C: partition inaccessible from Linux

**Session:** `ses_f0d71ea43ffeX5JJ4G2lDh1c2C`
**Machine:** GC2607, Omarchy kernel `7.2.5-3-omarchy` (checked 2026-10-01)

Reattach with `bash ~/Work/windows-mount-session/resume.sh`, or start opencode in
`~/Work` and just say **ntfs-dirty**. Transcript fallback:
`opencode import ~/Work/windows-mount-session/session-backup.json`.

## Status: workaround in place, root cause still pending in Windows

### Done (verified 2026-10-01)
- Root cause identified: `/dev/nvme0n1p3` (Windows C:, UUID `A6147D21147CF5A1`) has
  NTFS `VOLUME_FLAG_DIRTY` set, so ntfs3 refuses to mount it:
  `ntfs3(nvme0n1p3): volume is dirty and "force" flag is not set!`
  Cause is Windows Fast Startup / hibernation — `hiberfil.sys` is present on the volume.
- Verified in kernel source (`fs/ntfs3/super.c:1430`) that the dirty-volume check is
  skipped for read-only mounts, so `ro` is safe on a dirty volume. `-o force` is NOT safe
  (it clears the dirty flag on disk and mounts rw).
- Added to `/etc/fstab` (line 11), `systemctl daemon-reload` run:
  ```
  UUID=A6147D21147CF5A1 /mnt/windows-c ntfs3 ro,uid=1000,gid=1000,nofail,x-systemd.automount 0 0
  ```
- Verified: `findmnt --verify --fstab` → 0 errors (2 warnings are the pre-existing
  swapfile ones); `mnt-windows\x2dc.automount` loads and mounts on access; files show as
  owned by `yggdrasil124` (uid 1000); write correctly refused. Mounts appear in the file manager.

### Pending (needs Windows, Administrator Command Prompt)
```
chkdsk C: /f /x
powercfg /h off
shutdown /s /t 0
```
Then flip `ro` → `rw` in the fstab line and re-verify:
```
findmnt --verify --fstab && findmnt /mnt/windows-c
sudo systemctl daemon-reload
```

### Notes / constraints
- `sudo -n` does not work on this machine; root work must be handed to the user as a
  single command (see `gc2607-session/sudo-nopasswd.sh`).
- Do **not** use `-o force` or `ntfs-3g` read-write on this volume before `chkdsk` has run.
- A previous session (`ses_f12bac48dffebMK2KkxjF1AvLO`, 2026-09-29, "Fixing Dual-Boot File
  Access Error") reached the same diagnosis but never applied a fix.
- Other NTFS partitions are healthy: `nvme0n1p4` mounts rw fine via ntfs3.