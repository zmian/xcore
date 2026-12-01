#!/usr/bin/env bash
# Ensures DEPENDENCY_LAYOUT.md matches Swift/Dependencies on disk.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
LAYOUT="$ROOT/docs/architecture/DEPENDENCY_LAYOUT.md"
REGISTRY="$ROOT/docs/architecture/DEPENDENCY_REGISTRY.md"
DEPS="$ROOT/Sources/Xcore/Swift/Dependencies"

live_subfolders="$(find "$DEPS" -mindepth 1 -maxdepth 1 -type d | wc -l | tr -d ' ')"
live_root="$(find "$DEPS" -maxdepth 1 -name '*Client.swift' ! -name 'EventsClient.swift' | wc -l | tr -d ' ')"
doc_subfolders="$(rg -o 'Total subfolders: [0-9]+' "$LAYOUT" | head -1 | rg -o '[0-9]+' || true)"
doc_root="$(rg -o 'Total production root clients: [0-9]+' "$LAYOUT" | head -1 | rg -o '[0-9]+' || true)"
doc_variant_splits="$(rg -o 'Total clients using split variant files: [0-9]+' "$LAYOUT" | head -1 | rg -o '[0-9]+' || true)"

if [[ -z "$doc_subfolders" || -z "$doc_root" ]]; then
  echo "Could not read totals from DEPENDENCY_LAYOUT.md"
  exit 1
fi

if ! rg -q 'DEPENDENCY_REGISTRY' "$LAYOUT"; then
  echo "DEPENDENCY_LAYOUT.md must link DEPENDENCY_REGISTRY.md"
  exit 1
fi

if ! rg -q 'LAYOUT_INDEXES' "$LAYOUT"; then
  echo "DEPENDENCY_LAYOUT.md must link LAYOUT_INDEXES.md (T-236)"
  exit 1
fi

if ! rg -q 'EVENTS_CLIENT' "$LAYOUT"; then
  echo "DEPENDENCY_LAYOUT.md must link EVENTS_CLIENT.md (T-211)"
  exit 1
fi

if ! rg -q 'T-366' "$LAYOUT" || ! rg -q 'not ADR 0004' "$LAYOUT"; then
  echo "DEPENDENCY_LAYOUT.md must distinguish EventsClient from ADR 0004 composites (T-371)"
  exit 1
fi

if ! rg -q 'live wiring|Live wiring' "$LAYOUT"; then
  echo "DEPENDENCY_LAYOUT.md must reference DEPENDENCY_REGISTRY live wiring (T-180)"
  exit 1
fi

if ! rg -q 'DEPENDENCY_LIVE_WIRING' "$LAYOUT"; then
  echo "DEPENDENCY_LAYOUT.md must link DEPENDENCY_LIVE_WIRING.md (T-269)"
  exit 1
fi

if ! rg -q 'DEPENDENCY_LAYOUT' "$REGISTRY"; then
  echo "DEPENDENCY_REGISTRY.md must link DEPENDENCY_LAYOUT.md (T-179)"
  exit 1
fi

if ! rg -q 'DEPENDENCY_LIVE_WIRING' "$REGISTRY"; then
  echo "DEPENDENCY_REGISTRY.md must link DEPENDENCY_LIVE_WIRING.md (T-265)"
  exit 1
fi

if [[ "$live_subfolders" != "$doc_subfolders" ]]; then
  echo "Dependency layout subfolders: $live_subfolders on disk, doc says $doc_subfolders"
  exit 1
fi

if [[ "$live_root" != "$doc_root" ]]; then
  echo "Dependency layout root clients: $live_root on disk, doc says $doc_root"
  exit 1
fi

if [[ -z "$doc_variant_splits" ]]; then
  echo "Could not read split variant file total from DEPENDENCY_LAYOUT.md"
  exit 1
fi

live_variant_splits=0
while IFS= read -r variant_dir; do
  [[ -z "$variant_dir" ]] && continue
  if compgen -G "$variant_dir/*+Noop.swift" >/dev/null && compgen -G "$variant_dir/*+Unimplemented.swift" >/dev/null; then
    live_variant_splits=$((live_variant_splits + 1))
  fi
done < <(find "$DEPS" -mindepth 1 -maxdepth 1 -type d)

if [[ "$live_variant_splits" != "$doc_variant_splits" ]]; then
  echo "Dependency variant split clients: $live_variant_splits on disk, doc says $doc_variant_splits"
  exit 1
fi

VARIANT_SPLIT_CLIENTS=(
  PushNotificationsClient
)

