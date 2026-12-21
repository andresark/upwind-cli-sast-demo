.PHONY: install-cli scan scan-json scan-no-console scan-scope scan-full scan-subdir scan-pr-gate help

help:
	@echo "Upwind CLI SAST demo"
	@echo "  make install-cli      Download the shiftleft binary into .tools/"
	@echo "  make scan             Full-repo SAST scan (console upload)"
	@echo "  make scan-json        Full-repo scan plus --output-sast-json"
	@echo "  make scan-no-console  Local SAST scan; nothing sent for SAST findings"
	@echo "  make scan-scope       Full repo vs subdirectory vs --exclude-paths"
	@echo "  make scan-pr-gate     PR gate flags; set PR_ID=..."
	@echo
	@echo "Export UPWIND_CLIENT_ID and UPWIND_CLIENT_SECRET first."

install-cli:
	./scripts/install-cli.sh

scan:
	./scripts/scan-local.sh

scan-json:
	./scripts/scan-json.sh

scan-no-console:
	./scripts/scan-no-console.sh

scan-scope:
	./scripts/scan-scope.sh

# Aliases that match the README map.
scan-full: scan

scan-subdir:
	@echo "Use make scan-scope to run full-repo and subdirectory scans together."
	./scripts/scan-scope.sh

scan-pr-gate:
	./scripts/scan-pr-gate.sh
