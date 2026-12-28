.DEFAULT_GOAL := check
export CHECK_TIMEOUT_SECONDS CHECK_MEMORY CHECK_SCRATCH_SIZE CHECK_WORK_SIZE CHECK_TMP_SIZE

.PHONY: check lint test package
check lint test:
	@./tests/container/check-stock $@

# Builds dist/SteamControllerCompanion-<version>.zip, laid out for the AddOns folder.
package:
	@./scripts/package
