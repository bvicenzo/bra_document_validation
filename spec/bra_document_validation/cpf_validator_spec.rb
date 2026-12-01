# frozen_string_literal: true

RSpec.describe BraDocumentValidation::CPFValidator do
  describe '#validate_each' do
    let(:record) { DocumentHolder.new }

    context 'when the formatted option is not informed' do
      context 'and no custom message is given' do
        subject(:cpf_validator) { described_class.new(attributes: [:document]) }

        context 'but the document matches no CPF format' do
          let(:document) { '12345670088a' }

          it 'adds an invalid format error' do
            cpf_validator.validate_each(record, :document, document)

            expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
          end
        end

        context 'but the document has the formatted CPF format' do
          let(:document) { '123.456.700-88' }

          it 'adds an invalid format error' do
            cpf_validator.validate_each(record, :document, document)

            expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
          end
        end

        context 'and the document has the raw CPF format' do
          context 'but its verification digit is invalid' do
            let(:document) { '12345670089' }

            it 'adds an invalid verification digit error' do
              cpf_validator.validate_each(record, :document, document)

              expect(record.errors.details).to eq(document: [{ error: :invalid_verification_digit }])
            end
          end

          context 'and its verification digit is valid' do
            let(:document) { '12345670088' }

            it 'adds no error' do
              cpf_validator.validate_each(record, :document, document)

              expect(record.errors).to be_empty
            end
          end
        end
      end

      context 'and a custom message is given' do
        subject(:cpf_validator) { described_class.new(attributes: [:document], message: :invalid) }

        context 'but the document matches no CPF format' do
          let(:document) { '123456700885' }

          it 'adds the custom message error' do
            cpf_validator.validate_each(record, :document, document)

            expect(record.errors.details).to eq(document: [{ error: :invalid }])
          end
        end

        context 'but the document has the formatted CPF format' do
          let(:document) { '123.456.700-88' }

          it 'adds the custom message error' do
            cpf_validator.validate_each(record, :document, document)

            expect(record.errors.details).to eq(document: [{ error: :invalid }])
          end
        end

        context 'and the document has the raw CPF format' do
          context 'but its verification digit is invalid' do
            let(:document) { '12345670089' }

            it 'adds the custom message error' do
              cpf_validator.validate_each(record, :document, document)

              expect(record.errors.details).to eq(document: [{ error: :invalid }])
            end
          end

          context 'and its verification digit is valid' do
            let(:document) { '12345670088' }

            it 'adds no error' do
              cpf_validator.validate_each(record, :document, document)

              expect(record.errors).to be_empty
            end
          end
        end
      end
    end

    context 'when the formatted option is false' do
      context 'and no custom message is given' do
        subject(:cpf_validator) { described_class.new(attributes: [:document], formatted: false) }

        context 'but the document matches no CPF format' do
          let(:document) { '123456700889' }

          it 'adds an invalid format error' do
            cpf_validator.validate_each(record, :document, document)

            expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
          end
        end

        context 'but the document has the formatted CPF format' do
          let(:document) { '123.456.700-88' }

          it 'adds an invalid format error' do
            cpf_validator.validate_each(record, :document, document)

            expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
          end
        end

        context 'and the document has the raw CPF format' do
          context 'but its verification digit is invalid' do
            let(:document) { '12345670089' }

            it 'adds an invalid verification digit error' do
              cpf_validator.validate_each(record, :document, document)

              expect(record.errors.details).to eq(document: [{ error: :invalid_verification_digit }])
            end
          end

          context 'and its verification digit is valid' do
            let(:document) { '12345670088' }

            it 'adds no error' do
              cpf_validator.validate_each(record, :document, document)

              expect(record.errors).to be_empty
            end
          end
        end
      end

      context 'and a custom message is given' do
        subject(:cpf_validator) { described_class.new(attributes: [:document], formatted: false, message: :invalid) }

        context 'but the document matches no CPF format' do
          let(:document) { '12345670088a' }

          it 'adds the custom message error' do
            cpf_validator.validate_each(record, :document, document)

            expect(record.errors.details).to eq(document: [{ error: :invalid }])
          end
        end

        context 'but the document has the formatted CPF format' do
          let(:document) { '123.456.700-89' }

          it 'adds the custom message error' do
            cpf_validator.validate_each(record, :document, document)

            expect(record.errors.details).to eq(document: [{ error: :invalid }])
          end
        end

        context 'and the document has the raw CPF format' do
          context 'but its verification digit is invalid' do
            let(:document) { '12345670098' }

            it 'adds the custom message error' do
              cpf_validator.validate_each(record, :document, document)

              expect(record.errors.details).to eq(document: [{ error: :invalid }])
            end
          end

          context 'and its verification digit is valid' do
            let(:document) { '12345670088' }

            it 'adds no error' do
              cpf_validator.validate_each(record, :document, document)

              expect(record.errors).to be_empty
            end
          end
        end
      end
    end

    context 'when the formatted option is true' do
      context 'and no custom message is given' do
        subject(:cpf_validator) { described_class.new(attributes: [:document], formatted: true) }

        context 'but the document matches no CPF format' do
          let(:document) { '123.4567.008-8' }

          it 'adds an invalid format error' do
            cpf_validator.validate_each(record, :document, document)

            expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
          end
        end

        context 'but the document has the raw CPF format' do
          let(:document) { '12345670088' }

          it 'adds an invalid format error' do
            cpf_validator.validate_each(record, :document, document)

            expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
          end
        end

        context 'and the document has the formatted CPF format' do
          context 'but its verification digit is invalid' do
            let(:document) { '123.456.700-98' }

            it 'adds an invalid verification digit error' do
              cpf_validator.validate_each(record, :document, document)

              expect(record.errors.details).to eq(document: [{ error: :invalid_verification_digit }])
            end
          end

          context 'and its verification digit is valid' do
            let(:document) { '123.456.700-88' }

            it 'adds no error' do
              cpf_validator.validate_each(record, :document, document)

              expect(record.errors).to be_empty
            end
          end
        end
      end

      context 'and a custom message is given' do
        subject(:cpf_validator) { described_class.new(attributes: [:document], formatted: true, message: :invalid) }

        context 'but the document matches no CPF format' do
          let(:document) { '123.4567.008-8' }

          it 'adds the custom message error' do
            cpf_validator.validate_each(record, :document, document)

            expect(record.errors.details).to eq(document: [{ error: :invalid }])
          end
        end

        context 'but the document has the raw CPF format' do
          let(:document) { '12345670089' }

          it 'adds the custom message error' do
            cpf_validator.validate_each(record, :document, document)

            expect(record.errors.details).to eq(document: [{ error: :invalid }])
          end
        end

        context 'and the document has the formatted CPF format' do
          context 'but its verification digit is invalid' do
            let(:document) { '123.456.700-89' }

            it 'adds the custom message error' do
              cpf_validator.validate_each(record, :document, document)

              expect(record.errors.details).to eq(document: [{ error: :invalid }])
            end
          end

          context 'and its verification digit is valid' do
            let(:document) { '123.456.700-88' }

            it 'adds no error' do
              cpf_validator.validate_each(record, :document, document)

              expect(record.errors).to be_empty
            end
          end
        end
      end
    end
  end
end
