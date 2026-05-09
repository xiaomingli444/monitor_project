# #!/bin/sh

# # Basic WiFi bootstrap for i.MX6ULL target.
# # It is safe to run multiple times.

# IFACE="${WIFI_IFACE:-wlan0}"
# WPA_CONF="${WPA_CONF:-/etc/wpa_supplicant.conf}"

# log() {
#     echo "[start_wifi] $*"
# }

# have_cmd() {
#     command -v "$1" >/dev/null 2>&1
# }

# iface_exists() {
#     if have_cmd ip; then
#         ip link show "$IFACE" >/dev/null 2>&1
#     else
#         ifconfig "$IFACE" >/dev/null 2>&1
#     fi
# }

# iface_has_ipv4() {
#     if have_cmd ip; then
#         ip -4 addr show dev "$IFACE" 2>/dev/null | grep -q "inet "
#     else
#         ifconfig "$IFACE" 2>/dev/null | grep -q "inet "
#     fi
# }

# bring_up_iface() {
#     if have_cmd ifconfig; then
#         ifconfig "$IFACE" up >/dev/null 2>&1 || true
#     elif have_cmd ip; then
#         ip link set "$IFACE" up >/dev/null 2>&1 || true
#     fi
# }

# start_wpa() {
#     [ -f "$WPA_CONF" ] || return 0
#     have_cmd wpa_supplicant || return 0

#     if have_cmd pidof && pidof wpa_supplicant >/dev/null 2>&1; then
#         return 0
#     fi

#     # Try common drivers for this platform.
#     wpa_supplicant -B -D wext -i "$IFACE" -c "$WPA_CONF" >/dev/null 2>&1 || \
#     wpa_supplicant -B -D nl80211 -i "$IFACE" -c "$WPA_CONF" >/dev/null 2>&1 || true
# }

# start_dhcp() {
#     if have_cmd udhcpc; then
#         udhcpc -b -i "$IFACE" -q >/dev/null 2>&1 || true
#     elif have_cmd dhcpcd; then
#         dhcpcd "$IFACE" >/dev/null 2>&1 || true
#     fi
# }

# if ! iface_exists; then
#     log "interface $IFACE not found, skip"
#     exit 0
# fi

# bring_up_iface

# if iface_has_ipv4; then
#     log "$IFACE already has IPv4"
#     exit 0
# fi

# start_wpa
# start_dhcp

# exit 0




#!/bin/sh

# Basic WiFi bootstrap for i.MX6ULL target.
# It is safe to run multiple times.

IFACE="${WIFI_IFACE:-wlan0}"
WPA_CONF="${WPA_CONF:-/etc/wpa_supplicant.conf}"

log() {
    echo "[start_wifi] $*"
}

have_cmd() {
    command -v "$1" >/dev/null 2>&1
}

iface_exists() {
    if have_cmd ip; then
        ip link show "$IFACE" >/dev/null 2>&1
    else
        ifconfig "$IFACE" >/dev/null 2>&1
    fi
}

iface_has_ipv4() {
    if have_cmd ip; then
        ip -4 addr show dev "$IFACE" 2>/dev/null | grep -q "inet "
    else
        ifconfig "$IFACE" 2>/dev/null | grep -q "inet "
    fi
}

bring_up_iface() {
    if have_cmd ifconfig; then
        ifconfig "$IFACE" up >/dev/null 2>&1 || true
    elif have_cmd ip; then
        ip link set "$IFACE" up >/dev/null 2>&1 || true
    fi
}

start_wpa() {
    [ -f "$WPA_CONF" ] || return 0
    have_cmd wpa_supplicant || return 0

    if have_cmd pidof && pidof wpa_supplicant >/dev/null 2>&1; then
        return 0
    fi

    # Try common drivers for this platform.
    wpa_supplicant -B -D wext -i "$IFACE" -c "$WPA_CONF" >/dev/null 2>&1 || \
    wpa_supplicant -B -D nl80211 -i "$IFACE" -c "$WPA_CONF" >/dev/null 2>&1 || true
}

start_dhcp() {
    if have_cmd udhcpc; then
        udhcpc -b -i "$IFACE" -q >/dev/null 2>&1 || true
    elif have_cmd dhcpcd; then
        dhcpcd "$IFACE" >/dev/null 2>&1 || true
    fi
}

start_replay_api() {
    HTTPD_BIN="/usr/local/monitor/bin/busybox_httpd"
    DOC_ROOT="/usr/local"
    CGI_DIR="/usr/local/cgi-bin"

    [ -x "$HTTPD_BIN" ] || { log "busybox_httpd missing"; return 0; }
    [ -x "$CGI_DIR/folders.cgi" ] || return 0
    [ -x "$CGI_DIR/files.cgi" ] || return 0

    netstat -lnt 2>/dev/null | grep -q ":8080 " && return 0
    "$HTTPD_BIN" httpd -p 8080 -h "$DOC_ROOT" >/dev/null 2>&1 &
}

if ! iface_exists; then
    log "interface $IFACE not found, skip"
    # 即使WiFi接口不存在，也尝试起回放HTTP服务（它不依赖wlan0）
    start_replay_api
    exit 0
fi

bring_up_iface

if iface_has_ipv4; then
    log "$IFACE already has IPv4"
    # 关键：以前这里直接exit，导致HTTP服务不启动
    start_replay_api
    exit 0
fi

start_wpa
start_dhcp
start_replay_api

exit 0
