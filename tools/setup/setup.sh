#!/bin/bash
# Gets a new machine ready: bash tools/setup/setup.sh [blender]   (about 5 minutes; running it again only does what is missing)
# shortcut: the tools use two fixed folders, made here; give them a setting once somebody works outside such a machine
set -e
R=$(cd "$(dirname "$0")/../.." && pwd); H=/home/user/guardian-rising; S=/tmp/claude-0/s/451803826324/scratchpad
[ -e $H ] || ln -s "$R" $H
[ "$(realpath $H)" = "$(realpath "$R")" ] || { echo "$H is another folder: stop"; exit 1; }
mkdir -p $S/luau $S/lune $S/view $S/l70 $S/m3/out
get() { curl -fsSL --retry 3 -o "$2" "$1"; echo "$3  $2" | sha256sum -c --quiet; }

# compiler, for tools/check.sh
if [ ! -x $S/luau/luau-compile ]; then
  get https://github.com/luau-lang/luau/releases/download/0.751/luau-ubuntu.zip $S/luau/l.zip 5078ded062b0fbc9a9250974b4bcaa6cd10886c24ca4cefa75ef6ab6bd4af1e9
  unzip -qo $S/luau/l.zip -d $S/luau
fi
# lune, with a change of ours: scripts of the tests may answer for properties the engine normally keeps to itself
if [ ! -x $S/lune/target/release/lune ]; then
  cd $S/lune; C=https://static.crates.io/crates
  get $C/lune/lune-0.11.2.crate a.crate e08d22be37362463907ed95e1adfb625c4c28090b1986600c610d50f2dd6bd00
  get $C/lune-roblox/lune-roblox-0.4.2.crate b.crate 6e00c41795a9af53ed2afb79636e586fc5de40bacd5dad6f98a6e1177b51a0b3
  rm -rf app rbx lune-0.11.2 lune-roblox-0.4.2; tar xzf a.crate; tar xzf b.crate; mv lune-0.11.2 app; mv lune-roblox-0.4.2 rbx
  patch -s -p0 -d app < "$R/tools/setup/lune.patch"; patch -s -p0 -d rbx < "$R/tools/setup/lune-roblox.patch"
  cd app; echo "building lune, some minutes"
  CARGO_HTTP_MULTIPLEXING=false CARGO_NET_RETRY=6 CARGO_TARGET_DIR=$S/lune/target CARGO_PROFILE_RELEASE_LTO=off \
    CARGO_PROFILE_RELEASE_CODEGEN_UNITS=16 CARGO_PROFILE_RELEASE_OPT_LEVEL=1 cargo build --release --locked > ../build.log 2>&1 || { tail -20 ../build.log; exit 1; }
fi
# python packages; Blender (430 MB) only when asked for
[ -x $S/bl/bin/python ] || { python3 -m venv $S/bl; $S/bl/bin/pip -q install numpy pillow scipy opencv-python-headless; }
[ "$1" != blender ] || $S/bl/bin/pip -q install bpy==5.3.1
# screen pictures
cp -r "$R"/tools/render/. $S/view/; [ -d $S/view/node_modules ] || (cd $S/view && npm i --silent --no-audit --no-fund)
mkdir -p $S/view/spr; ln -sf "$R"/assets/sprites/* $S/view/spr/
for f in "$R"/assets/films_hd/*.png; do ln -sf "$f" $S/view/spr/vfx_film_hq_$(basename "$f"); done
ln -sfn "$R/assets/floors" $S/view/floors; ln -sfn "$R/assets/skies" $S/view/skies
# the 3D models
[ -d $S/view/mesh ] || { tar xJf "$R/assets/models/models.tar.xz" -C $S/m3; tar xJf "$R/assets/models/extra-meshes.tar.xz" -C $S/view; python3 "$R/tools/setup/meshes.py"; }
# RuStudio senders and the example of the new UI (a patched copy of the game)
cp --update=none "$R"/tools/studio/* $S/; cp --update=none "$R"/tools/forge/figs.json $S/m3/; cp --update=none "$R"/tools/ui48/bg/*.png $S/l70/
if [ ! -d $S/lean ]; then
  mkdir -p $S/lean/tools; cp "$R"/tools/ui48/{sheet.py,sheet_g.js,reel.sh,reelcut.py} $S/; cp -r "$R/src" $S/lean/; ln -s "$R"/tools/ui48/{proto_g.py,g.sh,glyphs.txt,g} $S/lean/
  cp "$R"/tools/*.py $S/lean/tools/; cp -r "$R/tools/sim" $S/lean/tools/; ln -sf "$R"/tools/ui48/tests/*.luau $S/lean/tools/sim/tests/; ln -s "$R/assets" $S/lean/assets
  sed -i "s#$H#$S/lean#g; s#$S/patched.json#$S/lean/patched.json#" $S/lean/tools/sim/{host.luau,off.sh,sim.py}
  patch -s -p0 $S/lean/src/ReplicatedStorage/Shared/Config.luau < "$R/tools/ui48/config-percobaan.diff"
  $S/bl/bin/python "$R/tools/ui48/w/meadow.py"
fi
echo "ready: cd $H && bash tools/check.sh && python3 tools/sim/sim.py export && tools/sim/off.sh signin"
