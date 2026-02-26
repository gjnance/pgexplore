"""Playwright configuration for functional tests.

Pass --base-url <url> or set APP_URL env var to run these tests.
Tests are skipped when neither is provided.
"""

import os

import pytest


@pytest.fixture(scope="session")
def base_url(base_url: str) -> str:
    """Return base URL, falling back to APP_URL env var. Skip if neither set."""
    url = base_url or os.environ.get("APP_URL", "")
    if not url:
        pytest.skip("No base URL configured (pass --base-url or set APP_URL env var)")
    return url


@pytest.fixture(scope="session")
def browser_context_args(browser_context_args: dict) -> dict:
    """Extend browser context args with functional test settings."""
    return {
        **browser_context_args,
        "ignore_https_errors": True,
    }
