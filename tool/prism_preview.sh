#!/usr/bin/env bash
# Side-by-side, no interpolation: 180 Flutter test frames per card, 2 loops.
set -euo pipefail
: "${PILI_FONT:?Point PILI_FONT at a local CJK font; it is not redistributed.}"
: "${PILI_SEQUENCE:?Run the card widget tests with PILI_SEQUENCE set first.}"
dest=${1:-PiliPlus-UwU-Prism-preview.mp4}
for key in v01 h0; do
  [[ $(find "$PILI_SEQUENCE" -maxdepth 1 -name "motion-$key-????.png" |wc -l) -eq 180 ]]
done
font="fontfile='$PILI_FONT':fontcolor=white"
phase() {
  printf ",drawtext=%s:fontsize=22:x=24:y=961:fontcolor=0xFFB7C8:text='%s':enable='between(mod(n,180),%d,%d)'" "$font" "$1" "$2" "$3"
}
filters="[0:v]format=rgb24,pad=872:1008:16:78:color=0x18181E[left];[1:v]format=rgb24[right];[left][right]overlay=444:78:format=rgb,drawtext=$font:fontsize=23:x=22:y=25:text='PiliPlus-UwU / Prism UI',drawtext=$font:fontsize=17:x=327:y=29:text='竖卡 · 亮色',drawtext=$font:fontsize=17:x=746:y=29:text='横卡 · 暗色'"
filters+="$(phase '推荐列表' 0 11)$(phase '按压' 12 18)$(phase '展开到播放页' 19 50)$(phase '首帧交接' 51 69)$(phase '左侧拖回' 70 91)$(phase '取消返回' 92 119)$(phase '右侧拖回' 120 142)$(phase '提交并回到原卡' 143 179)"
filters+=",drawtext=$font:fontsize=16:x=220:y=965:text='Flutter Widget 采样 · 离线封面与首帧夹具 · 非真机录屏 · 双循环',format=yuv420p[out]"
ffmpeg -hide_banner -loglevel error -y -threads 2 -filter_complex_threads 2 \
  -stream_loop 1 -framerate 60 -i "$PILI_SEQUENCE/motion-v01-%04d.png" \
  -stream_loop 1 -framerate 60 -i "$PILI_SEQUENCE/motion-h0-%04d.png" \
  -filter_complex "$filters" -map '[out]' -frames:v 360 -c:v libx264 -crf 15 -threads 2 \
  -preset fast -movflags +faststart -an "$dest"
ffprobe -v error -select_streams v:0 -count_frames \
  -show_entries stream=width,height,avg_frame_rate,nb_read_frames,duration -of json "$dest"
