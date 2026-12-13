#!/usr/bin/env python3
"""Collect one opt-in Android predictive back trace. No installation or settings changes."""
from __future__ import annotations
import argparse
from datetime import datetime
import json
import math
from pathlib import Path
import re
import struct
import subprocess
import time


def percentiles(samples):
    ordered = sorted(samples)
    if not ordered:
        return {}
    return {f'p{n}': round(ordered[math.ceil(len(ordered) * n / 100) - 1] / 1000, 3)
            for n in (50, 90, 99, 100)}


def summarize(rows, hz):
    budget = 1_000_000 / hz
    return {
        'frames': len(rows),
        'budget_ms': round(budget / 1000, 3),
        'build_ms': percentiles([r[1] for r in rows]),
        'raster_ms': percentiles([r[2] for r in rows]),
        'total_span_ms': percentiles([r[3] for r in rows]),
        'over_build_or_raster_budget': sum(max(r[1], r[2]) > budget for r in rows),
        'note': ('Flutter FrameTiming; not an OS jank verdict. Verify the refresh rate and use a profile build.'
                 if rows else 'No probe frames. No performance conclusion is possible.'),
    }


def parse_frames(log):
    frames = {}
    for line in log.splitlines():
        m = re.search(r'\bPILI_FRAME (\d+) (\d+) (\d+) (\d+)\b', line)
        if m:
            values = list(map(int,m.groups()))
            frames[values[0]] = values
    return list(frames.values())


def path_for_gesture(width, height, side, cancel):
    near = 2 if side == 'left' else width - 3
    sign = 1 if side == 'left' else -1
    amplitude = min(width * .32, height * .32) if cancel else width * .72
    y = round(height * .54)
    samples = [0, .18, .36, .58, .74, 1]
    if cancel:
        samples += [.81, .55, .27, .08, .01]
    points = [(max(0,min(width-1,near+sign*round(amplitude*s))), y) for s in samples]
    return [('DOWN', *points[0]), *(('MOVE', *p) for p in points[1:]), ('UP', *points[-1])]


