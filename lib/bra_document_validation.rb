# frozen_string_literal: true

require 'active_model'
require 'bra_documents'
require 'bra_document_validation/version'
require 'bra_document_validation/document_validator'
require 'bra_document_validation/cnpj_validator'
require 'bra_document_validation/cpf_validator'
require 'bra_document_validation/cpf_or_cnpj_validator'

module BraDocumentValidation
  # `validates` camelizes the validator key into a constant name, so the name it looks up depends on which of the CPF
  # and CNPJ acronyms the application configured. These aliases cover the configurations missing one or both.
  CpfValidator = CPFValidator
  CnpjValidator = CNPJValidator
  CpfOrCnpjValidator = CPFOrCNPJValidator
  CPFOrCnpjValidator = CPFOrCNPJValidator
  CpfOrCNPJValidator = CPFOrCNPJValidator
end
