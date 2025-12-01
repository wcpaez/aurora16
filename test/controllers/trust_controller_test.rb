# frozen_string_literal: true

require "test_helper"

class TrustControllerTest < ActionDispatch::IntegrationTest
  test "cumplimiento action renders successfully" do
    get trust_cumplimiento_path
    assert_response :success
    assert_select "h1", text: I18n.t('trust.cumplimiento.h1')
  end

  test "cumplimiento action returns 200 OK" do
    get trust_cumplimiento_path
    assert_response :ok
  end

  test "cumplimiento action includes SEO content" do
    get trust_cumplimiento_path
    assert_response :success
    # Verify the page contains expected content
    assert_select "h1", I18n.t('trust.cumplimiento.h1')
  end

  test "gobernanza action renders successfully" do
    get trust_gobernanza_path
    assert_response :success
    assert_select "h1", text: I18n.t('trust.gobernanza.h1')
  end

  test "gobernanza action returns 200 OK" do
    get trust_gobernanza_path
    assert_response :ok
  end

  test "gobernanza action includes SEO content" do
    get trust_gobernanza_path
    assert_response :success
    # Verify the page contains expected content
    assert_select "h1", I18n.t('trust.gobernanza.h1')
  end

  test "acreditacion action renders successfully" do
    get trust_acreditacion_path
    assert_response :success
    assert_select "h1", text: I18n.t('trust.acreditacion.h1')
  end

  test "acreditacion action returns 200 OK" do
    get trust_acreditacion_path
    assert_response :ok
  end

  test "acreditacion action includes SEO content" do
    get trust_acreditacion_path
    assert_response :success
    # Verify the page contains expected content
    assert_select "h1", I18n.t('trust.acreditacion.h1')
  end
end
