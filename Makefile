.DEFAULT_GOAL := help

.PHONY: help bootstrap dry-run doctor verify lint test format

help:
	@echo "mac-bootstrap"
	@echo "  make bootstrap  Run the bootstrap"
	@echo "  make dry-run    Preview all bootstrap actions"
	@echo "  make doctor     Report installed tool health"
	@echo "  make verify     Verify the completed environment"
	@echo "  make lint       Run shellcheck and formatting checks"
	@echo "  make test       Run dependency-free shell tests"
	@echo "  make format     Format shell files"

bootstrap:
	./bootstrap.sh

dry-run:
	./bootstrap.sh --dry-run

doctor:
	./scripts/doctor.sh

verify:
	./scripts/verify.sh

lint:
	shellcheck bootstrap.sh scripts/*.sh scripts/lib/*.sh scripts/install/*.sh scripts/configure/*.sh scripts/verify/*.sh tests/*.sh
	shfmt -d -i 2 -ci bootstrap.sh scripts/*.sh scripts/lib/*.sh scripts/install/*.sh scripts/configure/*.sh scripts/verify/*.sh tests/*.sh

test:
	./tests/run.sh

format:
	shfmt -w -i 2 -ci bootstrap.sh scripts/*.sh scripts/lib/*.sh scripts/install/*.sh scripts/configure/*.sh scripts/verify/*.sh tests/*.sh
