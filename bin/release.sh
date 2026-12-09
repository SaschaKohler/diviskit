#!/usr/bin/env bash
# release.sh — Diviskit plugin release pipeline.
#
#   bin/release.sh <slug> <version> [--staging] [--prod] [--push] [--tested <wp>]
#                  [--changelog "<html>"] [--tests] [--skip-tests] [--dry-run]
#
# Source of truth: the suite repos (Active_Projects/diviskit = free,
# Active_Projects/diviskit-pro = payware). This script works from any of
# the three locations (site repo bin/ or either suite repo bin/) and from
# a git worktree of the free repo (then the worktree is the free source).
#
# Steps: bump Version header + version constant (+ readme.txt Stable tag,
# + Claude bundle plugin.json) IN THE REPO → rsync to wp-content/plugins
# (dev site) → php -l → zip → attach to dev store (ddev) + license meta →
# optionally staging / prod (kubectl pod) → optionally commit+push the
# source repo (and site repo mirror).
#
# Store meta written on every attach: version, update download, enabled,
# requires / requires_php (read from the plugin header — never hardcoded),
# plus tested / changelog when passed.
#
# Env overrides:
#   DIVISKIT_SHOP_DIR   dev site checkout (default: ../diviskit-shop)
#   STAGING_NS / PROD_NS  k8s namespaces (default: wordpress-diviskit-staging
#                       / wordpress-diviskit-shop — the shop.diviskit.com store)
set -euo pipefail
cd "$(dirname "$0")/.."
ROOT=$PWD
die() { echo "error: $*" >&2; exit 1; }

# ---- locate site + suite repos -----------------------------------------
# Works from diviskit-shop/bin, <suite-repo>/bin or a worktree of a suite
# repo (worktrees live elsewhere, so fall back to the main checkout's
# location via git's common dir).
if [ -n "${DIVISKIT_SHOP_DIR:-}" ]; then
  SITE=$DIVISKIT_SHOP_DIR
elif [ -d "$ROOT/wp-content" ]; then
  SITE=$ROOT
elif [ -d "$ROOT/../diviskit-shop" ]; then
  SITE="$ROOT/../diviskit-shop"
else
  MAIN_CHECKOUT=$(cd "$(git -C "$ROOT" rev-parse --git-common-dir 2>/dev/null)/.." 2>/dev/null && pwd) || true
  SITE="${MAIN_CHECKOUT:-$ROOT}/../diviskit-shop"
fi
[ -d "$SITE" ] || die "dev site not found ($SITE) — set DIVISKIT_SHOP_DIR"
SITE=$(cd "$SITE" && pwd)
AP=$(cd "$SITE/.." && pwd)
FREE_REPO="$AP/diviskit"
PRO_REPO="$AP/diviskit-pro"
# Running from a worktree of the free repo: release that worktree.
if [ ! -d "$ROOT/wp-content" ] && [ -f "$ROOT/plugins/diviskit-agent/diviskit-agent.php" ]; then
  FREE_REPO=$ROOT
fi
[ -d "$FREE_REPO" ] && [ -d "$PRO_REPO" ] || die "suite repos not found next to $SITE"

# ---- args -------------------------------------------------------------
SLUG=${1:-}; VERSION=${2:-}; shift 2 || true
STAGING=0; PROD=0; PUSH=0; TESTED=""; CHANGELOG=""
FORCE_TESTS=0; SKIP_TESTS=0; DRY_RUN=0
while [ $# -gt 0 ]; do
  case "$1" in
    --staging) STAGING=1 ;;
    --prod) PROD=1 ;;
    --push) PUSH=1 ;;
    --tested) TESTED=$2; shift ;;
    --changelog) CHANGELOG=$2; shift ;;
    --tests) FORCE_TESTS=1 ;;
    --skip-tests) SKIP_TESTS=1 ;;
    --dry-run) DRY_RUN=1 ;;
    *) die "unknown arg $1" ;;
  esac; shift
