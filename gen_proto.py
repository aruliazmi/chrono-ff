import json, re, sys

SRC = sys.argv[1]
OUT = sys.argv[2]

t = json.load(open(SRC))

BOOL = re.compile(r'^(is_|need_|enable_|has_|allow_|can_|use_|show_|auto_|lock_|open_)')
INT64 = re.compile(r'(_id$|^id$|_time$|time$|_at$|token|serial|uid|expire|timestamp)')
INT32 = re.compile(r'(_num$|_count$|_cnt$|_level$|_type$|_state$|_mode$|_size$|_index$|_ver$|_code$)')
FLOAT = re.compile(r'(_x$|_y$|_z$|_rate$|_ratio$|_speed$|_scale$|_pos$|_angle$)')
STR = re.compile(r'(_name$|_string$|_text$|_desc$|nickname|language|version|region|model|device)')

def guess(name):
    if BOOL.search(name): return 'bool'
    if INT64.search(name): return 'int64'
    if INT32.search(name): return 'int32'
    if FLOAT.search(name): return 'float'
    if STR.search(name): return 'string'
    return 'bytes'

lines = ['syntax = "proto2";', '', 'package ff;', '']
n = 0
for ns in ('proto', 'tcp', 'message'):
    lines.append(f'// ===== namespace {ns} =====')
    for x in t:
        if x['namespace'] != ns:
            continue
        tname = ns + '_' + re.sub(r'[^A-Za-z0-9_]', '_', x['name'])
        if not tname or tname[0].isdigit():
            tname = 'M_' + tname
        lines.append(f'message {tname} {{')
        for i, f in enumerate(x['fields'], 1):
            fname = re.sub(r'^<|>k__BackingField$', '', f['name'])
            fname = re.sub(r'[^A-Za-z0-9_]', '_', fname)
            if not fname or fname[0].isdigit():
                fname = 'f_' + fname
            lines.append(f'  optional {guess(fname)} {fname} = {i};')
        lines.append('}')
        lines.append('')
        n += 1

open(OUT, 'w').write('\n'.join(lines))
print("pesan ditulis:", n)
