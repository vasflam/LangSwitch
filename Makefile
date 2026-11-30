VERSION ?= 0.1.0
BUILD_NUMBER ?= $(shell git rev-list --count HEAD)

SCHEME := LangSwitch
BUILD_DIR := build
DIST_DIR := dist

APP := $(BUILD_DIR)/Build/Products/Release/LangSwitch.app
ZIP := $(DIST_DIR)/LangSwitch-$(VERSION).zip
TAG := v$(VERSION)

.PHONY: build dist publish clean checksum info

build:
	xcodebuild \
		-scheme $(SCHEME) \
		-configuration Release \
		-derivedDataPath $(BUILD_DIR) \
		MARKETING_VERSION=$(VERSION) \
		CURRENT_PROJECT_VERSION=$(BUILD_NUMBER) \
		ONLY_ACTIVE_ARCH=NO \
		ARCHS="arm64 x86_64" \
		build

dist: build
	mkdir -p "$(DIST_DIR)"
	rm -f "$(ZIP)"
	ditto -c -k --sequesterRsrc --keepParent "$(APP)" "$(ZIP)"
	shasum -a 256 "$(ZIP)" > "$(ZIP).sha256"
	cat "$(ZIP).sha256"

checksum:
	shasum -a 256 "$(ZIP)"

publish:
	@test -f "$(ZIP)" || { echo "Run make dist VERSION=$(VERSION) first." >&2; exit 1; }
	shasum -a 256 -c "$(ZIP).sha256"
	gh release create "$(TAG)" \
		"$(ZIP)" \
		"$(ZIP).sha256" \
		--verify-tag \
		--title "LangSwitch $(VERSION)" \
		--generate-notes

info:
	@echo "Version: $(VERSION)"
	@echo "Build: $(BUILD_NUMBER)"
	@echo "Tag: $(TAG)"
	@echo "App: $(APP)"
	@echo "Archive: $(ZIP)"

clean:
	rm -rf "$(BUILD_DIR)" "$(DIST_DIR)"
