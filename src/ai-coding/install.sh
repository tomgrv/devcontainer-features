#!/bin/sh

### Install this feature; repoType (harness | functional) selects the stubs-<type>/ and seeds-<type>/ variant
feature-install -v "${REPOTYPE:-functional}" $0
