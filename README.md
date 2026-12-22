# BraDocumentValidation

[![Ruby](https://github.com/bvicenzo/bra_document_validation/actions/workflows/main.yml/badge.svg)](https://github.com/bvicenzo/bra_document_validation/actions/workflows/main.yml)

This gem allows to validate Brazilian documents, CPF and CNPJ, with format and digit verification.

## Installation

Add this line to your application's Gemfile:

```ruby
gem 'bra_document_validation', '~> 1.2'
```

And then execute:

```sh
bundle install
```

Or install it yourself as:

```sh
gem install bra_document_validation
```

## Usage

```rb
validates :document_number, 'bra_document_validation/cpf': true
validates :document_number, 'bra_document_validation/cnpj': true
validates :document_number, 'bra_document_validation/cpf_or_cnpj': true
```

No inflection setup is needed: the validators are found whether or not your application configures the `CPF` and `CNPJ`
acronyms.

# Format

By default, it expects a raw document number (only numbers).
However you can pass options if your number is formatted.

```rb
validates :document_number, 'bra_document_validation/cpf': { formatted: true }
validates :document_number, 'bra_document_validation/cnpj': { formatted: false }
validates :document_number, 'bra_document_validation/cpf_or_cnpj': { formatted: false }
```

Any truthy value selects the formatted mode, not only `true`: `formatted: 'no'` expects a formatted document too.

# Messaging

When the document format does not match `invalid_format` message is added to the errors on field.
When the document verification digit is invalid `invalid_verification_digit`.
However you can add a custom message that substitute the above messages.

```rb
validates :document_number, 'bra_document_validation/cpf': { message: :invalid }
validates :document_number, 'bra_document_validation/cnpj': { message: 'A custom message' }
validates :document_number, 'bra_document_validation/cpf_or_cnpj': { message: :invalid }
```

With `message: nil`, or `message: false`, the default messages are kept.

## Development

After checking out the repo, run `bin/setup` to install dependencies. Then, run `bundle exec rake` to run the tests and RuboCop. You can also run `bin/console` for an interactive prompt that will allow you to experiment.

To install this gem onto your local machine, run `bundle exec rake install`.

Releases are automated: the version, the `CHANGELOG.md`, the git tag and the push
to [rubygems.org](https://rubygems.org) are all derived from
[Conventional Commits](https://www.conventionalcommits.org/) by release-please.
There is no version to edit and no release command to run by hand — see
[CONTRIBUTING.md](CONTRIBUTING.md).

## Contributing

Bug reports and pull requests are welcome on GitHub at https://github.com/bvicenzo/bra_document_validation. Read [CONTRIBUTING.md](CONTRIBUTING.md) first — it covers the commit conventions the release automation depends on.


## License

The gem is available as open source under the terms of the [MIT License](https://opensource.org/licenses/MIT).
