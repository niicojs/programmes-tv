#!/bin/sh
# Déclenche le build nightly "programmes-tv" sur GitHub Actions.
# À installer sur le Linux qui sert d'horloge, lancé par cron (scripts/nightly.cron).
set -eu

REPO="niicojs/programmes-tv"
WORKFLOW="nightly.yml"
BRANCH="main"
TOKEN_FILE="/opt/programmes-tv/programmes-tv.env"
LOG="/opt/programmes-tv/programmes-tv-nightly.log"

log() {
	echo "$(date -Is) $*" >>"$LOG"
}

log "déclenchement du build nightly"

if [ -f "$TOKEN_FILE" ]; then
	log "using token file"
	# Chemin recommandé : un jeton GitHub dédié, portée "Actions : Read and write".
	. "$TOKEN_FILE"
	curl -fsS -X POST \
		-H "Authorization: Bearer $GITHUB_TOKEN" \
		-H "Accept: application/vnd.github+json" \
		-H "X-GitHub-Api-Version: 2022-11-28" \
		"https://api.github.com/repos/$REPO/actions/workflows/$WORKFLOW/dispatches" \
		-d "{\"ref\":\"$BRANCH\"}" >>"$LOG" 2>&1
elif command -v gh >/dev/null 2>&1; then
	# Alternative : gh installé et authentifié sur cette machine.
	gh workflow run "$WORKFLOW" -R "$REPO" --ref "$BRANCH" >>"$LOG" 2>&1
else
	log "ERREUR: aucun jeton ($TOKEN_FILE) ni gh disponible"
	exit 1
fi

log "déclenchement terminé"
