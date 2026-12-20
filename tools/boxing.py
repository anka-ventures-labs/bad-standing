"""CMU ASF/AMC -> local rotations on the shared Rocketbox skeleton. numpy, scipy."""

import numpy as np, re, json, hashlib, subprocess, struct
from scipy.spatial.transform import Rotation as R
from scipy.signal import find_peaks
from pathlib import Path

base = Path(__file__).resolve().parent
out = base.parent / "motion"
unit = 0.0254 / 0.45


expected = {
    "14.asf": "96a22ac52ac15bd464c296028936be0ae7d2f0ee4a056202b1aa17f4ad02ec7f",
    "14_01.amc": "a2648d51ea42461d8667557f8721fa8ff8463341838defdf7c2d32a96f19cba5",
    "14_03.amc": "3685b0672edb82cf7038b225dfd8b6c8a67475b07589a2ed5b32dd69ff4df714",
    "14_02.amc": "3360510306b378a2d2305255f63a6a075dbf6154697792ddf948efdbcceb612d"
}


def get(f):
    if not Path(f).exists():
        subprocess.run(
            [
                "curl",
                "-fLsS",
                "--retry",
                "2",
                "http://mocap.cs.cmu.edu/subjects/14/" + f,
                "-o",
                f,
            ],
            check=True,
        )
    if hashlib.sha256(Path(f).read_bytes()).hexdigest() != expected[f]:
        raise ValueError("Unexpected CMU input " + f)
    return Path(f).read_text()


def read(f):
    asf = get("14.asf")
    parts = {}
    for x in asf.split(":bonedata")[1].split(":hierarchy")[0].split("begin")[1:]:
        info = {
            a[0]: a[1:]
            for a in [line.split() for line in x.splitlines() if line.strip()]
        }
        axis = R.from_euler("xyz", np.float64(info["axis"][:3]), degrees=True)
        parts[info["name"][0]] = (
            axis,
            np.float64(info["direction"]) * float(info["length"][0]) * unit,
            ["xyz".index(i[1]) for i in info.get("dof", [])],
        )
    raw = {}
    for line in get(f).splitlines():
        if line and line[0].isalpha():
            key, *v = line.split()
            raw.setdefault(key, []).append(list(map(float, v)))
    root = np.array(raw["root"])
    P = {"root": root[:, :3] * unit}
    G = {"root": R.from_euler("xyz", root[:, 3:], degrees=True)}
    for line in asf.split(":hierarchy")[1].splitlines():
        if len(line.split()) < 2:
            continue
        parent, *kids = line.split()
        for k in kids:
            axis, offset, dofs = parts[k]
            angles = np.zeros((len(root), 3))
            if dofs:
                angles[:, dofs] = raw[k]
            G[k] = (
                G[parent]
                * axis
                * R.from_euler("xyz", angles, degrees=True)
                * axis.inv()
            )
            P[k] = P[parent] + G[k].apply(offset)
    return G, P


rig = json.load(open(base / "rig.json"))
rest = []
bind = []
for name, parent, off, q in rig:
    rest.append((rest[parent] if parent >= 0 else R.identity()) * R.from_quat(q))
    bind.append(
        (bind[parent] + rest[parent].apply(off)) if parent >= 0 else np.array(off)
    )


def normal(x):
    return x / np.maximum(1e-8, np.linalg.norm(x, axis=-1, keepdims=True))


def align(a, b):
    a, b = normal(a), normal(b)
    return R.from_quat(np.r_[np.cross(a, b), 1 + a @ b])


def forward(P, s):
    return P[s + "wrist"] - P["root"]


def peaks(P):
    for s in "lr":
        d = forward(P, s)
        v = np.linalg.norm(d[:, [0, 2]], axis=1)
        for i in find_peaks(v, distance=32, prominence=0.13, height=0.45)[0]:
            if i < 40 or i > len(v) - 45:
                continue
            direct = np.arctan2(d[i, 0], d[i, 2])
            ext = np.linalg.norm(P[s + "wrist"][i] - P[s + "clavicle"][i])
            print(
                s,
                i,
                round(v[i], 2),
                round(d[i, 1], 2),
                round(ext, 2),
                round(np.rad2deg(direct)),
                int(100 * v[i - 30]),
                int(100 * v[i + 32]),
            )


