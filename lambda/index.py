import json
import os
import re
import boto3

REGION = os.environ.get("AWS_REGION") or os.environ.get("AWS_DEFAULT_REGION", "eu-west-2")
KB_ID = os.environ["KNOWLEDGE_BASE_ID"]
MANIFEST_BUCKET = os.environ["GAMES_MANIFEST_BUCKET"]
MANIFEST_KEY = os.environ.get("GAMES_MANIFEST_KEY", "manifests/games.json")

bedrock_agent = boto3.client("bedrock-agent-runtime", region_name=REGION)
s3_client = boto3.client("s3", region_name=REGION)

_MANIFEST_CACHE = None

def _load_manifest() -> list[dict]:
    global _MANIFEST_CACHE
    if _MANIFEST_CACHE is not None:
        return _MANIFEST_CACHE

    resp = s3_client.get_object(Bucket=MANIFEST_BUCKET, Key=MANIFEST_KEY)
    raw = json.loads(resp["Body"].read().decode("utf-8"))
    if isinstance(raw, dict):
        entries = raw.get("games", [])
    elif isinstance(raw, list):
        entries = raw
    else:
        entries = []

    _MANIFEST_CACHE = entries
    return entries

def _normalize_game(raw: str) -> str:
    cleaned = raw.strip().lower()

    for entry in _load_manifest():
        if not isinstance(entry, dict):
            continue
        slug = str(entry.get("slug", "")).strip().lower()
        title = str(entry.get("title", "")).strip().lower()
        aliases = [str(a).strip().lower() for a in entry.get("aliases", [])]
        if cleaned in ({slug, title} | set(aliases)) and slug:
            return slug

    return re.sub(r"[^a-z0-9]+", "-", cleaned).strip("-")

def _tool_name(event, context) -> str:
    custom = getattr(getattr(context, "client_context", None), "custom", None) or {}
    name = custom.get("bedrockagentcoreToolName") or event.get("tool_name") or ""
    return str(name)

def _handle_list_games() -> dict:
    games = _load_manifest()
    return {"games": games}

def _handle_retrieve(event: dict) -> dict:
    query = event.get("query", "")
    raw_game = event.get("game")
    top_k = int(event.get("top_k", 5))

    vector_cfg = {"numberOfResults": top_k}
    if raw_game:
        game_slug = _normalize_game(str(raw_game))
        vector_cfg["filter"] = {"equals": {"key": "game", "value": game_slug}}

    resp = bedrock_agent.retrieve(
        knowledgeBaseId=KB_ID,
        retrievalQuery={"text": query},
        retrievalConfiguration={"vectorSearchConfiguration": vector_cfg},
    )
    results = [
        {
            "text": r["content"]["text"],
            "uri": r.get("location", {}).get("s3Location", {}).get("uri", ""),
        }
        for r in resp.get("retrievalResults", [])
    ]
    return {"results": results}

def handler(event, context):
    payload = event if isinstance(event, dict) else {}
    tool_name = _tool_name(payload, context)

    if tool_name.endswith("list_games"):
        return _handle_list_games()

    if not tool_name or tool_name.endswith("kb_retrieve"):
        return _handle_retrieve(payload)

    raise ValueError(f"Unsupported tool: {tool_name}")