#!/usr/bin/env bash

set -e

SRC1="main.asm"
SRC2="util.asm"
SRC3="sound.asm"
SRC4="pcm.asm"
OBJ1="main.o"
OBJ2="util.o"
OBJ3="sound.o"
OBJ4="pcm.o"
OUT="321ah"
NASM="nasm"
LD="ld"
NFLAGS="-felf64"

# Get speakers PCM device
pcm_file="/proc/asound/pcm"

while IFS= read -r line || [[ -n "$line" ]]; do
    if [[ "$line" =~ "playback" ]]; then
        if [[ "$line" =~ "HDMI" ]]; then
            continue
        fi

        # Remove leading zeroes
        card=$(sed 's/^0*\([1-9]\)/\1/;s/^0*$/0/' <<< "${line:0:2}")
        device=$(sed 's/^0*\([1-9]\)/\1/;s/^0*$/0/' <<< "${line:3:2}")
        break
    fi
done < "$pcm_file"


# Find "dev_pcm db ..." in pcm.asdi and replace
match_dev_pcm="dev_pcm db"
replace_dev_pcm="    dev_pcm db \"/dev/snd/pcmC${card}D${device}p\", 0"
sed -i "0,/$match_dev_pcm/{/$match_dev_pcm/c\\$replace_dev_pcm
}" $SRC4


$NASM $NFLAGS -o $OBJ1 $SRC1
$NASM $NFLAGS -o $OBJ2 $SRC2
$NASM $NFLAGS -o $OBJ3 $SRC3
$NASM $NFLAGS -o $OBJ4 $SRC4
$LD $OBJ1 $OBJ2 $OBJ3 $OBJ4 -o $OUT

echo "Success: ./$OUT"

rm *.o
