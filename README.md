# windows-mount-session

Session notes for a Linux/Windows dual-boot issue: Windows C: (NTFS) not mounting because the volume is marked dirty (Fast Startup/hibernation).

## Current state

See [`STATE.md`](STATE.md) for the verified diagnosis and workaround.

Summary:
- Cause: NTFS dirty flag on `/dev/nvme0n1p3` (`A6147D21147CF5A1`)
- Safe Linux workaround: mount read-only with ntfs3
- Real fix (in Windows): `chkdsk C: /f /x`, `powercfg /h off`, shutdown, then remount rw

## Files

- `STATE.md` — diagnosis/status/next steps
- `resume.sh` — helper to reattach the related OpenCode session
- `session-backup.json` — transcript backup

## License

MIT — see [LICENSE](LICENSE).
