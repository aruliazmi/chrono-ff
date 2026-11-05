#!/usr/bin/env python3
"""store.py — penyimpanan akun untuk CHRONO self-host backend.

JSON per akun di <repo>/players/<account_id>.json (default = folder file ini).
Kunci kontrak yang harus bertahan di sini:
- account_id : identitas (dari Bearer token)
- nickname, level, exp, coins, diamonds
- inventory : dict item_id -> {type, count, equipped}
- green flags yang bisa berubah lalu bertahan setelah relog.
"""
import os, json, time

BASE = os.environ.get("FF_DIR") or os.path.dirname(os.path.abspath(__file__))
DIR = os.environ.get("PLAYERS_DIR") or os.path.join(BASE, "players")
os.makedirs(DIR, exist_ok=True)

DEFAULT = {
    "account_id": "",
    "nickname": "",
    "level": 1,
    "exp": 0,
    "coins": 99999,
    "diamonds": 999,
    "gender": 0,
    "inventory": {},
    "equipped": {},
    "equipped_suit": 102000008,
    "equipped_blob": "f192e660eb96a3619c9be06180a89763c0b5ce6480c38566",
    "equipped_character": 102000008,
    "equipped_emote": 0,
    "equipped_weapon": 0,
    "equipped_pet": 0,
    "equipped_show": 0,
    "equipped_banner": 0,
    "equipped_headpic": 0,
    "emote_slots": {},
    "loadout_ids": [],
    "mutations": {},
    "created": 0,
    "last_seen": 0,
}


def path(account_id):
    return os.path.join(DIR, str(account_id) + ".json")


def load(account_id):
    p = path(account_id)
    if os.path.exists(p):
        try:
            d = json.load(open(p))
            for k, v in DEFAULT.items():
                d.setdefault(k, v)
            return d
        except Exception:
            pass
    # akun baru: seed default
    d = dict(DEFAULT)
    d["account_id"] = str(account_id)
    d["nickname"] = "Player" + str(account_id)[-5:]
    d["created"] = int(time.time())
    d["coins"] = 99999
    d["diamonds"] = 999
    # seed vault + default outfit biar nggak kosong
    d["inventory"] = {
        "1000": {"type": "skin", "count": 1, "equipped": 1},   # contoh item
        "1001": {"type": "dress", "count": 1, "equipped": 1},
    }
    d["equipped"] = {"dress": "1001"}
    save(d)
    return d


def save(d):
    d["last_seen"] = int(time.time())
    json.dump(d, open(path(d["account_id"]), "w"), indent=2)


def touch(account_id):
    d = load(account_id)
    d["last_seen"] = int(time.time())
    save(d)
    return d