done
[ -n "$SLUG" ] && [ -n "$VERSION" ] || die "usage: release.sh <slug> <version> [--staging] [--prod] [--push] [--tested <wp>] [--changelog <html>] [--tests] [--skip-tests] [--dry-run]"
[[ "$VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || die "version must be X.Y.Z (got $VERSION)"

# ---- per-plugin config -------------------------------------------------
# BUNDLE=1: free plugins that also ship inside the pro suite repo.
case "$SLUG" in
  diviskit-agent)           MAIN=diviskit-agent.php;            PID=344; VCONST="const VERSION";            PUBLIC=1; BUNDLE=1 ;;
  diviskit-design-library)  MAIN=diviskit-design-library.php;   PID=319; VCONST="const VERSION";            PUBLIC=1; BUNDLE=1 ;;
  # diviskit-optin moved to its own repo (../diviskit-optin) at 0.5.0 — release via git tag + wp.org deploy action.
  diviskit-pro)             MAIN=diviskit-pro.php;              PID=318; VCONST="DIVISKIT_PRO_VERSION";     PUBLIC=0; BUNDLE=0 ;;
  diviskit-consent)         MAIN=diviskit-consent.php;          PID=317; VCONST="DIVISKIT_CONSENT_VERSION"; PUBLIC=0; BUNDLE=0 ;;
  vendokit)                 MAIN=vendokit.php;                  PID=320; VCONST="VK_VERSION";               PUBLIC=0; BUNDLE=0 ;;
  vendokit-divi)            MAIN=vendokit-divi.php;             PID=320; VCONST="VKD_VERSION";              PUBLIC=0; BUNDLE=0 ;;
  vendokit-support)         MAIN=vendokit-support.php;          PID=320; VCONST="VKS_VERSION";              PUBLIC=0; BUNDLE=0 ;;
  *) die "unknown slug $SLUG" ;;
esac
if [ "$PUBLIC" = "1" ]; then SRC_REPO=$FREE_REPO; else SRC_REPO=$PRO_REPO; fi
SRC="$SRC_REPO/plugins/$SLUG"
PDIR="wp-content/plugins/$SLUG"
[ -f "$SRC/$MAIN" ] || die "missing $SRC/$MAIN"
# Claude marketplace bundle for this plugin (only diviskit-agent today).
CLAUDE_BUNDLE="$SRC_REPO/claude/$SLUG"
PLUGIN_JSON="$CLAUDE_BUNDLE/.claude-plugin/plugin.json"

# Header-derived store meta (WP plugin header fields).
header_field() { sed -nE "s/^[[:space:]]*\*?[[:space:]]*$1:[[:space:]]*([0-9][0-9.]*).*/\1/p" "$SRC/$MAIN" | head -1; }
REQ_PHP=$(header_field "Requires PHP")
REQ_WP=$(header_field "Requires at least")

STAGING_NS=${STAGING_NS:-wordpress-diviskit-staging}
PROD_NS=${PROD_NS:-wordpress-diviskit-shop}

# Release zips live in a tool-neutral, self-ignoring dir inside the site
# docroot (must be inside it: ddev wp eval reads the zip in-container).
ZIP_DIR_REL=".diviskit/tmp/release-zips"
ZIP_DIR="$SITE/$ZIP_DIR_REL"
ZIP="$ZIP_DIR/$SLUG.zip"
ZIP_IN_CONTAINER="/var/www/html/$ZIP_DIR_REL/$SLUG.zip"

if [ "$DRY_RUN" = "1" ]; then
  cat <<EOF
dry run — nothing is changed
  slug / version   $SLUG $(sed -nE 's/^[[:space:]]*\*[[:space:]]*Version:[[:space:]]*([0-9.]+).*/\1/p' "$SRC/$MAIN" | head -1) → $VERSION
  source           $SRC ($MAIN, const: $VCONST)
  site             $SITE/$PDIR
  pro mirror       $([ "$BUNDLE" = "1" ] && echo "$PRO_REPO/plugins/$SLUG" || echo "-")
  readme.txt       $([ -f "$SRC/readme.txt" ] && echo "Stable tag → $VERSION" || echo "-")
  claude bundle    $([ -f "$PLUGIN_JSON" ] && echo "$PLUGIN_JSON → $VERSION$([ "$BUNDLE" = "1" ] && echo " (+ mirror to $PRO_REPO/claude/$SLUG)")" || echo "-")
  zip              $ZIP
  store product    $PID — requires_php=${REQ_PHP:-<unset>} requires=${REQ_WP:-<unset>} tested=${TESTED:-<unchanged>}
  e2e gate         $([ "$SKIP_TESTS" != "1" ] && { [ "$SLUG" = "diviskit-agent" ] || [ "$FORCE_TESTS" = "1" ]; } && echo yes || echo no)
  dev store        ddev (diviskit-shop)
  staging          $([ "$STAGING" = "1" ] && echo "kubectl -n $STAGING_NS" || echo no)
  prod             $([ "$PROD" = "1" ] && echo "kubectl -n $PROD_NS" || echo no)
  push             $([ "$PUSH" = "1" ] && echo yes || echo no)
EOF
  exit 0
fi

