# Fan Control System Makefile
# Provides common development and build tasks

.PHONY: help build build-release clean test install package package-all package-arch package-deb package-rpm run run-release

# Configuration
PACKAGE_NAME=fanctl
VERSION=0.1.0
BUILD_DIR=build

# Default target
help:
	@echo "Available targets:"
	@echo "  build           - Build debug version"
	@echo "  build-release   - Build release version"
	@echo "  clean           - Clean build artifacts"
	@echo "  test            - Run tests"
	@echo "  run             - Run debug version"
	@echo "  run-release     - Run release version"
	@echo "  install         - Install to system"
	@echo "  package         - Build packages"
	@echo "  package-all     - Build all package types"
	@echo "  package-arch    - Build Arch package"
	@echo "  package-deb     - Build Debian package"
	@echo "  package-rpm     - Build RPM package"

# Build targets
build:
	cargo build

build-release:
	cargo build --release

# Clean target
clean:
	cargo clean
	rm -rf $(BUILD_DIR)

# Test target
test:
	cargo test

# Run targets
run:
	cargo run

run-release:
	cargo run --release

# Install target
install:
	sudo cp target/release/fanctl /usr/bin/
	sudo cp fanctl.conf /etc/
	sudo cp 99-fanctl.rules /lib/udev/rules.d/
	sudo cp fanctl.service /usr/lib/systemd/system/
	sudo systemctl daemon-reload
	sudo systemctl enable fanctl.service
	@echo "Installation completed. Run 'sudo systemctl start fanctl' to start the service."

# Package targets
package:
	./package.sh

package-all:
	./package.sh

package-arch:
	fpm -s dir -t pacman \
		-n $(PACKAGE_NAME) \
		-v $(VERSION) \
		-m "Marck C.G. <marck@katalyst.tech>" \
		--description "ThinkPad fan control system with temperature-based speed management" \
		--url "https://github.com/marckcg/fanctl" \
		--license "MIT" \
		--depends "rust" \
		--depends "udev" \
		--after-install postinstall.sh \
		-C build/package-root \
		-p $(BUILD_DIR)/ \
		usr/bin/fanctl \
		etc/fanctl.conf \
		lib/udev/rules.d/99-fanctl.rules \
		usr/share/doc/fanctl/README.md \
		usr/lib/systemd/system/fanctl.service

package-deb:
	fpm -s dir -t deb \
		-n $(PACKAGE_NAME) \
		-v $(VERSION) \
		-m "Marck C.G. <marck@katalyst.tech>" \
		--description "ThinkPad fan control system with temperature-based speed management" \
		--url "https://github.com/marckcg/fanctl" \
		--license "MIT" \
		--depends "udev" \
		--deb-systemd-restart-after-upgrade \
		--after-install postinstall.sh \
		-C build/package-root \
		-p $(BUILD_DIR)/ \
		usr/bin/fanctl \
		etc/fanctl.conf \
		lib/udev/rules.d/99-fanctl.rules \
		usr/share/doc/fanctl/README.md \
		usr/lib/systemd/system/fanctl.service

package-rpm:
	fpm -s dir -t rpm \
		-n $(PACKAGE_NAME) \
		-v $(VERSION) \
		-m "Marck C.G. <marck@katalyst.tech>" \
		--description "ThinkPad fan control system with temperature-based speed management" \
		--url "https://github.com/marckcg/fanctl" \
		--license "MIT" \
		--depends "udev" \
		--after-install postinstall.sh \
		-C build/package-root \
		-p $(BUILD_DIR)/ \
		usr/bin/fanctl \
		etc/fanctl.conf \
		lib/udev/rules.d/99-fanctl.rules \
		usr/share/doc/fanctl/README.md \
		usr/lib/systemd/system/fanctl.service