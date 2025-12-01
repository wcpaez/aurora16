# frozen_string_literal: true

class TrustController < ApplicationController
  def cumplimiento
    @page_data = {
      title: t('trust.cumplimiento.seo_title'),
      description: t('trust.cumplimiento.meta_description'),
      url: trust_cumplimiento_url
    }
  end

  def gobernanza
    @page_data = {
      title: t('trust.gobernanza.seo_title'),
      description: t('trust.gobernanza.meta_description'),
      url: trust_gobernanza_url
    }
  end

  def acreditacion
    @page_data = {
      title: t('trust.acreditacion.seo_title'),
      description: t('trust.acreditacion.meta_description'),
      url: trust_acreditacion_url
    }
  end
end
