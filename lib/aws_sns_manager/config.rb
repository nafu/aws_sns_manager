# frozen_string_literal: true

module AwsSnsManager
  # = AwsSnsManager::Config
  module Config
    @model = 'PushEndpoint'
    @content_available_on_alerts = false
    class << self
      # Configuration option to specify a model
      # you want to use AwsSnsManager to work with.
      # Default: PushEndpoint
      attr_accessor :model

      # Whether the pushes users see (:normal, :nosound) carry
      # content-available. With it, iOS can launch the app in the
      # background when the push arrives, so turn it on only if the app
      # needs that. :silent pushes always carry it.
      # Default: false
      attr_accessor :content_available_on_alerts
    end
  end
end