for folder in "${VARIANT_SPLIT_CLIENTS[@]}"; do
  dir="$DEPS/$folder"
  if [[ ! -d "$dir" ]]; then
    echo "Missing variant-split client folder $dir"
    exit 1
  fi
  if ! compgen -G "$dir/*+Noop.swift" >/dev/null || ! compgen -G "$dir/*+Unimplemented.swift" >/dev/null; then
    echo "$folder must keep +Noop and +Unimplemented variant files (T-185)"
    exit 1
  fi
done

if ((${#VARIANT_SPLIT_CLIENTS[@]} != doc_variant_splits)); then
  echo "VARIANT_SPLIT_CLIENTS (${#VARIANT_SPLIT_CLIENTS[@]}) must match DEPENDENCY_LAYOUT total $doc_variant_splits"
  exit 1
fi

VARIANT_SPLIT_DOC="$ROOT/docs/architecture/VARIANT_SPLIT_CLIENTS.md"
if [[ ! -f "$VARIANT_SPLIT_DOC" ]]; then
  echo "Missing docs/architecture/VARIANT_SPLIT_CLIENTS.md"
  exit 1
fi

variant_doc_total="$(rg -o 'Total: [0-9]+' "$VARIANT_SPLIT_DOC" | head -1 | rg -o '[0-9]+' || true)"
if [[ -z "$variant_doc_total" || "$variant_doc_total" != "$doc_variant_splits" ]]; then
  echo "VARIANT_SPLIT_CLIENTS.md total $variant_doc_total must match DEPENDENCY_LAYOUT $doc_variant_splits"
  exit 1
fi

for folder in "${VARIANT_SPLIT_CLIENTS[@]}"; do
  if ! rg -q "$folder" "$VARIANT_SPLIT_DOC"; then
    echo "VARIANT_SPLIT_CLIENTS.md must document $folder"
    exit 1
  fi
done

if ! rg -q 'PushNotificationResponseSnapshot' "$VARIANT_SPLIT_DOC"; then
  echo "VARIANT_SPLIT_CLIENTS.md must list PushNotificationResponseSnapshot.swift (T-555)"
  exit 1
fi

if [[ ! -f "$DEPS/PushNotificationsClient/PushNotificationResponseSnapshot.swift" ]]; then
  echo "Missing PushNotificationsClient/PushNotificationResponseSnapshot.swift (T-555)"
  exit 1
fi

APP_PHASE_DIR="$DEPS/AppPhase"
APP_PHASE_DOC="$ROOT/docs/architecture/APP_PHASE_CLIENT.md"
adr12_app_phase_files=(
  AppPhasePayloadSnapshotEncoding.swift
  AppPhaseRemoteNotificationPayload.swift
  AppPhaseLaunchAndOpenURLPayload.swift
  AppPhaseUserActivitySnapshot.swift
  PhaseForwarderAppDelegate.swift
  AppPhase+Conformances.swift
)
for f in "${adr12_app_phase_files[@]}"; do
  if [[ ! -f "$APP_PHASE_DIR/$f" ]]; then
    echo "Missing AppPhase/$f (ADR 0012 T-544)"
    exit 1
  fi
  if ! rg -qF "$f" "$APP_PHASE_DOC"; then
    echo "APP_PHASE_CLIENT.md must list AppPhase/$f (T-560)"
    exit 1
  fi
done

if ! rg -q 'Module layout' "$LAYOUT" || ! rg -q 'APP_PHASE_CLIENT' "$LAYOUT"; then
  echo "DEPENDENCY_LAYOUT.md must link APP_PHASE_CLIENT module layout (T-560)"
  exit 1
fi

subfolder_rows="$(awk '/^## Subfolders/,/^## Root-level/' "$LAYOUT" | rg '^\| `[^`]+/` \|' | wc -l | tr -d ' ')"
root_rows="$(awk '/^## Root-level/,/^## Templates/' "$LAYOUT" | rg '^\| `[^`]+` \|' | wc -l | tr -d ' ')"

if [[ "$subfolder_rows" != "$doc_subfolders" ]]; then
  echo "DEPENDENCY_LAYOUT subfolder table has $subfolder_rows rows, Total says $doc_subfolders"
  exit 1
fi

if [[ "$root_rows" != "$doc_root" ]]; then
  echo "DEPENDENCY_LAYOUT root client table has $root_rows rows, Total says $doc_root"
  exit 1
fi

if ! rg -q 'SessionCounterPondStorage' "$LAYOUT"; then
  echo "DEPENDENCY_LAYOUT.md must document SessionCounterPondStorage (T-170)"
  exit 1
fi

if [[ ! -f "$DEPS/SessionCounter/SessionCounterPondStorage.swift" ]]; then
  echo "Missing Swift/Dependencies/SessionCounter/SessionCounterPondStorage.swift"
  exit 1
fi

# Legacy top-level folders that end with Client (prefer domain names for new clients, T-189).
LEGACY_CLIENT_SUFFIX_FOLDERS=(
  AudioPlayerClient
  PushNotificationsClient
)

LEGACY_SUFFIX_DOC="$ROOT/docs/architecture/LEGACY_DEPENDENCY_FOLDER_SUFFIX.md"
if [[ ! -f "$LEGACY_SUFFIX_DOC" ]]; then
  echo "Missing docs/architecture/LEGACY_DEPENDENCY_FOLDER_SUFFIX.md"
  exit 1
fi

legacy_doc_total="$(rg -o 'Total: [0-9]+' "$LEGACY_SUFFIX_DOC" | head -1 | rg -o '[0-9]+' || true)"
if [[ -z "$legacy_doc_total" || "$legacy_doc_total" != "${#LEGACY_CLIENT_SUFFIX_FOLDERS[@]}" ]]; then
  echo "LEGACY_DEPENDENCY_FOLDER_SUFFIX.md total must be ${#LEGACY_CLIENT_SUFFIX_FOLDERS[@]} (got $legacy_doc_total)"
  exit 1
fi

for folder in "${LEGACY_CLIENT_SUFFIX_FOLDERS[@]}"; do
  if ! rg -q "$folder" "$LEGACY_SUFFIX_DOC"; then
    echo "LEGACY_DEPENDENCY_FOLDER_SUFFIX.md must document $folder"
    exit 1
  fi
done

for folder in "${LEGACY_CLIENT_SUFFIX_FOLDERS[@]}"; do
  if [[ ! -d "$DEPS/$folder" ]]; then
    echo "Missing legacy Client-suffix folder $DEPS/$folder"
    exit 1
  fi
done

while IFS= read -r domain_dir; do
  folder_name="$(basename "$domain_dir")"
  if [[ "$folder_name" == *Client ]]; then
    allowed=false
    for legacy in "${LEGACY_CLIENT_SUFFIX_FOLDERS[@]}"; do
      if [[ "$folder_name" == "$legacy" ]]; then
        allowed=true
        break
      fi
    done
    if ! $allowed; then
      echo "Dependency folder $folder_name uses forbidden Client suffix (legacy allowlist: ${LEGACY_CLIENT_SUFFIX_FOLDERS[*]})"
      exit 1
    fi
  fi
done < <(find "$DEPS" -mindepth 1 -maxdepth 1 -type d)

if ! rg -q 'LEGACY_CLIENT_SUFFIX|AudioPlayerClient' "$LAYOUT"; then
  echo "DEPENDENCY_LAYOUT.md must document legacy Client-suffix folders (T-189)"
  exit 1
fi

# AddressSearch is the sole nested Client/ layout (do not add more without updating doc + audit).
nested_client_dirs=0
while IFS= read -r domain_dir; do
  [[ -z "$domain_dir" ]] && continue
  if [[ -d "$domain_dir/Client" ]] && compgen -G "$domain_dir/Client/*Client.swift" >/dev/null; then
    nested_client_dirs=$((nested_client_dirs + 1))
    if [[ "$(basename "$domain_dir")" != "AddressSearch" ]]; then
      echo "Only AddressSearch/ may use a nested Client/ folder (found $(basename "$domain_dir"))"
      exit 1
    fi
    if [[ ! -f "$domain_dir/Client/AddressSearchClient+Live.swift" ]]; then
      echo "AddressSearch/Client must include AddressSearchClient+Live.swift"
      exit 1
    fi
  fi
done < <(find "$DEPS" -mindepth 1 -maxdepth 1 -type d)

if [[ "$nested_client_dirs" != 1 ]]; then
  echo "Expected exactly one nested Client/ dependency folder (AddressSearch); found $nested_client_dirs"
  exit 1
fi

# Subfolder struct clients with a dedicated live file (ADR 0002, T-174+).
while IFS= read -r client_swift; do
  client_dir="$(dirname "$client_swift")"
  client_base="$(basename "$client_swift" .swift)"

  if rg -q 'EventsClient<' "$client_swift" 2>/dev/null; then
    continue
  fi

  live_swift="$client_dir/${client_base}+Live.swift"
  if [[ ! -f "$live_swift" ]]; then
  # HapticFeedback uses `HapticFeedback+Live.swift` (folder name, not Client suffix).
    folder_name="$(basename "$client_dir")"
    alt_live="$client_dir/${folder_name}+Live.swift"
    if [[ -f "$alt_live" ]]; then
      live_swift="$alt_live"
    else
      continue
    fi
  fi

  if rg -q 'static var live' "$client_swift"; then
    echo "$client_swift must not define static var live (use $(basename "$live_swift"))"
    exit 1
  fi
done < <(find "$DEPS" -mindepth 2 -name '*Client.swift' ! -path '*/EventsClient.swift')

# Root-level production clients keep `live` in the same file (small surface, T-176).
ROOT_INLINE_LIVE=(
  ImageColorClient
  OpenURLClient
  PasteboardClient
  QRCodeClient
)

# Host-wired subfolders: live implementation belongs in the app target (T-177).
HOST_WIRED=(
  "AppMonitoring/AppMonitoring.swift:AppMonitoring = .unimplemented"
  "AppStatus/AppStatusClient.swift:AppStatusClient = .unimplemented"
)

HOST_WIRED_DOC="$ROOT/docs/architecture/HOST_WIRED_DEPENDENCY_CLIENTS.md"
if [[ ! -f "$HOST_WIRED_DOC" ]]; then
  echo "Missing docs/architecture/HOST_WIRED_DEPENDENCY_CLIENTS.md"
  exit 1
fi

if ! rg -q 'audit_dependency_layout' "$HOST_WIRED_DOC"; then
  echo "HOST_WIRED_DEPENDENCY_CLIENTS.md must reference audit_dependency_layout.sh"
  exit 1
fi

for entry in "${HOST_WIRED[@]}"; do
  relative="${entry%%:*}"
  live_pattern="${entry#*:}"
  key_folder="$(dirname "$relative")"
  if ! rg -q "$key_folder" "$HOST_WIRED_DOC"; then
    echo "HOST_WIRED_DEPENDENCY_CLIENTS.md must document $key_folder"
    exit 1
  fi
  swift_path="$DEPS/$relative"
  host_dir="$(dirname "$swift_path")"

  if [[ ! -f "$swift_path" ]]; then
    echo "Missing host-wired dependency client $swift_path"
    exit 1
  fi

  if ! rg -q "static let liveValue: $live_pattern" "$swift_path"; then
    echo "$swift_path must keep liveValue: $live_pattern (host-wired client)"
    exit 1
  fi

  if compgen -G "$host_dir/*+Live.swift" >/dev/null; then
    echo "Host-wired folder $(basename "$host_dir") must not define *+Live.swift in the package"
    exit 1
  fi
done

ROOT_CLIENTS_DOC="$ROOT/docs/architecture/ROOT_DEPENDENCY_CLIENTS.md"
if [[ ! -f "$ROOT_CLIENTS_DOC" ]]; then
  echo "Missing docs/architecture/ROOT_DEPENDENCY_CLIENTS.md"
  exit 1
fi

for client_name in "${ROOT_INLINE_LIVE[@]}"; do
  if ! rg -q "$client_name" "$ROOT_CLIENTS_DOC"; then
    echo "ROOT_DEPENDENCY_CLIENTS.md must list $client_name"
    exit 1
  fi
done

if ! rg -q 'audit_dependency_layout' "$ROOT_CLIENTS_DOC"; then
  echo "ROOT_DEPENDENCY_CLIENTS.md must reference audit_dependency_layout.sh"
  exit 1
fi

if rg -q 'static var system' "$DEPS/OpenURLClient.swift" 2>/dev/null; then
  echo "OpenURLClient must use static var live, not system (T-176; ROOT_DEPENDENCY_CLIENTS.md)"
  exit 1
fi

for client_name in "${ROOT_INLINE_LIVE[@]}"; do
  client_swift="$DEPS/${client_name}.swift"
  if [[ ! -f "$client_swift" ]]; then
    echo "Missing root dependency client $client_swift (update DEPENDENCY_LAYOUT.md)"
    exit 1
  fi
  if [[ -f "$DEPS/${client_name}+Live.swift" ]]; then
    echo "Root client ${client_name} must use inline live, not +Live.swift"
    exit 1
  fi
  if ! rg -q 'static var live' "$client_swift"; then
    echo "${client_name}.swift must define static var live inline (root client layout)"
    exit 1
  fi
done

layout_sub_ssot_docs=(
  ROOT_DEPENDENCY_CLIENTS.md
  HOST_WIRED_DEPENDENCY_CLIENTS.md
  VARIANT_SPLIT_CLIENTS.md
  LEGACY_DEPENDENCY_FOLDER_SUFFIX.md
  ADDRESS_SEARCH_CLIENT.md
  SESSION_COUNTER_POND_STORAGE.md
  DEPENDENCY_CLIENT_TESTS.md
  DEPENDENCY_SUPPLEMENTAL_TESTS.md
)

for rel in "${layout_sub_ssot_docs[@]}"; do
  path="$ROOT/docs/architecture/$rel"
  if [[ ! -f "$path" ]]; then
    echo "Missing docs/architecture/$rel"
    exit 1
  fi
  if ! rg -q 'LAYOUT_INDEXES' "$path"; then
    echo "$rel must link LAYOUT_INDEXES.md (T-240)"
    exit 1
  fi
done

LAYOUT_ROUTER="$ROOT/docs/architecture/LAYOUT_INDEXES.md"
for token in ROOT_DEPENDENCY_CLIENTS HOST_WIRED_DEPENDENCY_CLIENTS VARIANT_SPLIT_CLIENTS LEGACY_DEPENDENCY_FOLDER_SUFFIX DEPENDENCY_PER_KEY_LIVE_SSOT ADDRESS_SEARCH_CLIENT PUSH_NOTIFICATIONS_CLIENT AUDIO_PLAYER_CLIENT HAPTIC_FEEDBACK_CLIENT SESSION_COUNTER_CLIENT SESSION_COUNTER_POND_STORAGE REQUEST_REVIEW_CLIENT STATELESS_LIVE_DEPENDENCY_CLIENTS DEPENDENCY_CLIENT_TESTS DEPENDENCY_SUPPLEMENTAL_TESTS; do
  if ! rg -q "$token" "$LAYOUT_ROUTER"; then
    echo "LAYOUT_INDEXES.md must reference $token (T-240)"
    exit 1
  fi
done

# Platform delegates: sibling +LiveDelegate.swift (ADR 0010, T-597–T-603).
ADDRESS_LIVE_DELEGATE="$DEPS/AddressSearch/Client/AddressSearchClient+LiveDelegate.swift"
if [[ ! -f "$ADDRESS_LIVE_DELEGATE" ]]; then
  echo "Missing AddressSearchClient+LiveDelegate.swift (T-597)"
  exit 1
fi

PUSH_LIVE_DELEGATE="$DEPS/PushNotificationsClient/PushNotificationsClient+LiveDelegate.swift"
if [[ -f "$PUSH_LIVE_DELEGATE" ]]; then
  echo "PushNotificationsClient+LiveDelegate.swift must be removed after P-004 closure (T-717)"
  exit 1
fi

while IFS= read -r live_swift; do
  [[ "$live_swift" == *"+LiveDelegate.swift" ]] && continue
  [[ "$live_swift" != *"+Live.swift" ]] && continue
  if rg -q 'final class Live[A-Za-z]+Delegate' "$live_swift" 2>/dev/null; then
    echo "Platform delegate types must not be defined in $(basename "$live_swift"); use +LiveDelegate.swift (T-603)"
    exit 1
  fi
done < <(find "$DEPS" -name '*+Live*.swift')

# E-007 sync clients: sibling +LiveEngine.swift (T-611–T-612).
declare -a LIVE_ENGINE_REQUIRED=(
  "AudioPlayerClient:AudioPlayerClient+Live.swift:LiveAudioClient"
  "SessionCounter:SessionCounterClient+Live.swift:LiveSessionCounterClient"
)
for entry in "${LIVE_ENGINE_REQUIRED[@]}"; do
  folder="${entry%%:*}"
  rest="${entry#*:}"
  live_rel="${rest%%:*}"
  engine_symbol="${rest##*:}"
  live_swift="$DEPS/$folder/$live_rel"
  engine_swift="${live_swift/+Live.swift/+LiveEngine.swift}"
  if [[ ! -f "$engine_swift" ]]; then
    echo "Missing $(basename "$engine_swift") (E-007 +LiveEngine; T-611)"
    exit 1
  fi
  if rg -q "(class|struct) $engine_symbol" "$live_swift" 2>/dev/null; then
    echo "$engine_symbol must not be defined in $(basename "$live_swift"); use +LiveEngine.swift (T-612)"
    exit 1
  fi
done

echo "Dependency layout audit passed ($live_subfolders subfolders, $live_root root clients)."