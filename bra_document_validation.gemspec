# frozen_string_literal: true

require_relative 'lib/bra_document_validation/version'

Gem::Specification.new do |spec|
  spec.name = 'bra_document_validation'
  spec.version = BraDocumentValidation::VERSION
  spec.authors = ['Bruno Vicenzo']
  spec.email = ['bruno@alumni.usp.br']

  spec.summary = 'This gem add ActiveModel validations to Brazilian documents.'
  spec.description = 'We can validate CPF and CNPJ formats and verifying digits.'
  spec.homepage = 'https://github.com/bvicenzo/bra_document_validation'
  spec.license = 'MIT'
  spec.required_ruby_version = '>= 3.3.0'

  spec.metadata['allowed_push_host'] = 'https://rubygems.org'

  spec.metadata['homepage_uri'] = spec.homepage
  spec.metadata['source_code_uri'] = spec.homepage
  spec.metadata['changelog_uri'] = 'https://github.com/bvicenzo/bra_document_validation/blob/master/CHANGELOG.md'
  spec.metadata['rubygems_mfa_required'] = 'true'

  spec.files = Dir['lib/**/*.rb', 'CHANGELOG.md', 'LICENSE.txt', 'README.md']
  spec.require_paths = ['lib']

  spec.add_dependency 'activemodel', '>= 4.0'
  spec.add_dependency 'bra_documents', '>= 1.1.1'
end
