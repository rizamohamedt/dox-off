.PHONY: generate build test package

generate:
	xcodegen generate

build: generate
	xcodebuild -project ScreenVeil.xcodeproj -scheme ScreenVeil -configuration Release -derivedDataPath .build build CODE_SIGNING_ALLOWED=NO

test:
	swiftc ScreenVeil/Redactor.swift Tests/RedactorSmoke.swift -o /tmp/dox-off-redactor-smoke
	/tmp/dox-off-redactor-smoke

package: build
	./Packaging/build-dmg.sh
	hdiutil verify Dox-Off.dmg
