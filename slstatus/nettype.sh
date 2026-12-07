#!/bin/sh

IF_WIFI="wlp0s20f3"
IF_ETH="enp0s31f6"

if ip link show "$IF_WIFI" | grep -q "state UP"; then
    echo " WiFi"
elif ip link show "$IF_ETH" | grep -q "state UP"; then
    echo " Eth"
elif ip a | grep -q tun0; then
    echo "🔐 VPN"
else
    echo " NoNet"
fi

