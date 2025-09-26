# =============================================================================
# Makefile - Build and test targets for clonezilla-hyperv project
# =============================================================================

.PHONY: help lint fmt test clean install check deps

# Default target
help: ## Show this help message
	@echo "Available targets:"
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "  %-12s %s\n", $$1, $$2}'

# Lint all shell scripts
lint: ## Run shellcheck on all shell scripts
	@echo "Running shellcheck..."
	@find bin lib -name "*.sh" -o -type f -executable | xargs shellcheck -x -s bash
	@echo "Shellcheck passed!"

# Format all shell scripts  
fmt: ## Format all shell scripts with shfmt
	@echo "Formatting shell scripts..."
	@find bin lib -name "*.sh" -o -type f -executable | xargs shfmt -w -i 2 -ci -sr
	@echo "Formatting complete!"

# Check formatting without making changes
check-fmt: ## Check if shell scripts are properly formatted
	@echo "Checking formatting..."
	@find bin lib -name "*.sh" -o -type f -executable | xargs shfmt -d -i 2 -ci -sr
	@echo "Format check complete!"

# Run tests
test: ## Run bats tests
	@echo "Running tests..."
	@if command -v bats >/dev/null 2>&1; then \
		bats test/; \
	else \
		echo "Error: bats not found. Install with: npm install -g bats"; \
		exit 1; \
	fi

# Check dependencies
deps: ## Check if required tools are installed
	@echo "Checking dependencies..."
	@command -v shellcheck >/dev/null 2>&1 || (echo "Error: shellcheck not found" && exit 1)
	@command -v shfmt >/dev/null 2>&1 || (echo "Error: shfmt not found" && exit 1)
	@command -v bats >/dev/null 2>&1 || (echo "Warning: bats not found (optional for testing)")
	@echo "Dependencies check complete!"

# Full check (lint + format check + test)
check: deps lint check-fmt test ## Run all checks (lint, format, test)
	@echo "All checks passed!"

# Clean up temporary files
clean: ## Clean up temporary and generated files
	@echo "Cleaning up..."
	@rm -rf work/ output/ *.log
	@find . -name "*.tmp" -delete
	@echo "Cleanup complete!"

# Install script to system (requires root)
install: ## Install script to /usr/local/bin (requires sudo)
	@echo "Installing clonezilla-hyperv..."
	@sudo install -m 755 bin/clonezilla-hyperv /usr/local/bin/
	@sudo mkdir -p /usr/local/etc/clonezilla-hyperv
	@sudo install -m 644 etc/clonezilla-hyperv.conf /usr/local/etc/clonezilla-hyperv/
	@echo "Installation complete!"

# Uninstall script from system
uninstall: ## Uninstall script from /usr/local/bin (requires sudo)
	@echo "Uninstalling clonezilla-hyperv..."
	@sudo rm -f /usr/local/bin/clonezilla-hyperv
	@sudo rm -rf /usr/local/etc/clonezilla-hyperv
	@echo "Uninstall complete!"

# Development setup
dev-setup: ## Set up development environment
	@echo "Setting up development environment..."
	@mkdir -p work output env
	@chmod +x bin/clonezilla-hyperv
	@echo "Development setup complete!"

# Create example local config
example-config: ## Create example local configuration file
	@echo "Creating example local config..."
	@mkdir -p env
	@echo '# Local configuration overrides for clonezilla-hyperv' > env/clonezilla-hyperv.local
	@echo '# This file is gitignored and safe for local customization' >> env/clonezilla-hyperv.local
	@echo '' >> env/clonezilla-hyperv.local
	@echo '# Example: Set default ISO URL' >> env/clonezilla-hyperv.local
	@echo '# ISO_URL="https://downloads.sourceforge.net/clonezilla/clonezilla-live-3.2.2-15-amd64.iso"' >> env/clonezilla-hyperv.local
	@echo '' >> env/clonezilla-hyperv.local
	@echo '# Example: Change default directories' >> env/clonezilla-hyperv.local
	@echo '# OUTPUT_DIR="/tftpboot/clonezilla-hyperv"' >> env/clonezilla-hyperv.local
	@echo '# WORK_DIR="/tmp/clonezilla-work"' >> env/clonezilla-hyperv.local
	@echo '' >> env/clonezilla-hyperv.local
	@echo '# Example: Enable debug logging' >> env/clonezilla-hyperv.local
	@echo '# LOG_LEVEL=0' >> env/clonezilla-hyperv.local
	@echo "Example config created at env/clonezilla-hyperv.local"

# Show project structure
tree: ## Show project directory structure
	@echo "Project structure:"
	@tree -a -I '.git|.vscode' . 2>/dev/null || find . -type d | grep -v '\.git\|\.vscode' | sort