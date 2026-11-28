# This file is licensed under the Affero General Public License version 3 or
# later. See the COPYING file.
SRCDIR = .
ABSSRCDIR = $(CURDIR)
DEV_LIB_DIR = $(ABSSRCDIR)/dev-scripts/lib

TS_PHP_SOURCE_DIRS = lib
SHARED_VENDOR_BIN = 1

include $(DEV_LIB_DIR)/makefile/app.mk
include $(DEV_LIB_DIR)/makefile/phpunit.mk

app-toolkit: vendor-scoped/autoload.php
.PHONY: app-toolkit

toolkit-l10n: app-toolkit
vue-components-l10n: node_modules

unit-tests integration-tests: $(PHPUNIT)
