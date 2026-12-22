# frozen_string_literal: true

module BraDocumentValidation
  class CPFOrCNPJValidator < DocumentValidator
    private

    def document_kinds
      %i[cpf cnpj]
    end
  end
end
