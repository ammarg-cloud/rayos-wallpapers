#!/bin/sh
# Publish the RayOS pack, then run this:
#   rayos-wallpaper/              "RayOS photos" wallpapers. Keep Unsplash's filenames (first-last-<id>-unsplash.jpg):
#                                 the shell reads the credit from them.
#   power-drawer/power-drawer.webp  the power drawer animation on every RayOS machine (exact name).
set -e
dir="${1:-$(dirname "$(readlink -f "$0")")}"
repo=ammarg-cloud/rayos-wallpapers
mkdir -p "$dir" && cd "$dir"
[ -n "$(find rayos-wallpaper power-drawer -maxdepth 1 -type f 2>/dev/null \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \))" ] || { echo "Nothing in $dir/rayos-wallpaper or $dir/power-drawer"; exit 1; }
[ -d .git ] || git init -q -b main
# Same identity as the RayOS repo; global git has none set.
git config user.name >/dev/null || git config user.name ammarg-cloud
git config user.email >/dev/null || git config user.email ray@localhost
git add -A
new=1; git commit -qm "Update photos" || new=
# No remote yet (first run, or a first run that stopped early): create the GitHub repo and push.
if ! git remote get-url origin >/dev/null 2>&1; then
    gh repo create "$repo" --public --source . --push
    exit
fi
[ -n "$new" ] || { echo "Nothing new to push."; exit 0; }
git push -q
echo "Pushed. RayOS users get it within the hour."
