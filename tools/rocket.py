"""Build the social motion bank. FBX2glTF 0.9.7-p1 + numpy.
Conversion adapted from Wanderlust art/rocketbox.py. Run outside res:// in a scratch directory.
"""

import numpy as np, json, hashlib, sys, os, struct, subprocess, tempfile, concurrent.futures, pathlib
from pathlib import Path

commit = "0943055db6ec570bcef9f2c8b41c9e5467c808f9"
out = Path(__file__).resolve().parents[1] / "motion"
tool = os.path.abspath(sys.argv[1])
groups = {
    "Party": "dancing_cool dancing_aggressive dancing_neutral dancing_silly dancing_affective dancing_sexy cheer_01 cheer_03 cheer_04 claphands_01 claphands_02 idle_drunk_01 idle_drunk_02",
    "Props": "drink_idle drink_drinking cell_phone_textmessage cell_phone_talk_01 cell_phone_listen_01 take_picture",
    "Conversation": "gestic_talk_neutral_01 gestic_talk_excited_01 gestic_talk_relaxed_01 gestic_talk_angry_01 gestic_talk_sad_01 gestic_laugh_loud gestic_laugh_low gestic_shrug_01 gestic_thoughtful_01 gestic_listen_accept_01 gestic_listen_deny_01 gestic_listen_angry_01 gestic_listen_nervous_01 wave_01 wave_02",
    "Idle": "idle_breathe_01 idle_angry_01 idle_look_around_01 idle_nervous_01 idle_stretch_arms_01 idle_yawn_01 idle_waiting_01 idle_scratch_head_01 idle_roll_head_01 idle_shake_arms_01",
    "Movement": "walk_bruised walk_drunk walk_cool_01 walk_stroll_01 walk_fast_01 walk_start walk_stop run_injured run_fast_01 run_stop walk_to_run run_to_walk",
    "Seat": "sit_chair_idle_relaxed_01 sit_chair_idle_nervous_01 sit_chair_idle_yawn sit_table_idle_look_around sit_chair_breathe_01",
    "Action": "crouch_in crouch_idle crouch_out knock_door try_door_inwards listen_door",
}


def label(name):
    return (
        name.replace("Drink Drinking", "Take a sip")
        .replace("Drink Idle", "Hold a drink")
        .replace("Claphands", "Applause")
        .replace("Cell Phone Textmessage", "Texting")
        .replace("Cell Phone Talk", "Phone call")
        .replace("Cell Phone Listen", "Listen on phone")
    )


def fetch(url, path):
    if not Path(path).exists():
        subprocess.run(
            ["curl", "-fLsS", "--retry", "2", "--max-time", "80", url, "-o", path],
            check=True,
        )


def accessor(g, blob, i):
    a = g["accessors"][i]
    v = g["bufferViews"][a["bufferView"]]
    n = {"SCALAR": 1, "VEC3": 3, "VEC4": 4}[a["type"]]
    return np.frombuffer(
        blob,
        dtype=np.float32,
        count=a["count"] * n,
        offset=v.get("byteOffset", 0) + a.get("byteOffset", 0),
    ).reshape(-1, n)


def pack(fbx, key, rate):
    """One clip as: uint32 frames, uint32 bones, float32 root[frames*3],
    int16 quaternion[frames*bones*4]. The root track is the Bip01 position
    with its straight-line travel removed; travel is reported in metres."""
    with tempfile.TemporaryDirectory() as tmp:
        target = os.path.join(tmp, "clip")
        subprocess.run(
            [tool, "--binary", "-i", fbx, "-o", target],
            check=True,
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
        )
        g, blob = read_glb(target + ".glb")
    anim = g["animations"][0]
    duration = max(
        float(accessor(g, blob, s["input"])[-1, 0]) for s in anim["samplers"]
    )
    frames = max(2, int(round(duration * rate)) + 1)
    at = np.linspace(0, duration, frames)
    names, quats, root = [], [], None
    for c in anim["channels"]:
        name = g["nodes"][c["target"]["node"]]["name"]
        s = anim["samplers"][c["sampler"]]
        t = accessor(g, blob, s["input"])[:, 0]
        v = accessor(g, blob, s["output"])
        if c["target"]["path"] == "rotation":
            v = v.copy()
            for k in range(1, len(v)):
                if np.dot(v[k], v[k - 1]) < 0:
                    v[k] *= -1
            q = np.stack([np.interp(at, t, v[:, k]) for k in range(4)], 1)
            q /= np.linalg.norm(q, axis=1, keepdims=True)
            names.append(name)
            quats.append(q)
        elif c["target"]["path"] == "translation" and name == "Bip01":
            root = np.stack([np.interp(at, t, v[:, k]) for k in range(3)], 1)
    travel = root[-1] - root[0]
    root = root - np.outer(at / duration, travel)
    out_path = os.path.join(out, f"clip_{key}.bin")
    with open(out_path, "wb") as f:
        f.write(struct.pack("<II", frames, len(names)))
        f.write(root.astype("<f4").tobytes())
        f.write(np.round(np.stack(quats, 1) * 32767).astype("<i2").tobytes())
    return {
        "bytes": os.path.getsize(out_path),
        "duration": round(duration, 4),
        "frames": frames,
        "travel": round(float(np.linalg.norm(travel)), 4),
        "bones": names,
    }


def read_glb(path):
    b = open(path, "rb").read()
    n = struct.unpack("<I", b[12:16])[0]
    return json.loads(b[20 : 20 + n]), b[20 + n + 8 :]


def make(job):
    key, path, group, sha = job
    url = (
        "https://raw.githubusercontent.com/microsoft/Microsoft-Rocketbox/"
        + commit
        + "/"
        + path
    )
    f = key + ".max.fbx"
    try:
        fetch(url, f)
        src = Path(f).read_bytes()
        assert (
            hashlib.sha1(b"blob " + str(len(src)).encode() + b"\0" + src).hexdigest()
            == sha
        )
        d = pack(f, key, 30)
        d.update(
            group=group,
            url=url,
            sha256=hashlib.sha256(src).hexdigest(),
            actor=key[0],
            title=label(
                key[2:]
                .replace("gestic_", "")
                .replace("_01", "")
                .replace("_", " ")
                .title()
            ),
        )
        print(key, d["duration"], flush=True)
        return key, d
    except Exception as e:
        print("FAILED", key, e, flush=True)
        return key, None


fetch(
    "https://api.github.com/repos/microsoft/Microsoft-Rocketbox/git/trees/"
    + commit
    + "?recursive=1",
    "tree.json",
)
g = {k: cat for cat, keys in groups.items() for k in keys.split()}
jobs = []
for obj in json.load(open("tree.json"))["tree"]:
    p = obj["path"]
    k = p.split("/")[-1].split(".")[0]
    if p.endswith(".max.fbx") and k[2:] in g:
        jobs.append((k, p, g[k[2:]], obj["sha"]))
with concurrent.futures.ThreadPoolExecutor(5) as pool:
    data = {k: d for k, d in pool.map(make, jobs) if d}
if len(data) != len(jobs) or len(data) < 129:
    raise RuntimeError("Some sources failed. Check the log and rerun to complete the bank.")
json.dump(data, open(out / "social.json", "w"), indent=1)
print(len(data), "ready")
