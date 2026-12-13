#!/bin/sh

### Install this feature; persona (engineer | chief-of-staff | reviewer | releaser, comma separated) selects the
### stubs-<persona>/ and seeds-<persona>/ variants.
feature-install -v "${PERSONA:-engineer}" $0