def convert(G, P):
    world = {}
    for i, k in enumerate(
        ["root", "root", "lowerback", "upperback", "thorax", "lowerneck", "head"]
    ):
        world[i] = G[k] * rest[i]
    for s, b, t, sign in [("l", 35, 73, 1), ("r", 54, 77, -1)]:
        world[b] = G[s + "clavicle"] * rest[b]
        for j, k in enumerate(["humerus", "radius", "radius"]):
            i = b + 1 + j
            bone = bind[i + (7 if j == 2 else 1)] - bind[i]
            world[i] = G[s + k] * align(bone, [sign, 0, 0]) * rest[i]
        for j, k in enumerate(["femur", "tibia", "foot"]):
            i = t + j
            basis = (
                align(bind[i + 1] - bind[i], [0.34202 * sign, -0.939693, 0])
                if j < 2
                else R.identity()
            )
            world[i] = G[s + k] * basis * rest[i]
    # Curl each joint separately, leaving the thumb outside.
    for b in [38, 57]:
        for n in range(4):
            for j, theta in enumerate([1.02 + 0.045 * n, 1.48, 0.93]):
                i = b + 4 + n * 3 + j
                world[i] = (
                    world[rig[i][1]] * R.from_quat(rig[i][3]) * R.from_euler("z", theta)
                )
    # Use actual foot direction and ankle height to place the soles at floor level.
    pt = [P["root"] * 0]
    for i, (_, parent, v, q) in enumerate(rig[1:], 1):
        pt.append(
            pt[parent]
            + (world[parent].apply(v) if parent in world else rest[parent].apply(v))
        )
    floor = np.min(
        np.stack(
            [
                pt[i][:, 1] - margin
                for i, margin in [(75, 0.095), (76, 0.003), (79, 0.095), (80, 0.003)]
            ]
        ),
        axis=0,
    )
    root = P["root"].copy()
    root[:, 1] = -floor
    return world, root


def save(key, label, w, root, start, end, yaw, extra):
    idx = np.arange(start, end + 1, 2)
    yaw = R.from_euler("y", -yaw)
    names = []
    turns = []
    for i in sorted(w):
        q = (
            yaw * w[i][idx] if i == 0 else w[rig[i][1]][idx].inv() * w[i][idx]
        ).as_quat()
        names.append(rig[i][0])
        turns.append(q)
    r = yaw.apply(root[idx])
    r[:, [0, 2]] -= r[0, [0, 2]]
    # Keep weight shifts but remove linear progress. The controller handles travel.
    delta = r[-1] - r[0]
    delta[1] = 0
    r -= np.outer(np.linspace(0, 1, len(idx)), delta)
    if "side" in extra:
        r[:, [0, 2]] = np.clip(r[:, [0, 2]], -0.105, 0.105)
    path = out / ("clip_" + key + ".bin")
    path.write_bytes(
        struct.pack("<II", len(idx), len(names))
        + r.astype("<f4").tobytes()
        + np.rint(np.stack(turns, 1) * 32767).astype("<i2").tobytes()
    )
    return dict(
        title=label,
        bones=names,
        frames=len(idx),
        duration=(len(idx) - 1) / 60,
        group="Boxing",
        start=int(start) + 1,
        end=int(idx[-1]) + 1,
        travel=float(np.linalg.norm(delta)),
        actor="all",
        **extra
    )


if __name__ == "__main__":
    data = {}
    for j in range(1, 4):
        f = "14_%02d.amc" % j
        G, P = read(f)
        w, root = convert(G, P)
        info = dict(
            url="http://mocap.cs.cmu.edu/subjects/14/" + f,
            sha256=hashlib.sha256(Path(f).read_bytes()).hexdigest(),
        )
        data["round" + str(j)] = save(
            "round" + str(j),
            "Shadowboxing 0" + str(j),
            w,
            root,
            0,
            len(root) - 1,
            [-0.74, -0.2, -0.35][j - 1],
            info,
        )
        if j == 1:
            data["guard"] = save("guard", "Footwork", w, root, 190, 258, -0.70, info)
        for s in "lr":
            d = forward(P, s)
            v = np.linalg.norm(d[:, [0, 2]], axis=1)
            for i in find_peaks(v, distance=36, prominence=0.17, height=0.59)[0]:
                ext = np.linalg.norm(P[s + "wrist"][i] - P[s + "clavicle"][i])
                if i < 40 or i > len(v) - 45 or d[i, 1] < 0.14 or ext < 0.42:
                    continue
                direct = np.arctan2(d[i, 0], d[i, 2])
                style = (
                    "body"
                    if d[i, 1] < 0.35
                    else ("hook" if ext < 0.545 else ("jab" if s == "l" else "cross"))
                )
                key = "box%d_%d" % (j, i)
                data[key] = save(
                    key,
                    style.capitalize() + "   " + str(j) + " / " + str(i),
                    w,
                    root,
                    i - 30,
                    i + 36,
                    direct,
                    dict(info, style=style, side=s, contact=30 / 66),
                )
    json.dump(data, open(out / "boxing.json", "w"), indent=1)
    from collections import Counter

    print(Counter(v.get("style", "free") for v in data.values()))
