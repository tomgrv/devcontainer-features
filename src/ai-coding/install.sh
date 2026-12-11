#!/bin/sh

### Install this feature; persona (engineer | chief-of-staff | reviewer | releaser, comma separated) selects the
### stubs-<persona>/ and seeds-<persona>/ variants. repoType (functional | harness) is the deprecated spelling.
persona=${PERSONA:-}
if [ -z "$persona" ]; then
    case "${REPOTYPE:-functional}" in
    harness) persona=chief-of-staff ;;
    *) persona=engineer ;;
    esac
fi
feature-install -v "$persona" $0