def self_test():
    for side in ['left', 'right']:
        for cancel in [False, True]:
            points = path_for_gesture(1080, 2400, side, cancel)
            assert all(0 <= x < 1080 and 0 < y < 2400 for _, x, y in points)
            assert points[0][0] == 'DOWN' and points[-1][0] == 'UP'
            assert (abs(points[0][1]-points[-1][1]) < 5) == cancel
    rows = parse_frames('I/flutter: PILI_FRAME 2 3000 4000 7500\nignore\nPILI_FRAME 3 18000 800 19000\n')
    stats = summarize(rows, 60)
    assert stats['over_build_or_raster_budget'] == 1
    assert stats['raster_ms']['p50'] == .8
    assert summarize([], 120)['frames'] == 0
    print('PASS: trace parser, percentiles, both edges and cancel/commit input paths (host only).')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--serial', help='adb device serial; omitted only for exactly one device')
    parser.add_argument('--package', default='com.example.piliplus.debug')
    parser.add_argument('--name', default='feed', help='entry point, e.g. feed, search, fav, history')
    parser.add_argument('--tap',type=int,nargs=2,metavar=('X','Y'), help='tap the already visible video cover')
    parser.add_argument('--edge', default='left',choices=['left','right'])
    parser.add_argument('--delay',type=float,default=2.5, help='seconds to wait for target view')
    parser.add_argument('--hz', type=float, default=60)
    parser.add_argument('--out', type=Path, default=Path('prism-device-runs'))
    parser.add_argument('--record', action='store_true',help='also record up to 35 seconds of the current screen; affects timings')
    parser.add_argument('--run', action='store_true', help='confirm injecting gestures and saving screenshots of the foreground app')
    parser.add_argument('--self-test', action='store_true')
    args=parser.parse_args()
    if args.self_test:
        return self_test()
    if not args.run:
        parser.error('Prepare a non-sensitive, foreground test screen, then specify --run.')
    if not re.fullmatch(r'[A-Za-z0-9_]+(?:\.[A-Za-z0-9_]+)+',args.package):
        parser.error('Invalid package name')
    if not re.fullmatch(r'[\w-]{1,64}',args.name) or not 10 <= args.hz <= 500 or not 0 <= args.delay <= 60:
        parser.error('Check --name, --hz and --delay.')
    adb=['adb'] + (['-s', args.serial] if args.serial else [])
    def command(*args, binary=False, timeout=30):
        result=subprocess.run(adb+list(args), check=True,capture_output=True,timeout=timeout)
        return result.stdout if binary else result.stdout.decode('utf-8','replace').strip()
    def shell(*args):
        return command('shell',*map(str,args))
    def foreground():
        lines=shell('dumpsys','window','windows').splitlines()
        if not any(('mCurrentFocus=' in line or 'mFocusedApp=' in line) and
                   args.package+'/' in line for line in lines):
            # Newer Android builds may omit the focus when requesting only windows.
            if not any('mCurrentFocus=' in line and args.package+'/' in line
                       for line in shell('dumpsys','window').splitlines()):
                raise SystemExit('App is not in the foreground; stopped without further gestures.')
    if command('get-state')!='device':
        raise SystemExit('One authorized Android device required')
    sdk=int(shell('getprop','ro.build.version.sdk'))
    mode=shell('settings','get','secure','navigation_mode')
    if sdk < 34 or mode not in ('2','null',''):
        raise SystemExit(f'Need Android API 34+ gesture navigation; found API {sdk}, mode={mode}. No settings were changed.')
    foreground()
    stamp=datetime.now().strftime('%Y%m%d-%H%M%S-%f')
    output=args.out/(stamp+'-'+args.name+'-'+args.edge)
    output.mkdir(parents=True,exist_ok=False)
    def capture(name):
        foreground()
        png=command('exec-out','screencap','-p',binary=True)
        if not png.startswith(b'\x89PNG\r\n\x1a\n'):
            raise RuntimeError('No PNG returned by screencap')
        (output/(name+'.png')).write_bytes(png)
        return struct.unpack('>II',png[16:24])
    width,height=capture('01-origin')
    if args.tap and not (0 < args.tap[0] < width and 0 < args.tap[1] < height):
        parser.error('Card tap outside screenshot')
    pid=shell('pidof', args.package).split()[0]
    if not pid.isdecimal():
        raise SystemExit('Expected numeric foreground pid')
    def get_rows():
        # Discard everything except the opt-in numeric frame lines.
        return parse_frames(command('logcat','--pid='+pid,'-d','-v','raw','flutter:I','*:S'))
    before={r[0] for r in get_rows()}
    rec=None
    remote='/sdcard/Download/pili-motion-'+stamp+'.mp4'
    if args.record:
        rec=subprocess.Popen(adb+['shell','screenrecord','--time-limit','35',remote],
                             stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
        time.sleep(.6)
    try:
        if args.tap:
            foreground()
            shell('input','tap',*args.tap)
        time.sleep(args.delay)
        width,height=capture('02-target')
        for cancel in (True,False):
            foreground()
            kind='03-cancel' if cancel else '04-commit'
            points=path_for_gesture(width,height,args.edge,cancel)
            down=False
            try:
                for step,(action,x,y) in enumerate(points):
                    shell('input','touchscreen','motionevent',action,x,y)
                    down=action!='UP'
                    if step==4:
                        capture(kind+'-mid')
                    time.sleep(.024)
            finally:
                if down:
                    shell('input','touchscreen','motionevent','CANCEL',x,y)
            time.sleep(.75)
            capture(kind+'-settled')
        time.sleep(1.3)
        rows=[r for r in get_rows() if r[0] not in before]
        report={'entry':args.name,'edge':args.edge,'api':sdk,'navigation_mode':mode,'screen':[width,height],
                'assumed_hz':args.hz,'recording':args.record,'timing':summarize(rows,args.hz),
                'verdict':'MANUAL REVIEW: compare origin, cancel, and commit; gesture support is not inferred from ADB return codes.'}
        (output/'frame-times-us.json').write_text(json.dumps(rows)+'\n')
        (output/'report.json').write_text(json.dumps(report,indent=2)+'\n')
        print(json.dumps(report,indent=2))
    finally:
        if rec is not None:
            rec.wait(timeout=42)
            if rec.returncode==0:
                command('pull',remote,str(output/'screen.mp4'),timeout=120)
                shell('rm',remote)
    print('Keep captures private; redact user data before sharing.',output)


if __name__=='__main__':
    main()
