#!/usr/bin/env python3
"""Deterministic static coverage inventory; this is not a device test."""
from __future__ import annotations
from collections import Counter, defaultdict
from pathlib import Path
import argparse
import re

ROOT = Path(__file__).resolve().parents[1]
REPORT = ROOT / "docs/prism/COVERAGE.zh-CN.md"
LIB = ROOT / "lib"
IGNORE = ("/grpc/bilibili/", "/scripts/", "/common/prism/", ".g.dart")
MASK = re.compile(
    r"""//[^\n]*|/\*.*?\*/|r?'''[\s\S]*?'''|r?\x22\x22\x22[\s\S]*?\x22\x22\x22|r?'(?:[^'\\]|\\.)*?'|r?"(?:[^"\\]|\\.)*?" """.strip(),
    re.S,
)
COMPONENT = re.compile(
    r"(?<![\w.])((?:Pili(?:BackOverlay|Tabs|Fab|LinearProgress|Activity|Hint|RadioTile|Expansion|PageSurface|AppBar|Card|ListTile|SwitchListTile|CheckboxListTile|Divider|Dialog|Alert|Choices|MenuButton|MenuItem|TextField|Navigation|Sidebar|LocalTheme|PrismHost|Button|IconButton|Press|Switch|Checkbox|Slider)|SimpleScaffold|VideoPress|VideoArtwork|PlayerPoster|piliTextFormField|showPili(?:Dialog|Sheet|Menu)|prism\.(?:DecorationListItem|generateSection|generateSliverSection|SegmentedControl|Surface))(?:\.\w+)?)(?:<[^()\n]*?>)?\s*\("
)
ROUTE = re.compile(r"\bGetPage\(\s*name:\s*'([^']+)',\s*page:\s*\(\)\s*=>\s*(?:const\s+)?(\w+)\(")
CLASS = re.compile(r"\bclass\s+(\w+)\s+extends\s+[A-Za-z]\w*")
IMPERATIVE = re.compile(r"\bPiliRoute(?:\.open)?(?:<[^()\n]*?>)?\s*\(")
GUARD = re.compile(r"\b(popScope|PopScope|addLocalHistoryEntry)(?:<[^()\n]*?>)?\s*\(")
EXTERNAL = re.compile(
    r"(?<![.\w])(AlertDialog|Dialog|SimpleDialog|ListTile|AppBar|Switch|Checkbox|CheckboxListTile|SwitchListTile|IconButton|FilledButton|TextButton|OutlinedButton|ElevatedButton|InkWell|TextField|TextFormField|PopupMenuButton|PopupMenuItem|TabBar|FloatingActionButton|showDialog|showModalBottomSheet|showMenu|WillPopScope|MaterialPageRoute|CupertinoPageRoute|Get\.to)(?:<[^()\n]*?>)?\s*\("
)
GUARDS = {
    'pages/main/view.dart': '非首页提交时回首个 Tab；首页或直接退出交还 Android；旧平台保留原回退。',
    'pages/video/view.dart': '播放器锁定、桌面小窗、全屏及方向限制优先；正常页回源卡。',
    'pages/live_room/view.dart': '直播锁定、小窗和全屏；正常直播页回源。',
    'pages/webview/view.dart': '优先网页历史；无历史才退路由。异步历史变化需设备复核。',
    'common/widgets/scaffold/mini_scaffold.dart': '当前 ModalRoute 的 LocalHistoryEntry 先收起嵌入面板。',
}

def clean(text: str) -> str:
    return MASK.sub(lambda x: re.sub(r"[^\n]", " ", x[0]), text)


