#!/bin/bash

vol="$(pactl get-sink-volume @DEFAULT_SINK@ | grep -oP '\d+(?=%)' | head -1)"
mute="$(pactl get-sink-mute @DEFAULT_SINK@ | awk '{print $2}')"

if [ "$mute" == "yes" ]; then
    echo "󰝟 MUTE"
else
    echo "󰕾 ${vol}%"
fi
