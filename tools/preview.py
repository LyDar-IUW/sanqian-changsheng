#!/usr/bin/env python3
"""生成预览中枢的项目状态快照。

用法： python3 tools/preview.py [--skip-checks]

采集：git 提交、代码统计、内容统计、flutter analyze / test 结果。
合并 preview/roadmap.json 里的人工进度，输出 preview/status.json。
预览页每 10 秒轮询一次该文件，所以它就是「实时」的项目情况。
"""
import json
import os
import re
import subprocess
import sys
import time

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, 'preview', 'status.json')
SKIP = '--skip-checks' in sys.argv


def sh(cmd, cwd=ROOT):
    try:
        return subprocess.run(cmd, cwd=cwd, shell=True, capture_output=True,
                              text=True, timeout=600)
    except Exception as exc:  # noqa: BLE001
        return subprocess.CompletedProcess(cmd, 1, '', str(exc))


def git_info():
    r = sh('git log -1 --pretty=format:%H%x1f%s%x1f%cr')
    if r.returncode != 0 or not r.stdout.strip():
        return {'sha': '-', 'message': '(无提交)', 'when': '-'}
    sha, msg, when = r.stdout.split('\x1f')
    count = sh('git rev-list --count HEAD').stdout.strip() or '1'
    return {'sha': sha[:10], 'message': msg, 'when': when, 'commits': int(count)}


def code_stats():
    dart_files = []
    for base, dirs, files in os.walk(os.path.join(ROOT, 'lib')):
        dirs[:] = [d for d in dirs if d not in ('build', '.dart_tool')]
        for f in files:
            if f.endswith('.dart'):
                dart_files.append(os.path.join(base, f))
    lines = 0
    for p in dart_files:
        with open(p, encoding='utf-8') as fh:
            lines += sum(1 for _ in fh)
    tests = [f for f in os.listdir(os.path.join(ROOT, 'test')) if f.endswith('.dart')]
    return {'dartFiles': len(dart_files), 'dartLines': lines, 'testFiles': len(tests)}


def content_stats():
    def load(name):
        with open(os.path.join(ROOT, 'assets', 'content', name), encoding='utf-8') as fh:
            return json.load(fh)

    ev = load('events.json')['events']
    branches = sum(len(e.get('choices', [])) for e in ev)
    lex = load('lexicon.json')
    return {
        'events': len(ev),
        'branches': branches,
        'lexicon': sum(len(v) for v in lex.values()),
        'items': len(load('items.json')['items']),
        'arts': len(load('arts.json')['arts']),
    }


def glyph_count():
    p = os.path.join(ROOT, 'lib', 'ui', 'glyph', 'glyphs.dart')
    with open(p, encoding='utf-8') as fh:
        return len(re.findall(r"^\s*Glyph\('", fh.read(), re.M))


def checks():
    if SKIP:
        return {'analyze': {'issues': None}, 'tests': {'passed': None, 'failed': None}}
    a = sh('flutter analyze --no-pub')
    issues = 0
    m = re.search(r'(\d+) issues? found', a.stdout)
    if m:
        issues = int(m.group(1))
    elif 'No issues found' in a.stdout:
        issues = 0
    else:
        issues = None

    t = sh('flutter test --no-pub')
    ok = re.search(r'\+(\d+)(?: -\d+)?: All tests passed', t.stdout)
    fail = re.search(r'\+(\d+) -(\d+)', t.stdout)
    tests = {'passed': None, 'failed': None}
    if ok:
        tests = {'passed': int(ok.group(1)), 'failed': 0}
    elif fail:
        tests = {'passed': int(fail.group(1)), 'failed': int(fail.group(2))}
    return {'analyze': {'issues': issues}, 'tests': tests}


def main():
    with open(os.path.join(ROOT, 'preview', 'roadmap.json'), encoding='utf-8') as fh:
        road = json.load(fh)

    data = {
        'generatedAt': time.strftime('%Y-%m-%d %H:%M:%S'),
        'git': git_info(),
        'code': code_stats(),
        'content': content_stats(),
        'glyphs': glyph_count(),
        'checks': checks(),
        'milestones': road['milestones'],
        'modules': road['modules'],
    }
    with open(OUT, 'w', encoding='utf-8') as fh:
        json.dump(data, fh, ensure_ascii=False, indent=2)
    print('已写出', OUT)
    print(json.dumps({k: data[k] for k in ('git', 'code', 'content', 'glyphs', 'checks')},
                     ensure_ascii=False))


if __name__ == '__main__':
    main()
