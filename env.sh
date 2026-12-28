mkdir -p ~/.gcp
printf '%s' "$GCP_SA_KEY" > ~/.gcp/key.json
chmod 600 ~/.gcp/key.json
export GCP_KEYFILE=~/.gcp/key.json
export DBT_PROJECT_DIR="$PWD"
export DBT_PROFILES_DIR="$PWD"
export DBT_ENGINE_MANAGE_STATE=0   # dbt State is a separate service; not needed here
