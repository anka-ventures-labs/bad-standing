"""Usage: python tools/build_three.py OUT /path/to/node_modules/three"""

from pathlib import Path
from shutil import copyfile
import sys

project = Path(__file__).resolve().parents[1]
out, three = map(Path, sys.argv[1:])


def copy(source, dest):
    dest.parent.mkdir(exist_ok=True, parents=True)
    copyfile(source, dest)


for rel in ("motion", "cast", "bridge"):
    for path in (project / rel).iterdir():
        if path.suffix in (
            ".bin",
            ".json",
            ".glb",
            ".webp",
            ".md",
            ".txt",
            ".js",
            ".html",
        ):
            copy(path, out / ("" if rel == "bridge" else rel) / path.name)
for rel in (
    "LICENSE",
    "build/three.core.js",
    "build/three.module.js",
    "examples/jsm/loaders/GLTFLoader.js",
    "examples/jsm/utils/BufferGeometryUtils.js",
    "examples/jsm/utils/SkeletonUtils.js",
    "examples/jsm/controls/OrbitControls.js",
):
    copy(three / rel, out / "vendor" / rel)
copy(project / "NOTICE.md", out / "NOTICE.md")
