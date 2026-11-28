# frozen_string_literal: true

Gem::Specification.new do |s|
  s.name = 'icp-firmographic-filter'
  s.version = '1.0.0'
  s.summary = 'Check companies against firmographic rules and see why each one fails'
  s.description = 'Ruby CLI and library: write your ideal customer profile as headcount range, countries, industries and minimum revenue, run a companies CSV through it, and get PASS or FAIL with the reason for every failed row. Offline.'
  s.authors = ['OneGTMLab']
  s.email = ['account@onegtmlab.dev']
  s.homepage = 'https://www.onegtmlab.dev/glossary/firmographics'
  s.license = 'MIT'
  s.required_ruby_version = '>= 2.7'
  s.files = Dir['lib/**/*.rb', 'bin/*', 'README.md', 'LICENSE']
  s.bindir = 'bin'
  s.executables = ['icp-firmographic-filter']
  s.add_dependency 'csv'
  s.metadata = {
    'homepage_uri' => 'https://www.onegtmlab.dev/glossary/firmographics',
    'source_code_uri' => 'https://github.com/jaizendra-netizen/icp-firmographic-filter',
    'documentation_uri' => 'https://www.onegtmlab.dev/glossary/firmographics'
  }
end
