# Copyright Authors of KhulnaSoft
# SPDX-License-Identifier: Apache-2.0

.PHONY: metrics
metrics:
	@for f in metrics/*.json; do \
		[ -e "$$f" ] || continue; \
		jq -r '"\(.week): total=\(.counts.total) closed=\(.counts.closed) locked=\(.counts.locked) answered=\(.counts.answered) median_first_response_h=\(.median_first_response_hours // "n/a")"' "$$f"; \
	done
