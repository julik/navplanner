ENV['RACK_ENV'] = 'test'
ENV.delete('X_PLANE_INSTALL_PATH') # always use the bundled nav data

require_relative '../lib/navplanner'
require 'stringio'
require 'tmpdir'

RSpec.configure do |config|
  config.before { I18n.locale = :en }
end
