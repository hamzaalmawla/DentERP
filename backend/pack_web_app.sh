#!/bin/sh
# Prepares the build of the iPhone web app for nginx (deploy/README.md, "The web app"):
#   sh pack_web_app.sh <folder of the build>
# <folder>/.br/ gets a Brotli copy of the text, code and font files, under the same names. nginx has
# no Brotli of its own; it sends these to the browsers that take it, and gzip to the others.
set -eu

if [ "$1" != --one ]; then
    script=$(realpath "$0")
    cd "$1"
    rm -rf .br
    # No page asks for the symbols; they are for debugging the engine.
    find . -name '*.symbols' -type f -delete
    find . -type f -print0 | xargs -0 -r -n 1 -P "$(nproc)" sh "$script" --one
    exit
fi

file=$2
# nginx makes the ETag of a file from its time and size. With a time that comes from the content, a
# phone keeps what a new release did not change: the engine alone is half of the download.
touch -d "@$((0x$(sha256sum "$file" | cut -c1-7)))" "$file"
case $file in
    *.js | *.wasm | *.json | *.css | *.html | *.ttf | *.otf | *.bin | *.frag)
        mkdir -p ".br/${file%/*}"
        brotli -q 11 -o ".br/$file" "$file" # keeps the time
        ;;
esac
