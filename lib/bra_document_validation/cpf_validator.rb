# frozen_string_literal: true

module BraDocumentValidation
  class CPFValidator < DocumentValidator
    private

    def document_kinds
      %i[cpf]
    end
  end
end
