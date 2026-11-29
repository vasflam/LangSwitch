VERSION ?= 0.1.0
APP := build/Build/Products/Release/LangSwitch.app
ZIP := dist/LangSwitch-$(VERSION).zip

.PHONY: build dist publish

build:
	xcodebuild -scheme LangSwitch -configuration Release -derivedDataPath ./build build

dist: build
	mkdir -p dist
	ditto -c -k --sequesterRsrc --keepParent "$(APP)" "$(ZIP)"
	shasum -a 256 "$(ZIP)"

publish:
	@test -f "$(ZIP)" || { echo 'Run make dist VERSION=$(VERSION) first.' >&2; exit 1; }
	gh release create "v$(VERSION)" "$(ZIP)" --title "LangSwitch $(VERSION)" --generate-notes
