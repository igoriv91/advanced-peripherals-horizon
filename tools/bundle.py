"""Lay this mod out in a folder as the launcher's native-build wants it, with Mainframe beside it when asked.

    python -I tools/bundle.py <folder> [--with-mainframe]
"""
import pathlib, re, shutil, sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
ITEMS = ("src", "assets", "data", "Cargo.toml", "Cargo.lock", "horizon-mod.toml", "icon.png", "LICENSE", "NOTICE")


def lay_out(source, out):
    out.mkdir(parents=True, exist_ok=True)
    for item in ITEMS:
        if (source / item).is_dir():
            shutil.copytree(source / item, out / item, dirs_exist_ok=True)
        elif (source / item).exists():
            shutil.copy2(source / item, out / item)


out = pathlib.Path(sys.argv[1])
both = "--with-mainframe" in sys.argv
mine = out / "advancedperipherals" if both else out
lay_out(ROOT, mine)
# The launcher brings its own SDK, and adds Mainframe from [dependencies] in horizon-mod.toml.
manifest = (ROOT / "Cargo.toml").read_text(encoding="utf-8")
manifest = re.sub(r"(?m)^#.*\n", "", manifest)
manifest = re.sub(r"(?m)^mainframe = .*\n", "", manifest).replace("../mainframe-horizon/", "")
(mine / "Cargo.toml").write_text(manifest, encoding="utf-8", newline="\n")
# The lock of the package, which has no Mainframe in it.
shutil.copy2(ROOT / "tools/package.lock", mine / "Cargo.lock")
if both:
    lay_out(ROOT.parent / "mainframe-horizon", out / "mainframe")
