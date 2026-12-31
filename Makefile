clean:
	fvm flutter clean
	fvm flutter pub get
	fvm dart run build_runner clean
	fvm dart run build_runner build --delete-conflicting-outputs

gen:
	fvm flutter gen-l10n
	# fvm dart run build_runner clean
	fvm dart run build_runner build --delete-conflicting-outputs

gen-app-icon:
	fvm dart run flutter_launcher_icons

l10n:
	fvm flutter gen-l10n

format:
	fvm dart format .

env:
	./scripts/restore-env-configs.sh dev

# `dart pub get`, not `flutter pub get`: on unpatched plugins the latter brings
# the Podfiles back.
patch-plugins:
	fvm dart pub get
	./scripts/patch-plugins.sh

build-apk: patch-plugins
	fvm flutter build apk --release \
		--target-platform android-arm64 \
		--dart-define-from-file envs/dev/dart-define.env \
		--obfuscate --split-debug-info=build/obfuscate

# BYPASS_PERMISSION_LOCATION_ALWAYS compiles the "always" location request out of
# geolocator_apple, so App Store Connect does not ask for its usage description.
build-ipa: patch-plugins
	BYPASS_PERMISSION_LOCATION_ALWAYS=1 fvm flutter build ipa --release \
		--dart-define-from-file envs/dev/dart-define.env \
		--obfuscate --split-debug-info=build/obfuscate \
		--export-options-plist=ios/options/ExportOptionsDevStore.plist

build-macos: patch-plugins
	fvm flutter build macos \
		--dart-define-from-file envs/dev/dart-define.env \
		--obfuscate --split-debug-info=build/obfuscate \
		--build-name 1.0.0 --build-number 1

build-windows:
	fvm flutter build windows --release \
		--dart-define-from-file envs/dev/dart-define.env \
		--obfuscate --split-debug-info=build/obfuscate/windows

build-windows-installer:
	powershell -NoProfile -ExecutionPolicy Bypass -File scripts/build-windows-installer.ps1

# git delete all local branch without remote branch
delete-local-branch:
	git fetch --prune
	git branch -vv | grep ': gone]' | awk '{print $1}' | xargs git branch -D