def scan() -> str:
    classes = defaultdict(list)
    rows, guards, opens, cards, residue = [], [], [], [], []
    totals, files = Counter(), Counter()
    sources = {}
    for f in sorted(LIB.rglob('*.dart')):
        if any(part in f.as_posix() for part in IGNORE):
            continue
        path = f.relative_to(LIB).as_posix()
        text = f.read_text(encoding='utf-8')
        src = clean(text)
        sources[path] = src
        for key in CLASS.findall(src):
            classes[key].append(path)
        line = lambda m: src.count('\n', 0, m.start()) + 1
        counts = Counter(COMPONENT.findall(src))
        if counts:
            files[path] = sum(counts.values())
            totals.update(counts)
            rows.append(f'| `{path}` | {files[path]} | ' +
                        '、'.join(f'{k} × {n}' for k, n in sorted(counts.items())) + ' |')
        for m in GUARD.finditer(src):
            action = GUARDS.get(path, '多选模式下仅提交才退出选择，已成功 pop 不再二次处理。')
            guards.append(f'| `{path}:{line(m)}` | {m[1]} | {action} |')
        for m in IMPERATIVE.finditer(src):
            snippet = re.sub(r'\s+', ' ', text[m.end():m.end()+245]).strip()
            target = re.search(r'(?:const )?\b([A-Z]\w+)\s*\(', snippet)
            hint = target[1] if target else '动态构造'
            opens.append(f'| `{path}:{line(m)}` | {hint} | PiliRoute |')
        for m in re.finditer(r'\bVideoPress\s*\(', src):
            snippet = src[m.end():m.end()+325]
            identity = re.search(r'identity:\s*([^,\\\n]{1,65})', snippet)
            token = identity[1].strip() if identity else '由调用点传入'
            proof = '真实卡片 Widget 双向验证' if path in (
                'common/widgets/video_card/video_card_h.dart',
                'common/widgets/video_card/video_card_v.dart',
                'pages/history/widgets/item.dart') else '共享实现；静态挂点'
            cards.append(f'| `{path}:{line(m)}` | `{token}` | {proof} |')
        if not path.startswith(('common/widgets/flutter/', 'models/', 'models_new/')):
            for m in EXTERNAL.finditer(src):
                residue.append(f'| `{path}:{line(m)}` | `{m[1]}` |')

    routes = (LIB/'router/app_pages.dart').read_text(encoding='utf-8')
    pages = ROUTE.findall(routes)
    if len(pages) != len(re.findall(r'\bGetPage\s*\(',clean(routes))):
        raise SystemExit('Adjust the route parser for the new registration shape.')
    if len({n for n,_ in pages}) != len(pages):
        raise SystemExit('Duplicate named route')
    route_rows = []
    for name, cls in pages:
        candidates = classes.get(cls, [])
        if not candidates:
            raise SystemExit('Missing named route widget: ' + cls)
        target = candidates[0]
        if len(candidates)>1:
            matching = [p for p in candidates if 'package:PiliPlus/'+p in routes]
            target = matching[0] if len(matching)==1 else target
        count = files[target]
        status = '离线 Widget 实测' if cls in ('SettingPage','LoginPage','SearchPage','HistoryPage') else '源码映射'
        if name == '/videoV':
            status = '卡片入口 + 首帧夹具；真播放待测'
        route_rows.append(f'| `{name}` | {cls} | `{target}` | {count or "继承 / 子组件"} | {status} |')

    namespaces = sorted({k.split('.')[0] for k in totals})
    table = [
        '# Prism UI 接入清单（代码生成）', '',
        '在根目录运行 `python3 tool/prism_coverage.py --check` 核对。所有文件路径相对于 `lib/`。', '',
        f'命名路由 {len(pages)} 个，手动建栈 {len(opens)} 处；返回拦截 / 本地历史 {len(guards)} 处；'
        f'视频按压接入 {len(cards)} 处；共享 UI、容器和转场挂点共 {sum(totals.values())} 处，分布在 {len(files)} 个文件。',
        '',
        '统计扫描注释、字符串以外的显式调用，排除生成代码、SDK 脚本、共享层声明和第三方源码。'
        '一个挂点可能被数十个列表复用；同一页也可能有多个挂点。数量不等同于页面数或验证率。'
        '路由页列只计入口源文件，标为「继承 / 子组件」的页面依赖父类、子组件或根主题。'
        '所有命名路由均走 PiliRoute.generate；表中的手动构造目标是源码提示，以调用位置为准。'
        '静态覆盖不代表登录、网络、真实解码、横屏及硬件返回逐项通过。', '',
        '## 命名路由', '', '| 路径 | Widget | 页面文件 | 直接挂点 | 验证口径 |', '|---|---|---|---:|---|',
        *route_rows, '', '## 手动路由', '', '| 调用位置 | 首个可见构造器 | 路由实现 |', '|---|---|---|', *opens,
        '', '## 返回拦截与本地历史', '',
        '| 源码 | 方式 | 提交动作 |','|---|---|---|', *guards, '',
        '另有全局导航观察器、SmartDialog 的返回策略和系统预测性手势分派，详见验收说明。', '',
        '## 视频卡片、直播与关联入口', '',
        '| 源码 | 绑定身份 | 证据 |', '|---|---|---|', *cards, '',
        '## 直接调用旧控件的复核清单', '',
        '检查业务侧常规 AppBar、对话框、表单、按钮、行项、TabBar、旧返回 API 及页面路由。'
        '不把 WebView、原生播放器、Scaffold 键盘 / 抽屉托管、手势识别器、定制富文本编辑器、'
        'Material 透明承载层和仅在适配器内部使用的 Flutter 机制计为旧控件。', '',
        '| 调用位置 | 构造器 |', '|---|---|', *(residue or ['| 无直接匹配 | — |']), '',
        '## 组件按文件分布', '', '、'.join(namespaces), '',
        '| 文件 | 挂点 | 调用 |', '|---|---:|---|', *rows, '',
    ]
    print(f'routes={len(pages)} manual={len(opens)} guards={len(guards)} card_sites={len(cards)} '
          f'ui_sites={sum(totals.values())} files={len(files)} legacy_candidates={len(residue)}')
    if len(cards) < 42 or len(guards) < 13:
        raise SystemExit('Missing card integration or back guard; review before updating the inventory.')
    return '\n'.join(table)


if __name__ == '__main__':
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument('--check', action='store_true')
    args = cli.parse_args()
    output = scan()
    if args.check:
        if REPORT.read_text(encoding='utf-8') != output:
            raise SystemExit('Outdated coverage: run python3 tool/prism_coverage.py')
    else:
        REPORT.parent.mkdir(parents=True,exist_ok=True)
        REPORT.write_text(output, encoding='utf-8')
