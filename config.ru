require 'rubygems'
require 'bundler/setup'

require 'rack'
require 'rack/ssl-enforcer'

WWW_ROOT = 'www'
NOT_FOUND_PAGE = File.join(WWW_ROOT, '404.html')

use Rack::SslEnforcer, :hsts => true, :only_environments => 'production'
use Rack::ConditionalGet
use Rack::ETag
use Rack::ContentLength
use Rack::Deflater

# Serve every file under www/ (index.html for paths ending in /) with a
# one-hour cache header, and fall through to the 404 handler below for
# anything missing. This replaces rackstaticapp, which only supports rack 2.
use Rack::Static,
  urls: [''],
  root: WWW_ROOT,
  index: 'index.html',
  cascade: true,
  header_rules: [[:all, { 'cache-control' => 'public, max-age=3600' }]]

run lambda { |_env|
  body = File.exist?(NOT_FOUND_PAGE) ? File.read(NOT_FOUND_PAGE) : 'Not Found'
  [404, { 'content-type' => 'text/html', 'content-length' => body.bytesize.to_s }, [body]]
}
