#!/usr/bin/env python3
"""store.py — penyimpanan akun untuk CHRONO self-host backend.

JSON per akun di <repo>/players/<account_id>.json (default = folder file ini).
Kunci kontrak yang harus bertahan di sini:
- account_id : identitas (dari Bearer token)
- nickname, level, exp, coins, diamonds
- inventory : dict item_id -> {type, count, equipped}
- friends / friend_requests / blocked  : state sosial per akun
- clan_id / mail                       : state clan + mail per akun
- password_hash                        : buat login/register webview
"""
import os, json, time, hashlib, secrets, threading

BASE = os.environ.get("FF_DIR") or os.path.dirname(os.path.abspath(__file__))
DIR = os.environ.get("PLAYERS_DIR") or os.path.join(BASE, "players")
CLAN_FILE = os.path.join(BASE, "clans.json")
os.makedirs(DIR, exist_ok=True)

DEFAULT = {
    "account_id": "",
    "nickname": "",
    "password_hash": None,          # {salt_hex, hash_hex} — None = belum di-set (guest)
    "level": 1,
    "exp": 0,
    "coins": 99999,
    "diamonds": 999,
    "gender": 0,
    "inventory": {},
    "equipped": {},
    # Default akun baru = state AWAL game, bukan state akun rekaman:
    # karakter Adam (101000001), tanpa banner/headpic/skill/emote/loadout.
    "equipped_suit": 101000001,
    "equipped_blob": "fd95e660d998a361eb9ce06180a89763c0b5ce6480c38566",
    "equipped_character": 101000001,
    "equipped_emote": 0,
    "equipped_weapon": 0,
    "equipped_pet": 0,
    "equipped_show": 0,
    "equipped_banner": 0,
    "equipped_headpic": 0,
    "emote_slots": {},
    "loadout_ids": [],
    "loadout_slots": [],
    "avatar_skills": {},            # {avatar_id: {slot: skill_id}} — kosong = belum equip
    "mutations": {},
    # --- sosial ---
    "friends": [],                  # [account_id (str), ...]
    "star_friends": [],
    "friend_requests_in": [],       # [account_id yang minta add gua, ...]
    "friend_requests_out": [],      # [account_id yang gua ajak, ...]
    "blocked": [],
    "clan_id": 0,                   # 0 = belum join clan
    "mail": [],                     # [ {mail_id, type, title, content, sender_id,
                                    #    sender_nick, receive_time, status, action_type}, ... ]
    "created": 0,
    "last_seen": 0,
}

_lock = threading.Lock()


def path(account_id):
    return os.path.join(DIR, str(account_id) + ".json")


def _seed(d, account_id):
    d["account_id"] = str(account_id)
    d["nickname"] = "Player" + str(account_id)[-5:]
    d["created"] = int(time.time())
    d["coins"] = 99999
    d["diamonds"] = 999
    d["inventory"] = {
        "1000": {"type": "skin", "count": 1, "equipped": 1},
        "1001": {"type": "dress", "count": 1, "equipped": 1},
    }
    d["equipped"] = {"dress": "1001"}
    return d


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
    d = _seed(dict(DEFAULT), account_id)
    save(d)
    return d


def save(d):
    d["last_seen"] = int(time.time())
    with _lock:
        json.dump(d, open(path(d["account_id"]), "w"), indent=2)


def touch(account_id):
    d = load(account_id)
    d["last_seen"] = int(time.time())
    save(d)
    return d


def nick(account_id):
    return load(str(account_id)).get("nickname") or ("Player" + str(account_id)[-5:])


def account_exists(account_id):
    return os.path.exists(path(account_id))


def list_accounts():
    out = []
    for fn in os.listdir(DIR):
        if fn.endswith(".json"):
            out.append(fn[:-5])
    return out


# --- password (webview login/register) ---

def set_password(d, password):
    salt = secrets.token_hex(16)
    d["password_hash"] = {
        "salt": salt,
        "hash": hashlib.sha256((salt + password).encode()).hexdigest(),
    }


def check_password(d, password):
    ph = d.get("password_hash")
    if not ph:
        return False
    h = hashlib.sha256((ph["salt"] + password).encode()).hexdigest()
    return h == ph["hash"]


def register(account_id, nickname, password):
    """Buat akun baru (id udah validasi unik & numerik). Return dict akun."""
    d = dict(DEFAULT)
    d = _seed(d, account_id)
    d["nickname"] = nickname or d["nickname"]
    set_password(d, password)
    save(d)
    return d


# --- clan registry (global, antar-akun) ---

def clan_load_all():
    with _lock:
        if os.path.exists(CLAN_FILE):
            try:
                return json.load(open(CLAN_FILE))
            except Exception:
                pass
        return {}


def clan_save_all(clans):
    with _lock:
        json.dump(clans, open(CLAN_FILE, "w"), indent=2)


def clan_next_id(clans):
    return max([int(k) for k in clans], default=169700) + 1


def clan_create(name, captain_id, announcement="", slogan=""):
    """Buat clan; captain otomatis jadi member. Return clan dict."""
    clans = clan_load_all()
    cid = clan_next_id(clans)
    t = int(time.time())
    clan = {
        "clan_id": cid,
        "clan_name": name,
        "create_at": t,
        "captain_id": int(captain_id),
        "clan_level": 1,
        "capacity": 20,
        "member_num": 1,
        "entry_level": 1,
        "entry_type": 0,
        "clan_logo": None,
        "announcement": announcement,
        "slogan": slogan,
        "region": "ID",
        "misc": None,
        "vice_captains": [],
        "honor_point": 0,
        "race_point": 0,
        "area_id": 0,
        "play_style": None,
        "entry_rank": None,
        "members": [int(captain_id)],
        "applicants": [],           # [account_id, ...]
        "news": [],
    }
    clans[str(cid)] = clan
    clan_save_all(clans)
    d = load(captain_id)
    d["clan_id"] = cid
    save(d)
    return clan


def clan_get(clan_id):
    return clan_load_all().get(str(clan_id))


def clan_add_member(clan_id, account_id):
    clans = clan_load_all()
    c = clans.get(str(clan_id))
    if not c or int(account_id) in c["members"]:
        return c
    c["members"].append(int(account_id))
    c["member_num"] = len(c["members"])
    clan_save_all(clans)
    d = load(account_id)
    d["clan_id"] = int(clan_id)
    save(d)
    return c


def clan_remove_member(clan_id, account_id):
    clans = clan_load_all()
    c = clans.get(str(clan_id))
    if not c:
        return c
    c["members"] = [m for m in c["members"] if m != int(account_id)]
    c["member_num"] = len(c["members"])
    clan_save_all(clans)
    d = load(account_id)
    if d.get("clan_id") == int(clan_id):
        d["clan_id"] = 0
        save(d)
    return c