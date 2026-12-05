#!/usr/bin/env python3
"""构建内置宋体子集。

用法：
    python3 tools/subset_font.py /path/to/NotoSerifCJK-Regular.ttc

依赖：fonttools（pip install fonttools）

策略：GB2312 全部可解码字符 + ASCII + 工程内实际用到的所有非 ASCII 字符。
体积约 2.5MB。新增生僻字内容后重跑一遍即可。
"""
import glob
import os
import sys

from fontTools import subset

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def collect_chars() -> str:
    chars = set()
    for hi in range(0xA1, 0xF8):
        for lo in range(0xA1, 0xFF):
            try:
                chars.add(bytes([hi, lo]).decode('gb2312'))
            except Exception:
                pass
    for i in range(0x20, 0x7F):
        chars.add(chr(i))
    for ch in '　·—…“”‘’《》〈〉「」『』【】、。，；：？！（）×':
        chars.add(ch)

    for pattern in ('lib/**/*.dart', 'assets/content/*.json', 'test/*.dart'):
        for path in glob.glob(os.path.join(ROOT, pattern), recursive=True):
            with open(path, encoding='utf-8') as fh:
                for c in fh.read():
                    if ord(c) > 127:
                        chars.add(c)
    return ''.join(sorted(chars))


def main() -> None:
    if len(sys.argv) < 2:
        print(__doc__)
        sys.exit(1)
    src = sys.argv[1]
    out = os.path.join(ROOT, 'assets', 'fonts', 'NotoSerifSC-Regular.ttf')
    text = collect_chars()
    print('字符数', len(text))

    subset.main([
        src,
        '--font-number=2',              # Noto Serif CJK SC
        '--text=' + text,
        '--layout-features=kern,liga',
        '--name-IDs=1,2,4,6',
        '--output-file=' + out,
    ])
    print('已写出', out)


if __name__ == '__main__':
    main()
