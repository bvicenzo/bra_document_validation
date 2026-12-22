# Changelog

All notable changes to this project will be documented in this file.

This project adheres to [Semantic Versioning](http://semver.org/spec/v2.0.0.html).

## [1.2.0](https://github.com/bvicenzo/bra_document_validation/compare/v1.1.1...v1.2.0) (2026-12-22)


### Features

* find the validators without configuring the CPF and CNPJ acronyms ([#52](https://github.com/bvicenzo/bra_document_validation/issues/52)) ([77f1502](https://github.com/bvicenzo/bra_document_validation/commit/77f1502637ab6fabce48795dbddc5bf913151154)), refs [#46](https://github.com/bvicenzo/bra_document_validation/issues/46)


### Bug Fixes

* fall back to the default error when the message option is nil ([#51](https://github.com/bvicenzo/bra_document_validation/issues/51)) ([6f62687](https://github.com/bvicenzo/bra_document_validation/commit/6f62687bb55c8eaf71e53454d2b06287aace5bf8)), refs [#46](https://github.com/bvicenzo/bra_document_validation/issues/46)
* reject alphanumeric CNPJs with an invalid digit in the CPF or CNPJ validator ([#49](https://github.com/bvicenzo/bra_document_validation/issues/49)) ([e15468d](https://github.com/bvicenzo/bra_document_validation/commit/e15468d62b7e032bf4e9ebfe8402ac6e8ed19da7)), refs [#46](https://github.com/bvicenzo/bra_document_validation/issues/46)

## [1.1.1](https://github.com/bvicenzo/bra_document_validation/compare/v1.1.0...v1.1.1) (2026-12-01)


### Bug Fixes

* require bra_documents 1.1.1 to reject formatted CPFs with repeated digits ([#44](https://github.com/bvicenzo/bra_document_validation/pull/44)) ([097dc40](https://github.com/bvicenzo/bra_document_validation/commit/097dc4021d6e7e9adb9b231cab5ca69c4cd5b8e9))

## [1.1.0] - 2026-01-14

### Changed

- Update `bra_documents` dependency to `>= 1.1.0` for alphanumeric CNPJ support
- Update CNPJ validator to support alphanumeric format as per new Brazilian Federal Revenue regulation (effective July 2026)
  - Reference: https://www.gov.br/receitafederal/pt-br/assuntos/noticias/2024/outubro/cnpj-tera-letras-e-numeros-a-partir-de-julho-de-2026

### Added

- Add IRB as development dependency
- Add binstubs for rake and rspec

## [1.0.2] - 2022-01-04

### Removed

- Drop Support for Ruby 2.6 or less

### Refactory

- Refactory CPF and CNPJ Validators to use new bra_documents's methods

### Added

- Add new validator to check if an attribute is a CPF or a CNPJ

## [1.0.1] - 2020-11-08

### Fixed

- Fix Gemfile lock

## [1.0.0] - 2020-11-08

### Added

- CPF and CNPJ Validators
