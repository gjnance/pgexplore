"""Playwright configuration and fixtures for functional tests."""

import os

import pytest


@pytest.fixture(scope="session")
def base_url(request: pytest.FixtureRequest) -> str:
    """Base URL for functional tests.

    Reads from --base-url CLI arg or APP_URL environment variable.
    Skips all tests if neither is provided.
    """
    url: str | None = request.config.getoption("--base-url", default=None)
    if url is None:
        url = os.environ.get("APP_URL")
    if not url:
        pytest.skip("No base URL provided (use --base-url or APP_URL env var)")
    return url


@pytest.fixture(scope="session")
def browser_context_args(browser_context_args: dict) -> dict:
    """Extend browser context args with functional test settings."""
    return {
        **browser_context_args,
        "ignore_https_errors": True,
    }
