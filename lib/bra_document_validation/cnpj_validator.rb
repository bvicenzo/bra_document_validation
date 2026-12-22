# frozen_string_literal: true

module BraDocumentValidation
  class CNPJValidator < DocumentValidator
    private

    def document_kinds
      %i[cnpj]
    end
  end
end
