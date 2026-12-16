#!/usr/bin/env python3
"""Export the bundled Spanish/English help to Markdown; --check detects drift."""
import argparse
import json
from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parent.parent
CONTENT = ROOT / 'Sources/Metatron/Help/HelpContent'
INTERNAL = re.compile(r'metatron-help://([a-z-]+)(?:#([a-z-]+))?')

def render(book):
    def links(text):
        return INTERNAL.sub(lambda m: '#' + m[1] + ('--' + m[2] if m[2] else ''), text)
    lines = [f"# {book['title']}", '', book['notice'], '',
             '[CSV de demostración / Demo CSV](../../Sources/Metatron/Help/HelpContent/demostracion.csv)', '']
    for group in book['groups']:
        lines += [f"**{group['title']}**", '']
        lines += [f"- [{a['title']}](#{a['id']})" for a in book['articles'] if a['group'] == group['id']]
        lines += ['']
    for article in book['articles']:
        lines += [f'<a id="{article["id"]}"></a>', '', f"## {article['title']}", '', links(article['summary']), '']
        for section in article['sections']:
            lines += [f'<a id="{article["id"]}--{section["id"]}"></a>', '', f"### {section['title']}", '']
            if section.get('body'): lines += [links(section['body']), '']
            for i, text in enumerate(section.get('steps', []), 1): lines += [f'{i}. {links(text)}', '']
            for text in section.get('bullets', []): lines += [f'- {links(text)}', '']
    return '\n'.join(lines).rstrip() + '\n'

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--check', action='store_true')
    args = parser.parse_args()
    failed = []
    for code in ['es', 'en']:
        book = json.loads((CONTENT / f'{code}.json').read_text())
        text = render(book)
        path = ROOT / 'docs/help' / f'{code}.md'
        if args.check:
            if not path.exists() or path.read_text() != text: failed.append(str(path.relative_to(ROOT)))
        else:
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text(text)
    if failed:
        print('Help export is stale: ' + ', '.join(failed), file=sys.stderr)
        return 1
    print('Spanish and English help exports match bundled content' if args.check else 'Exported Spanish and English help')
    return 0

if __name__ == '__main__':
    sys.exit(main())
