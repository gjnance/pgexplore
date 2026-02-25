"""Functional tests for basic navigation.

PLACEHOLDER TESTS — these verify the app is reachable and navigable.
Adjust selectors and URLs once the real UI structure is known.

Requires a running application: pass --base-url <url> or set APP_URL env var.
"""

import re

import pytest
from playwright.sync_api import Page, expect


@pytest.mark.playwright
def test_app_loads(page: Page, base_url: str) -> None:
    """App loads and returns a 200 response."""
    response = page.goto(base_url)
    assert response is not None, "No response from app"
    assert response.status == 200, f"Expected 200, got {response.status}"


@pytest.mark.playwright
def test_page_has_title(page: Page, base_url: str) -> None:
    """App loads and shows a non-empty page title."""
    page.goto(base_url)
    expect(page).to_have_title(re.compile(r".+"))


@pytest.mark.playwright
def test_schema_selector_present(page: Page, base_url: str) -> None:
    """Schema selector element is present on the main page.

    PLACEHOLDER — update selector to match actual UI element.
    """
    page.goto(base_url)
    # Try common selector patterns; update once UI structure is confirmed
    schema_selector = page.locator("select, [role='combobox'], [data-testid='schema-selector']")
    expect(schema_selector.first).to_be_visible()


@pytest.mark.playwright
def test_navigate_to_contacts_shows_table(page: Page, base_url: str) -> None:
    """Navigating to sample_data.contacts shows a data table.

    PLACEHOLDER — update URL path to match actual routing.
    """
    page.goto(f"{base_url}/table/sample_data/contacts")
    table = page.locator("table")
    expect(table).to_be_visible()
