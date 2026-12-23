#!/usr/bin/env bash
# Keyword: ntfs-dirty
#
# Resume the "Windows C: partition won't mount on Linux" session after a
# reboot. Sessions live in ~/.local/share/opencode/opencode.db and survive
# reboots, so this reattaches to the exact conversation.
#
#   bash /home/yggdrasil124/Work/windows-mount-session/resume.sh
#
# Or just open opencode in /home/yggdrasil124/Work and say: ntfs-dirty
#
# If the database is ever lost, the full transcript is also saved as
# session-backup.json next to this script and can be re-imported with:
#   opencode import /home/yggdrasil124/Work/windows-mount-session/session-backup.json
set -euo pipefail

SESSION_ID="ses_f0d71ea43ffeX5JJ4G2lDh1c2C"
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

cd "$DIR"
echo "Resuming session $SESSION_ID in $DIR (keyword: ntfs-dirty)"
exec opencode --session "$SESSION_ID"