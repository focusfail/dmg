
build:
    odin build src/dmg -out:bin/dmg -debug -sanitize:address --collection:dmg=./src/dmg -define:INTERCEPT=true

build_release:
    odin build src/dmg -out:bin/dmg -o:speed --collection:dmg=./src/dmg

test:
    odin test src/dmg --all-packages --collection:dmg=./src/dmg

check:
    odin check src/dmg --collection:dmg=./src/dmg

run: build
    clear
    bin/dmg