# ---- 1. bump in repo (source of truth) ----------------------------------
echo "==> bump $SLUG → $VERSION ($SRC_REPO)"
sed -i '' -E "s/^([[:space:]]*\*[[:space:]]*Version: )[0-9]+\.[0-9]+\.[0-9]+/\1$VERSION/" "$SRC/$MAIN"
sed -i '' -E "/$VCONST/s/'[0-9]+\.[0-9]+\.[0-9]+'/'$VERSION'/" "$SRC/$MAIN"
grep -nE "Version: |$VCONST" "$SRC/$MAIN" | grep "$VERSION" || die "version bump failed — check $SRC/$MAIN"
if [ -f "$SRC/readme.txt" ]; then
  sed -i '' -E "s/^(Stable tag: *)[0-9]+\.[0-9]+\.[0-9]+/\1$VERSION/" "$SRC/readme.txt"
  grep -q "^Stable tag: *$VERSION" "$SRC/readme.txt" || die "Stable tag bump failed — check $SRC/readme.txt"
fi
if [ -f "$PLUGIN_JSON" ]; then
  sed -i '' -E "s/(\"version\"[[:space:]]*:[[:space:]]*\")[0-9]+\.[0-9]+\.[0-9]+(\")/\1$VERSION\2/" "$PLUGIN_JSON"
  grep -q "\"version\": *\"$VERSION\"" "$PLUGIN_JSON" || die "plugin.json bump failed — check $PLUGIN_JSON"
fi

# ---- 2. sync repo → site (+ pro-repo bundle mirror for free plugins) ----
echo "==> sync → $PDIR"
rsync -a --delete --exclude '.DS_Store' --exclude '__MACOSX' "$SRC/" "$SITE/$PDIR/"
if [ "$BUNDLE" = "1" ]; then
  rsync -a --delete --exclude '.DS_Store' --exclude '__MACOSX' "$SRC/" "$PRO_REPO/plugins/$SLUG/"
  if [ -d "$CLAUDE_BUNDLE" ] && [ -d "$PRO_REPO/claude/$SLUG" ]; then
    rsync -a --delete --exclude '.DS_Store' "$CLAUDE_BUNDLE/" "$PRO_REPO/claude/$SLUG/"
  fi
fi

# ---- 3. lint -----------------------------------------------------------
echo "==> php -l"
LINT_LOG=$(mktemp -t release-lint)
(cd "$SITE" && ddev exec bash -c "find /var/www/html/$PDIR -name '*.php' -print0 | xargs -0 -n1 php -l 2>&1 | grep -v 'No syntax errors' || true") | tee "$LINT_LOG"
grep -q "Parse error\|Fatal" "$LINT_LOG" && die "php lint failed"

# ---- 3b. e2e gate --------------------------------------------------------
# Playwright suite tests/e2e covers the full install chain: fresh DDEV
# instance (WP + Divi + plugin zip), REST handshake, skills bundles and
# diviskit-mcp. Runs by default for diviskit-agent (the plugin it tests);
# --tests forces it for any slug, --skip-tests bypasses. Needs the
# diviskit-test DDEV site running + Docker.
if [ "$SKIP_TESTS" != "1" ] && { [ "$SLUG" = "diviskit-agent" ] || [ "$FORCE_TESTS" = "1" ]; }; then
  echo "==> e2e gate (tests/e2e)"
  ( cd "$FREE_REPO/tests/e2e" \
    && { [ -d node_modules ] || npm install --no-audit --no-fund; } \
    && npx playwright test ) || die "e2e gate failed — fix the failure or re-run with --skip-tests"
fi

# ---- 4. zip ------------------------------------------------------------
echo "==> zip"
mkdir -p "$ZIP_DIR"
[ -f "$SITE/.diviskit/tmp/.gitignore" ] || printf '*\n' > "$SITE/.diviskit/tmp/.gitignore"
rm -f "$ZIP"
(cd "$SITE/wp-content/plugins" && zip -qr "$ZIP" "$SLUG" -x "*.DS_Store" "$SLUG/vendor/*" "$SLUG/tests/*" "$SLUG/composer.json" "$SLUG/composer.lock" "$SLUG/phpunit.xml*" "$SLUG/.gitignore" "$SLUG/.phpunit*")
ls -la "$ZIP" | awk '{print $5, $9}'
# keep the top-level zip in the suite repo(s) fresh
cp "$ZIP" "$SRC_REPO/$SLUG.zip"
if [ "$BUNDLE" = "1" ]; then cp "$ZIP" "$PRO_REPO/$SLUG.zip"; fi

