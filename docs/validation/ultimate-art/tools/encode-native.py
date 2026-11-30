#!/usr/bin/env python3
import hashlib
import json
from pathlib import Path
import subprocess
import sys

from PIL import Image

role = sys.argv[1]
raw, paired, out = map(Path, sys.argv[2:])
data = json.loads((raw / 'movie-frames.json').read_text())
source = raw / 'frames.rgb'
if data['count'] != 123 or source.stat().st_size != 360*640*3*data['count']:
    raise ValueError('Expected exactly 123 native 360x640 RGB frames')
matched = {}
post = 'follow' if role == 'archer' else 'strike'
poster = out / (role + '-poster.webp')
with source.open('rb') as f:
    for stage, sample in data['stages'].items():
        ix = sample['frame']
        f.seek(ix*360*640*3)
        native = f.read(360*640*3)
        with Image.open(paired / (stage + '.png')) as frame:
            matched[stage] = native == frame.convert('RGB').tobytes()
        if stage == post:
            Image.frombytes('RGB', (360,640), native).save(poster, lossless=True, method=4, exact=True)
            with Image.open(poster) as decoded:
                if decoded.convert('RGB').tobytes() != native:
                    raise ValueError('poster encoding changed native RGB')
            data['poster'] = {'phase':stage,'frame':ix,'t':sample['t'],'rgb_sha256':hashlib.sha256(native).hexdigest()}
data['paired_native_rgb_identical'] = matched
data['fps'] = 60
data['width'], data['height'] = 360, 640
mp4 = out / (role + '.mp4')
subprocess.run(['ffmpeg','-y','-loglevel','error','-f','rawvideo','-pixel_format','rgb24','-video_size','360x640','-framerate','60','-i',str(source),'-an','-vf','setsar=1','-c:v','libx264','-preset','fast','-crf','19','-pix_fmt','yuv420p','-g','60','-movflags','+faststart',str(mp4)], check=True)
check = subprocess.check_output(['ffprobe','-v','error','-select_streams','v:0','-count_frames','-show_entries','stream=width,height,avg_frame_rate,pix_fmt,codec_name,nb_read_frames','-of','json',str(mp4)])
stream = json.loads(check)['streams'][0]
if (stream['width'],stream['height'],stream['avg_frame_rate'],stream['pix_fmt'],stream['nb_read_frames']) != (360,640,'60/1','yuv420p','123'):
    raise ValueError(stream)
data['encoded'] = stream
(out/(role+'-movie.json')).write_text(json.dumps(data,indent=2)+'\n')
print(f'{role}: {mp4.stat().st_size:,} bytes, native RGB identical {sum(matched.values())}/{len(matched)}, real {post} t{data["poster"]["t"]:+d}, frame {data["poster"]["frame"]} of 123')
