APP := .build/ReadingForNerds.app
# A stable signing identity keeps the Accessibility grant across rebuilds; ad-hoc signing resets it every build.
SIGN ?= $(or $(shell security find-identity -p codesigning -v | awk -F'"' '/Apple Development/ {print $$2; exit}'),-)

# Swift Testing under the Command Line Tools alone (no Xcode): the tools ship Testing.framework, but
# SwiftPM does not look where it is, so plain `swift test` fails with "no such module 'Testing'".
# Point the compiler, the linker and the loader at it. With Xcode installed these flags are harmless.
CLT := /Library/Developer/CommandLineTools/Library/Developer
TESTING_FLAGS := -Xswiftc -F$(CLT)/Frameworks -Xlinker -F$(CLT)/Frameworks \
	-Xlinker -rpath -Xlinker $(CLT)/Frameworks -Xlinker -rpath -Xlinker $(CLT)/usr/lib

.PHONY: app install test

app:
	swift build -c release
	rm -rf $(APP) && mkdir -p $(APP)/Contents/MacOS
	cp .build/release/ReadingForNerds $(APP)/Contents/MacOS/
	cp Info.plist $(APP)/Contents/
	codesign --force --sign "$(SIGN)" $(APP)

install: app
	pkill -x ReadingForNerds || true
	rm -rf ~/Applications/ReadingForNerds.app
	cp -R $(APP) ~/Applications/
	open ~/Applications/ReadingForNerds.app

test:
	swift test $(TESTING_FLAGS)