# ---- store meta (shared by dev / staging / prod) -------------------------
# Satellites (vendokit-divi, vendokit-support) carry their own version meta
# (_vk_license_version_<slug>) and do NOT move the product's update download
# or requires* meta — those belong to the product's main plugin (vendokit).
SATELLITE=0
if [ "$SLUG" = "vendokit-divi" ] || [ "$SLUG" = "vendokit-support" ]; then SATELLITE=1; fi
META_EXTRA=""
[ -n "$TESTED" ]    && META_EXTRA="$META_EXTRA update_post_meta(\$pid, \"_vk_license_tested\", \"$TESTED\");"
[ -n "$CHANGELOG" ] && META_EXTRA="$META_EXTRA update_post_meta(\$pid, \"_vk_license_changelog\", \"$CHANGELOG\");"
if [ "$SATELLITE" = "1" ]; then
  VERMETA="_vk_license_version_$SLUG"; UPD_DL=""
else
  VERMETA="_vk_license_version"
  UPD_DL="update_post_meta(\$pid, \"_vk_license_update_download_id\", (int)\$row[\"id\"]); update_post_meta(\$pid, \"_vk_license_enabled\", \"yes\");"
  [ -n "$REQ_PHP" ] && META_EXTRA="$META_EXTRA update_post_meta(\$pid, \"_vk_license_requires_php\", \"$REQ_PHP\");"
  [ -n "$REQ_WP" ]  && META_EXTRA="$META_EXTRA update_post_meta(\$pid, \"_vk_license_requires\", \"$REQ_WP\");"
fi
# PHP body run inside WordPress; $1 = zip path as seen by that PHP process.
attach_php() {
  cat <<PHP
\$pid=$PID; \$row = Vendokit_Downloads::attach(\$pid, "$1", ["title"=>"$SLUG","file_name"=>"$SLUG.zip"]);
if (is_wp_error(\$row)) { fwrite(STDERR, \$row->get_error_message()); exit(1); }
$UPD_DL
update_post_meta(\$pid, "$VERMETA", "$VERSION");$META_EXTRA
echo "dl {\$row["id"]} ver $VERSION\n";
PHP
}

# ---- 5. attach dev store ----------------------------------------------
if [ -n "$PID" ]; then
  echo "==> attach dev store (product $PID)"
  (cd "$SITE" && ddev wp eval "$(attach_php "$ZIP_IN_CONTAINER")")
else
  echo "==> no store product for $SLUG — skipping store attach"
fi

# ---- 6. attach staging / prod (kubectl) ---------------------------------
attach_k8s() {
  local label=$1 ns=$2 pod
  echo "==> attach $label (ns $ns, product $PID)"
  pod=$(kubectl -n "$ns" get pod -l app=diviskit --field-selector=status.phase=Running -o jsonpath='{.items[0].metadata.name}')
  [ -n "$pod" ] || die "no running app=diviskit pod in $ns"
  kubectl -n "$ns" cp "$ZIP" "$pod:/tmp/$SLUG.zip"
  # PHP via stdin: no shell quoting of the eval body.
  { printf '<?php\ndefine("WP_USE_THEMES", false); require "/var/www/html/wp-load.php";\n'; attach_php "/tmp/$SLUG.zip"; } \
    | kubectl -n "$ns" exec -i "$pod" -- su -s /bin/sh www-data -c "php"
  kubectl -n "$ns" exec "$pod" -- rm -f "/tmp/$SLUG.zip"
}
if [ -n "$PID" ]; then
  [ "$STAGING" = "1" ] && attach_k8s staging "$STAGING_NS"
  if [ "$PROD" = "1" ]; then
    attach_k8s prod "$PROD_NS"
    echo "    prod check: curl -s -X POST https://shop.diviskit.com/vendokit-license/get_license_version -d 'item=$SLUG&current_version=0.0.1'"
  fi
fi

# ---- 7. commit+push ----------------------------------------------------
if [ "$PUSH" = "1" ]; then
  echo "==> commit + push"
  REPOS=("$SRC_REPO")
  if [ "$BUNDLE" = "1" ]; then REPOS+=("$PRO_REPO"); fi
  for repo in "${REPOS[@]}"; do
    paths=("plugins/$SLUG" "$SLUG.zip")
    [ -d "$repo/claude/$SLUG" ] && paths+=("claude/$SLUG")
    (cd "$repo" && git add "${paths[@]}" && { git commit -m "$SLUG $VERSION" || true; } && git push)
  done
  (cd "$SITE" && git add "$PDIR" && { git commit -m "$SLUG $VERSION release" || echo "  (site repo: nothing to commit)"; } && git push)
fi

cat <<EOF

done. verify:
  curl -sk -X POST 'https://diviskit-shop.ddev.site/vendokit-license/get_license_version' \
    -d 'item=$SLUG&current_version=0.0.1' | python3 -m json.tool | grep -E 'new_version|package|requires'
  # client site: clear dklc_update_$SLUG + update_plugins transients → Dashboard → Updates
EOF
