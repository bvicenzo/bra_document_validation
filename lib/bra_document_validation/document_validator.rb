# frozen_string_literal: true

module BraDocumentValidation
  # Base of the document validators. It owns the `formatted:` and `message:` options; a subclass only declares, in
  # `document_kinds`, which kinds of document it accepts. A wrong declaration raises when the validator is built, so it
  # shows up as soon as a class calls `validates`, whatever documents come later.
  class DocumentValidator < ActiveModel::EachValidator
    GENERATORS = { cpf: BraDocuments::CPFGenerator, cnpj: BraDocuments::CNPJGenerator }.freeze
    private_constant :GENERATORS

    def check_validity!
      raise ArgumentError, "#{self.class} must declare at least one document kind." if document_kinds.blank?

      unknown_kinds = document_kinds - GENERATORS.keys
      return if unknown_kinds.empty?

      unknown, known = [unknown_kinds, GENERATORS.keys].map { |kinds| kinds.join(', ') }
      raise ArgumentError, "#{self.class} declares unknown document kinds: #{unknown}. Known kinds: #{known}."
    end

    def validate_each(record, attribute, value)
      document = value.to_s
      kind = detect_kind(document)
      return record.errors.add(attribute, error_message(:invalid_format)) unless kind
      return if GENERATORS[kind].valid_verification_digit?(document:)

      record.errors.add(attribute, error_message(:invalid_verification_digit))
    end

    private

    def document_kinds
      raise NotImplementedError, "#{self.class} must implement #document_kinds"
    end

    def detect_kind(document)
      document_kinds.find { |kind| BraDocuments::Matcher.match?(document, kind:, mode: document_format) }
    end

    def document_format
      options[:formatted] ? :formatted : :raw
    end

    def error_message(default_message)
      options.fetch(:message, default_message)
    end
  end
end
