"""Focused contract tests for repository-owned configuration manifests."""

import json
from pathlib import Path

import yaml

ROOT = Path(__file__).resolve().parents[1]


def test_ai_agent_badge_registry_has_unique_provider_ids():
    registry = json.loads((ROOT / "config/ai-agent-badges.json").read_text(encoding="utf-8"))

    assert registry["schema_version"] == 1
    assert registry["universal"]["enabled"] is True
    providers = registry["providers"]
    assert isinstance(providers, list) and providers
    provider_ids = [provider["id"] for provider in providers]
    assert len(provider_ids) == len(set(provider_ids))
    for provider in providers:
        assert provider["enabled"] is True
        assert provider["label"]
        assert provider["image_url"].startswith("https://")
        assert provider["launch_url"].startswith("https://")


def test_workflow_priority_tiers_are_well_formed():
    config = yaml.safe_load(
        (ROOT / "config/workflow-priority-tiers.yml").read_text(encoding="utf-8")
    )

    assert config["default_tier"] in {1, 2, 3, 4}
    tiers = config["tiers"]
    assert isinstance(tiers, list) and tiers
    names = [entry["name"] for entry in tiers]
    assert len(names) == len(set(names))
    assert all(entry["tier"] in {1, 2, 3, 4} for entry in tiers)
