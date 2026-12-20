"""Generate a small direct party pack and a full lab pack, leaving native settings alone."""

import json
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

project = Path(__file__).resolve().parents[1]
dest = Path(sys.argv[1]).resolve()
dest.mkdir(parents=True, exist_ok=True)


def modify(path, old, new):
    original = path.read_text()
    assert old in original, (path, old)
    path.write_text(original.replace(old, new))


with tempfile.TemporaryDirectory() as temp:
    work = Path(temp) / "game"
    shutil.copytree(
        project,
        work,
        ignore=shutil.ignore_patterns(".git", ".godot", "__pycache__", "verification"),
    )
    # Avoid turning already compressed images into much larger lossless textures.
    for folder in ("cast", "surfaces"):
        for path in (work / folder).glob("*.import"):
            if path.name.endswith((".jpg.import", ".webp.import")):
                modify(path, "compress/mode=0", "compress/mode=1")
                modify(
                    path, "compress/lossy_quality=0.7", "compress/lossy_quality=0.91"
                )

    def godot(*args):
        subprocess.run(["godot", "--headless", "--path", str(work), *args], check=True)

    godot("--import")
    godot("--export-release", "Web", str(dest / "index.html"))
    # Enter the club directly. Return to the full library on demand with 0.
    modify(work / "project.godot", "res://lab/main.tscn", "res://thursday/ivy.tscn")
    modify(
        work / "thursday/night.gd",
        'get_tree().change_scene_to_file("res://lab/main.tscn")',
        """JavaScriptBridge.eval("location.assign('./?labs')")""",
    )
    moves = json.loads((work / "motion/moves.json").read_text())
    names = [
        "cheer_03",
        "dancing_cool",
        "dancing_neutral",
        "dancing_silly",
        "dancing_aggressive",
        "gestic_talk_neutral_01",
        "drink_drinking",
        "drink_idle",
    ]
    keep = ["guard"] + [take for move in moves.values() for take in move["takes"]]
    keep.extend(code + name for code in ["m_", "f_"] for name in names)
    files = ["motion/clip_" + name + ".bin" for name in keep]
    assert all((work / f).exists() for f in files)
    modify(work / "export_presets.cfg", "motion/*.bin", ",".join(files))
    godot("--export-pack", "Web", str(dest / "party.pck"))
    print(
        "Full and party packs:",
        (dest / "index.pck").stat().st_size,
        (dest / "party.pck").stat().st_size,
    )
