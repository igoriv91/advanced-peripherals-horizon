"""Convert the original's resources (Apache-2.0) in scope to the game version Horizon targets.

    python -I tools/resources.py <src folder of the original's repository>
"""
import json, pathlib, shutil, sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
SRC = pathlib.Path(sys.argv[1])
ID = "advancedperipherals"
MAIN, GEN = SRC / "main/resources", SRC / "generated/resources"
MACHINES = ["chat_box", "player_detector", "environment_detector", "geo_scanner", "block_reader", "energy_detector", "inventory_manager", "nbt_storage"]
BLOCKS = MACHINES + ["peripheral_casing"]
CORES = [f"{op}{kind}_automata_core" for op in ("", "overpowered_") for kind in ("weak", "end", "husbandry")]
ITEMS = ["chunk_controller", "memory_card"] + CORES
# Mainframe has no wired modem.
SWAPS = {"computercraft:wired_modem_full": "mainframe:wireless_modem"}


def read(path):
    return json.loads(path.read_text(encoding="utf-8"))


def write(path, data):
    path = ROOT / path
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(data, indent=2, ensure_ascii=False) + "\n", encoding="utf-8", newline="\n")


def ingredient(old):
    """{"item": x} is x now, and {"tag": x} is #x."""
    return "#" + old["tag"] if "tag" in old else SWAPS.get(old["item"], old["item"])


def recipe(name):
    r = read(GEN / f"data/{ID}/recipe/{name}.json")
    if "key" in r:
        r["key"] = {k: ingredient(v) for k, v in r["key"].items()}
    if "ingredients" in r:
        r["ingredients"] = [ingredient(i) for i in r["ingredients"]]
    write(f"data/{ID}/recipe/{name}.json", r)


def model(path):
    m = read(path)
    if "parent" in m and ":" not in m["parent"]:
        m["parent"] = "minecraft:" + m["parent"]
    return m


def loot(name):
    entry = {"type": "minecraft:item", "name": f"{ID}:{name}"}
    pool = {"rolls": 1, "entries": [entry], "condition": {"type": "minecraft:survives_explosion"}}
    write(f"data/{ID}/loot_table/blocks/{name}.json", {"type": "minecraft:block", "pools": [pool], "random_sequence": f"{ID}:blocks/{name}"})


used = set()
for name in BLOCKS:
    m = model(GEN / f"assets/{ID}/models/block/{name}.json")
    used |= {t.split(":")[1] for t in m["textures"].values()}
    write(f"assets/{ID}/models/block/{name}.json", m)
    write(f"assets/{ID}/blockstates/{name}.json", read(GEN / f"assets/{ID}/blockstates/{name}.json"))
    write(f"assets/{ID}/items/{name}.json", {"model": {"type": "minecraft:model", "model": f"{ID}:block/{name}"}})
    recipe(name)
    loot(name)
for name in ITEMS:
    m = model(MAIN / f"assets/{ID}/models/item/{name}.json")
    used |= {t.split(":")[1] for t in m["textures"].values()}
    write(f"assets/{ID}/models/item/{name}.json", m)
    write(f"assets/{ID}/items/{name}.json", {"model": {"type": "minecraft:model", "model": f"{ID}:item/{name}"}})
    if (GEN / f"data/{ID}/recipe/{name}.json").exists():
        recipe(name)
for texture in sorted(used):
    for end in (".png", ".png.mcmeta"):
        old = MAIN / f"assets/{ID}/textures/{texture}{end}"
        if old.exists():
            new = ROOT / f"assets/{ID}/textures/{texture}{end}"
            new.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(old, new)
        elif end == ".png":
            print("no texture", texture)
for old in (MAIN / f"assets/{ID}/lang").glob("*.json"):
    names = read(old)
    keep = {f"{kind}.{ID}.{n}" for n in BLOCKS + ITEMS for kind in ("block", "item")}
    write(f"assets/{ID}/lang/{old.name.lower()}", {k: v for k, v in names.items() if k in keep})
write("data/minecraft/tags/block/mineable/pickaxe.json", {"replace": False, "values": [f"{ID}:{n}" for n in BLOCKS]})
