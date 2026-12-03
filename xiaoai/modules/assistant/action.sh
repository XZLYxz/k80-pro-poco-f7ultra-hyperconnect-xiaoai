#!/system/bin/sh
MODDIR=${0%/*}
touch "$MODDIR/disable"
sh "$MODDIR/restore.sh"
echo DISABLED_AND_GOOGLE_RESTORED > "$MODDIR/status"
echo 'XiaoAi boot configuration disabled; prior Google role and power-key action restored.'
echo 'The separately approved XiaoAi permissions and display fix are unchanged.'
