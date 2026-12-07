#!/bin/sh
# 通用 PON 认证参数自动备份与 sysupgrade 防丢保护脚本

PON_CONF="/etc/config/pon"
BACKUP_FILE="/etc/pon_backup.uci"
INFO_FILE="/etc/pon_info.txt"
SYSUPGRADE_CONF="/etc/sysupgrade.conf"

if [ ! -f "$PON_CONF" ]; then
    echo "[ERROR] 找不到 $PON_CONF，未检测到 PON 配置！" >&2
    exit 1
fi

MODE=$(uci -q get pon.line0.mode || true)
SN=$(uci -q get pon.line0.serial_number || true)
REG_ID=$(uci -q get pon.line0.registration_id || true)
VENDOR=$(uci -q get pon.line0_omci.vendor_id || uci -q get pon.line0_oam.vendor_id || true)
HW_VER=$(uci -q get pon.line0_omci.hardware_version || uci -q get pon.line0_oam.hardware_version || true)
EQ_ID=$(uci -q get pon.line0_omci.equipment_id || uci -q get pon.line0_oam.equipment_id || true)
OMCI_LOID=$(uci -q get pon.line0_omci.loid || true)
OAM_LOID=$(uci -q get pon.line0_oam.loid || true)
OAM_PAD=$(uci -q get pon.line0_oam.loid_padding || true)
MAC_OVR=$(uci -q get pon.line0.mac_address || true)

cp -f "$PON_CONF" "$BACKUP_FILE"
chmod 600 "$BACKUP_FILE"

cat << INFO > "$INFO_FILE"
# PON 认证参数备忘录
# 导出时间: $(date '+%Y-%m-%d %H:%M:%S')
PON_MODE=${MODE}
SERIAL_NUMBER=${SN}
REGISTRATION_ID=${REG_ID}
VENDOR_ID=${VENDOR}
HARDWARE_VERSION=${HW_VER}
EQUIPMENT_ID=${EQ_ID}
OMCI_LOID=${OMCI_LOID}
OAM_LOID=${OAM_LOID}
OAM_LOID_PADDING=${OAM_PAD}
MAC_OVERRIDE=${MAC_OVR}
BACKUP_SHA256=$(sha256sum "$BACKUP_FILE" | awk '{print $1}')
INFO

for path in \
    "$PON_CONF" \
    "$BACKUP_FILE" \
    "$INFO_FILE" \
    "/usr/sbin/backup-pon.sh" \
    "/usr/sbin/restore-pon.sh" \
    "/etc/config/dae" \
    "/etc/dae" \
    "/etc/config/nikki" \
    "/etc/nikki" \
    "/etc/honk" \
    "/etc/config/honk"; do
    if ! grep -qxF "$path" "$SYSUPGRADE_CONF" 2>/dev/null; then
        echo "$path" >> "$SYSUPGRADE_CONF"
    fi
done

logger -t pon-backup "PON parameters backed up to $BACKUP_FILE"
exit 0
