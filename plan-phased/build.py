#!/usr/bin/env python3
"""Inline summary files into phase docs.

Usage: python build.py <plan_directory>

Finds <include src="summaries/<file>.sum" /> tags in PHASE_*.md files,
reads the referenced summary files, and replaces each tag with a
delimited code block containing the summary content.

If Python is not available, skip this step. The <include> tags are
descriptive enough for the executor to read the files directly.
"""

import os
import re
import sys

INCLUDE_RE = re.compile(r'<include\s+src="([^"]+)"\s*/>', re.MULTILINE)


def process_file(filepath, plan_dir):
    with open(filepath, 'r') as f:
        content = f.read()

    def replace_include(match):
        rel_path = match.group(1)
        sum_path = os.path.join(plan_dir, rel_path)
        sum_filename = os.path.basename(rel_path).replace('.sum', '')
        if not os.path.exists(sum_path):
            return f'<!-- MISSING: {rel_path} -->'
        with open(sum_path, 'r') as sf:
            sum_content = sf.read().strip()
        return f'### Included: {sum_filename}\n\n```\n{sum_content}\n```'

    new_content = INCLUDE_RE.sub(replace_include, content)

    if new_content != content:
        with open(filepath, 'w') as f:
            f.write(new_content)
        return True
    return False


def main():
    if len(sys.argv) != 2:
        print(f'Usage: {sys.argv[0]} <plan_directory>')
        sys.exit(1)

    plan_dir = sys.argv[1]
    if not os.path.isdir(plan_dir):
        print(f'Error: {plan_dir} is not a directory')
        sys.exit(1)

    count = 0
    for entry in sorted(os.listdir(plan_dir)):
        if entry.startswith('PHASE_') and entry.endswith('.md'):
            filepath = os.path.join(plan_dir, entry)
            if process_file(filepath, plan_dir):
                print(f'Processed: {entry}')
                count += 1

    print(f'Done. {count} phase file(s) updated.')


if __name__ == '__main__':
    main()
