# frozen_string_literal: true

RSpec.describe BraDocumentValidation::DocumentValidator do
  describe '#validate_each' do
    context 'when the validator declares no document kinds' do
      subject(:document_validator) { described_class.new(attributes: [:document]) }

      let(:record) { DocumentHolder.new }

      it 'raises NotImplementedError naming the validator' do
        expect { document_validator.validate_each(record, :document, '12345670088') }
          .to raise_error(NotImplementedError, /BraDocumentValidation::DocumentValidator/)
      end
    end
  end
end
