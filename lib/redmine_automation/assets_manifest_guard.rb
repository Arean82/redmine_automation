# Redmine only recompiles plugin assets when an asset file is newer than the
# manifest (config.assets.redmine_detect_update). A plugin copied into an
# existing installation keeps its original file mtimes, so the manifest is
# never refreshed, no digested path is registered for the bundles and
# javascript_include_tag falls back to a URL that is not served.
#
# Register the bundles at boot when they are missing from the manifest.
module RedmineAutomation
  module AssetsManifestGuard
    BUNDLES = %w[
      plugin_assets/redmine_automation/redmine_automation_bundle.js
      plugin_assets/redmine_automation/issues_dropdown_bundle.js
    ].freeze

    class << self
      attr_accessor :registered
    end

    def self.required?
      return false unless Rails.application.respond_to?(:assets)

      manifest_path = Rails.public_path.join('assets', '.manifest.json')
      return true unless manifest_path.exist?

      manifest = begin
        JSON.parse(manifest_path.read)
      rescue JSON::ParserError
        return true
      end

      BUNDLES.any? { |bundle| !manifest.key?(bundle) }
    end
  end
end

module RedmineAutomation
  module AssetsManifestGuard
    def self.ensure_registered!
      return false unless Rails.application.config.assets.redmine_detect_update
      return false unless required?

      Rails.application.assets.processor.process
      true
    rescue StandardError => e
      Rails.logger.warn { "redmine_automation: asset registration skipped (#{e.class}: #{e.message})" }
      false
    end
  end
end

# init.rb is loaded from config.to_prepare, which may run after the
# after_initialize callbacks have already fired, so try immediately as well.
RedmineAutomation::AssetsManifestGuard.ensure_registered! if Rails.application.initialized?

unless RedmineAutomation::AssetsManifestGuard.registered
  RedmineAutomation::AssetsManifestGuard.registered = true

  Rails.application.config.after_initialize do
    RedmineAutomation::AssetsManifestGuard.ensure_registered!
  end
end
