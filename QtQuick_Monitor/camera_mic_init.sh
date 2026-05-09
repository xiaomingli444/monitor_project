#!/bin/sh

# Basic camera + microphone bootstrap for i.MX6ULL target.
# It prepares device nodes used by camera.cpp:
#   /dev/video1 and ALSA capture device hw:0,0

log() {
    echo "[camera_mic_init] $*"
}

have_cmd() {
    command -v "$1" >/dev/null 2>&1
}

load_module() {
    mod="$1"
    if have_cmd modprobe; then
        modprobe "$mod" >/dev/null 2>&1 || true
    fi
}

wait_node() {
    node="$1"
    timeout="$2"
    i=0
    while [ "$i" -lt "$timeout" ]; do
        [ -e "$node" ] && return 0
        i=$((i + 1))
        sleep 1
    done
    return 1
}

# Try to load common USB camera and USB audio modules.
load_module uvcvideo
load_module snd-usb-audio

# Wait for camera node expected by the app.
if ! wait_node /dev/video1 10; then
    if [ -e /dev/video0 ]; then
        log "/dev/video1 not found, only /dev/video0 exists (app currently uses /dev/video1)"
    else
        log "no video device found yet"
    fi
fi

# Wait for ALSA capture node.
i=0
while [ "$i" -lt 10 ]; do
    ls /dev/snd/pcmC*D*c >/dev/null 2>&1 && break
    i=$((i + 1))
    sleep 1
done

# Set a sane capture volume if amixer exists.
if have_cmd amixer; then
    amixer -c 0 sset Capture 80% cap >/dev/null 2>&1 || true
fi

exit 0
