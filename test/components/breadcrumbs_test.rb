# frozen_string_literal: true

require "test_helper"

class BreadcrumbsTest < ActionView::TestCase
  test "breadcrumb component includes Schema.org BreadcrumbList" do
    items = [
      { text: "Home", url: "/" },
      { text: "Trust", url: "/trust" },
      { text: "Compliance", active: true }
    ]

    rendered = render partial: "shared/breadcrumbs", locals: { items: items }
    
    assert_match(/itemscope/, rendered)
    assert_match(/itemtype="https:\/\/schema\.org\/BreadcrumbList"/, rendered)
  end

  test "breadcrumb items include ListItem structured data" do
    items = [
      { text: "Home", url: "/" },
      { text: "Trust", active: true }
    ]

    rendered = render partial: "shared/breadcrumbs", locals: { items: items }
    
    assert_match(/itemtype="https:\/\/schema\.org\/ListItem"/, rendered)
    assert_match(/itemprop="itemListElement"/, rendered)
  end

  test "breadcrumb items include position metadata" do
    items = [
      { text: "Home", url: "/" },
      { text: "Trust", url: "/trust" },
      { text: "Compliance", active: true }
    ]

    rendered = render partial: "shared/breadcrumbs", locals: { items: items }
    
    assert_match(/itemprop="position" content="1"/, rendered)
    assert_match(/itemprop="position" content="2"/, rendered)
    assert_match(/itemprop="position" content="3"/, rendered)
  end

  test "breadcrumb includes accessible ARIA label" do
    items = [
      { text: "Home", url: "/" }
    ]

    rendered = render partial: "shared/breadcrumbs", locals: { items: items }
    
    assert_match(/aria-label="[^"]*"/, rendered)
  end

  test "breadcrumb active item has aria-current attribute" do
    items = [
      { text: "Home", url: "/" },
      { text: "Current Page", active: true }
    ]

    rendered = render partial: "shared/breadcrumbs", locals: { items: items }
    
    assert_match(/aria-current="page"/, rendered)
  end

  test "breadcrumb separator has aria-hidden attribute" do
    items = [
      { text: "Home", url: "/" },
      { text: "Trust", url: "/trust" }
    ]

    rendered = render partial: "shared/breadcrumbs", locals: { items: items }
    
    assert_match(/aria-hidden="true"/, rendered)
  end

  test "breadcrumb items include name metadata" do
    items = [
      { text: "Home", url: "/" },
      { text: "Trust", active: true }
    ]

    rendered = render partial: "shared/breadcrumbs", locals: { items: items }
    
    assert_match(/itemprop="name"/, rendered)
  end

  test "breadcrumb linked items include item property" do
    items = [
      { text: "Home", url: "/" },
      { text: "Trust", active: true }
    ]

    rendered = render partial: "shared/breadcrumbs", locals: { items: items }
    
    assert_match(/itemprop="item"/, rendered)
  end
end
