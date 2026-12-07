#!/bin/sh
# 通用 PON 认证参数一键恢复脚本

PON_CONF="/etc/config/pon"
BACKUP_FILE="/etc/pon_backup.uci"

if [ ! -f "$BACKUP_FILE" ]; then
    echo "[ERROR] 找不到备份文件 $BACKUP_FILE，无法执行恢复！" >&2
    exit 1
fi

cp -f "$BACKUP_FILE" "$PON_CONF"
chmod 600 "$PON_CONF"

if [ -x /etc/init.d/airoha-pond ]; then
    /etc/init.d/airoha-pond restart >/dev/null 2>&1 || true
elif [ -x /etc/init.d/pon ]; then
    /etc/init.d/pon restart >/dev/null 2>&1 || true
fi

logger -t pon-restore "PON parameters restored from $BACKUP_FILE"
exit 0
