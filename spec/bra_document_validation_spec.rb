# frozen_string_literal: true

RSpec.describe BraDocumentValidation do
  describe '::VERSION' do
    it 'is a semantic version' do
      expect(described_class::VERSION).to match(/\A\d+\.\d+\.\d+\z/)
    end
  end

  describe 'validates' do
    subject(:holder_class) { Class.new(DocumentHolder) }

    context 'when no acronym is configured' do
      let(:inflections) { ActiveSupport::Inflector::Inflections.new }

      before { allow(ActiveSupport::Inflector).to receive(:inflections).and_return(inflections) }

      context 'and the validator key is cpf' do
        it 'validates with the CPFValidator' do
          holder_class.validates(:document, 'bra_document_validation/cpf': true)

          expect(holder_class.validators).to contain_exactly(an_instance_of(described_class::CPFValidator))
        end
      end

      context 'and the validator key is cnpj' do
        it 'validates with the CNPJValidator' do
          holder_class.validates(:document, 'bra_document_validation/cnpj': true)

          expect(holder_class.validators).to contain_exactly(an_instance_of(described_class::CNPJValidator))
        end
      end

      context 'and the validator key is cpf_or_cnpj' do
        it 'validates with the CPFOrCNPJValidator' do
          holder_class.validates(:document, 'bra_document_validation/cpf_or_cnpj': true)

          expect(holder_class.validators).to contain_exactly(an_instance_of(described_class::CPFOrCNPJValidator))
        end
      end
    end

    context 'when only the CPF acronym is configured' do
      let(:inflections) { ActiveSupport::Inflector::Inflections.new.tap { |inflect| inflect.acronym('CPF') } }

      before { allow(ActiveSupport::Inflector).to receive(:inflections).and_return(inflections) }

      context 'and the validator key is cpf' do
        it 'validates with the CPFValidator' do
          holder_class.validates(:document, 'bra_document_validation/cpf': true)

          expect(holder_class.validators).to contain_exactly(an_instance_of(described_class::CPFValidator))
        end
      end

      context 'and the validator key is cnpj' do
        it 'validates with the CNPJValidator' do
          holder_class.validates(:document, 'bra_document_validation/cnpj': true)

          expect(holder_class.validators).to contain_exactly(an_instance_of(described_class::CNPJValidator))
        end
      end

      context 'and the validator key is cpf_or_cnpj' do
        it 'validates with the CPFOrCNPJValidator' do
          holder_class.validates(:document, 'bra_document_validation/cpf_or_cnpj': true)

          expect(holder_class.validators).to contain_exactly(an_instance_of(described_class::CPFOrCNPJValidator))
        end
      end
    end

    context 'when only the CNPJ acronym is configured' do
      let(:inflections) { ActiveSupport::Inflector::Inflections.new.tap { |inflect| inflect.acronym('CNPJ') } }

      before { allow(ActiveSupport::Inflector).to receive(:inflections).and_return(inflections) }

      context 'and the validator key is cpf' do
        it 'validates with the CPFValidator' do
          holder_class.validates(:document, 'bra_document_validation/cpf': true)

          expect(holder_class.validators).to contain_exactly(an_instance_of(described_class::CPFValidator))
        end
      end

      context 'and the validator key is cnpj' do
        it 'validates with the CNPJValidator' do
          holder_class.validates(:document, 'bra_document_validation/cnpj': true)

          expect(holder_class.validators).to contain_exactly(an_instance_of(described_class::CNPJValidator))
        end
      end

      context 'and the validator key is cpf_or_cnpj' do
        it 'validates with the CPFOrCNPJValidator' do
          holder_class.validates(:document, 'bra_document_validation/cpf_or_cnpj': true)

          expect(holder_class.validators).to contain_exactly(an_instance_of(described_class::CPFOrCNPJValidator))
        end
      end
    end

    context 'when both acronyms are configured' do
      let(:inflections) do
        ActiveSupport::Inflector::Inflections.new.tap do |inflect|
          inflect.acronym('CPF')
          inflect.acronym('CNPJ')
        end
      end

      before { allow(ActiveSupport::Inflector).to receive(:inflections).and_return(inflections) }

      context 'and the validator key is cpf' do
        it 'validates with the CPFValidator' do
          holder_class.validates(:document, 'bra_document_validation/cpf': true)

          expect(holder_class.validators).to contain_exactly(an_instance_of(described_class::CPFValidator))
        end
      end

      context 'and the validator key is cnpj' do
        it 'validates with the CNPJValidator' do
          holder_class.validates(:document, 'bra_document_validation/cnpj': true)

          expect(holder_class.validators).to contain_exactly(an_instance_of(described_class::CNPJValidator))
        end
      end

      context 'and the validator key is cpf_or_cnpj' do
        it 'validates with the CPFOrCNPJValidator' do
          holder_class.validates(:document, 'bra_document_validation/cpf_or_cnpj': true)

          expect(holder_class.validators).to contain_exactly(an_instance_of(described_class::CPFOrCNPJValidator))
        end
      end
    end
  end
end
