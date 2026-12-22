# frozen_string_literal: true

RSpec.describe BraDocumentValidation::CPFOrCNPJValidator do
  describe '#validate_each' do
    let(:record) { DocumentHolder.new }

    context 'when the formatted option is not informed' do
      context 'and no custom message is given' do
        subject(:cpf_or_cnpj_validator) { described_class.new(attributes: [:document]) }

        context 'but the document does not have the raw CPF format' do
          context 'and it does not have the raw CNPJ format either' do
            context 'but it matches no CPF or CNPJ format' do
              let(:document) { '123456' }

              it 'adds an invalid format error' do
                cpf_or_cnpj_validator.validate_each(record, :document, document)

                expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
              end
            end

            context 'but it has the formatted CPF format' do
              let(:document) { '123.456.700-88' }

              it 'adds an invalid format error' do
                cpf_or_cnpj_validator.validate_each(record, :document, document)

                expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
              end
            end

            context 'but it has the formatted CNPJ format' do
              let(:document) { '32.648.824/0001-69' }

              it 'adds an invalid format error' do
                cpf_or_cnpj_validator.validate_each(record, :document, document)

                expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
              end
            end
          end

          context 'and it has the raw CNPJ format' do
            context 'but its verification digit is invalid' do
              context 'and its digits alone form no valid CPF' do
                let(:document) { '32648824000164' }

                it 'adds an invalid verification digit error' do
                  cpf_or_cnpj_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_verification_digit }])
                end
              end

              context 'but its digits alone form a valid CPF' do
                let(:document) { 'ABC12345670088' }

                it 'adds an invalid verification digit error' do
                  cpf_or_cnpj_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_verification_digit }])
                end
              end
            end

            context 'and its verification digit is valid' do
              let(:document) { '32648824000169' }

              it 'adds no error' do
                cpf_or_cnpj_validator.validate_each(record, :document, document)

                expect(record.errors).to be_empty
              end
            end
          end
        end

        context 'and the document has the raw CPF format' do
          context 'but its verification digit is invalid' do
            let(:document) { '12345670089' }

            it 'adds an invalid verification digit error' do
              cpf_or_cnpj_validator.validate_each(record, :document, document)

              expect(record.errors.details).to eq(document: [{ error: :invalid_verification_digit }])
            end
          end

          context 'and its verification digit is valid' do
            let(:document) { '12345670088' }

            it 'adds no error' do
              cpf_or_cnpj_validator.validate_each(record, :document, document)

              expect(record.errors).to be_empty
            end
          end
        end
      end

      context 'and a custom message is given' do
        subject(:cpf_or_cnpj_validator) { described_class.new(attributes: [:document], message: :invalid) }

        context 'but the document does not have the raw CPF format' do
          context 'and it does not have the raw CNPJ format either' do
            context 'but it matches no CPF or CNPJ format' do
              let(:document) { '123456' }

              it 'adds the custom message error' do
                cpf_or_cnpj_validator.validate_each(record, :document, document)

                expect(record.errors.details).to eq(document: [{ error: :invalid }])
              end
            end

            context 'but it has the formatted CPF format' do
              let(:document) { '123.456.700-88' }

              it 'adds the custom message error' do
                cpf_or_cnpj_validator.validate_each(record, :document, document)

                expect(record.errors.details).to eq(document: [{ error: :invalid }])
              end
            end

            context 'but it has the formatted CNPJ format' do
              let(:document) { '32.648.824/0001-69' }

              it 'adds the custom message error' do
                cpf_or_cnpj_validator.validate_each(record, :document, document)

                expect(record.errors.details).to eq(document: [{ error: :invalid }])
              end
            end
          end

          context 'and it has the raw CNPJ format' do
            context 'but its verification digit is invalid' do
              context 'and its digits alone form no valid CPF' do
                let(:document) { '32648824000164' }

                it 'adds the custom message error' do
                  cpf_or_cnpj_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid }])
                end
              end

              context 'but its digits alone form a valid CPF' do
                let(:document) { 'ABC12345670088' }

                it 'adds the custom message error' do
                  cpf_or_cnpj_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid }])
                end
              end
            end

            context 'and its verification digit is valid' do
              let(:document) { '32648824000169' }

              it 'adds no error' do
                cpf_or_cnpj_validator.validate_each(record, :document, document)

                expect(record.errors).to be_empty
              end
            end
          end
        end

        context 'and the document has the raw CPF format' do
          context 'but its verification digit is invalid' do
            let(:document) { '12345670089' }

            it 'adds the custom message error' do
              cpf_or_cnpj_validator.validate_each(record, :document, document)

              expect(record.errors.details).to eq(document: [{ error: :invalid }])
            end
          end

          context 'and its verification digit is valid' do
            let(:document) { '12345670088' }

            it 'adds no error' do
              cpf_or_cnpj_validator.validate_each(record, :document, document)

              expect(record.errors).to be_empty
            end
          end
        end
      end
    end

    context 'when the formatted option is false' do
      context 'and no custom message is given' do
        subject(:cpf_or_cnpj_validator) { described_class.new(attributes: [:document], formatted: false) }

        context 'but the document does not have the raw CPF format' do
          context 'and it does not have the raw CNPJ format either' do
            context 'but it matches no CPF or CNPJ format' do
              let(:document) { '123456' }

              it 'adds an invalid format error' do
                cpf_or_cnpj_validator.validate_each(record, :document, document)

                expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
              end
            end

            context 'but it has the formatted CPF format' do
              let(:document) { '123.456.700-88' }

              it 'adds an invalid format error' do
                cpf_or_cnpj_validator.validate_each(record, :document, document)

                expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
              end
            end

            context 'but it has the formatted CNPJ format' do
              let(:document) { '32.648.824/0001-69' }

              it 'adds an invalid format error' do
                cpf_or_cnpj_validator.validate_each(record, :document, document)

                expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
              end
            end
          end

          context 'and it has the raw CNPJ format' do
            context 'but its verification digit is invalid' do
              context 'and its digits alone form no valid CPF' do
                let(:document) { '32648824000164' }

                it 'adds an invalid verification digit error' do
                  cpf_or_cnpj_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_verification_digit }])
                end
              end

              context 'but its digits alone form a valid CPF' do
                let(:document) { 'ABC12345670088' }

                it 'adds an invalid verification digit error' do
                  cpf_or_cnpj_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_verification_digit }])
                end
              end
            end

            context 'and its verification digit is valid' do
              let(:document) { '32648824000169' }

              it 'adds no error' do
                cpf_or_cnpj_validator.validate_each(record, :document, document)

                expect(record.errors).to be_empty
              end
            end
          end
        end

        context 'and the document has the raw CPF format' do
          context 'but its verification digit is invalid' do
            let(:document) { '12345670089' }

            it 'adds an invalid verification digit error' do
              cpf_or_cnpj_validator.validate_each(record, :document, document)

              expect(record.errors.details).to eq(document: [{ error: :invalid_verification_digit }])
            end
          end

          context 'and its verification digit is valid' do
            let(:document) { '12345670088' }

            it 'adds no error' do
              cpf_or_cnpj_validator.validate_each(record, :document, document)

              expect(record.errors).to be_empty
            end
          end
        end
      end

      context 'and a custom message is given' do
        subject(:cpf_or_cnpj_validator) do
          described_class.new(attributes: [:document], formatted: false, message: :invalid)
        end

        context 'but the document does not have the raw CPF format' do
          context 'and it does not have the raw CNPJ format either' do
            context 'but it matches no CPF or CNPJ format' do
              let(:document) { '123456' }

              it 'adds the custom message error' do
                cpf_or_cnpj_validator.validate_each(record, :document, document)

                expect(record.errors.details).to eq(document: [{ error: :invalid }])
              end
            end

            context 'but it has the formatted CPF format' do
              let(:document) { '123.456.700-88' }

              it 'adds the custom message error' do
                cpf_or_cnpj_validator.validate_each(record, :document, document)

                expect(record.errors.details).to eq(document: [{ error: :invalid }])
              end
            end

            context 'but it has the formatted CNPJ format' do
              let(:document) { '32.648.824/0001-69' }

              it 'adds the custom message error' do
                cpf_or_cnpj_validator.validate_each(record, :document, document)

                expect(record.errors.details).to eq(document: [{ error: :invalid }])
              end
            end
          end

          context 'and it has the raw CNPJ format' do
            context 'but its verification digit is invalid' do
              context 'and its digits alone form no valid CPF' do
                let(:document) { '32648824000164' }

                it 'adds the custom message error' do
                  cpf_or_cnpj_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid }])
                end
              end

              context 'but its digits alone form a valid CPF' do
                let(:document) { 'ABC12345670088' }

                it 'adds the custom message error' do
                  cpf_or_cnpj_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid }])
                end
              end
            end

            context 'and its verification digit is valid' do
              let(:document) { '32648824000169' }

              it 'adds no error' do
                cpf_or_cnpj_validator.validate_each(record, :document, document)

                expect(record.errors).to be_empty
              end
            end
          end
        end

        context 'and the document has the raw CPF format' do
          context 'but its verification digit is invalid' do
            let(:document) { '12345670089' }

            it 'adds the custom message error' do
              cpf_or_cnpj_validator.validate_each(record, :document, document)

              expect(record.errors.details).to eq(document: [{ error: :invalid }])
            end
          end

          context 'and its verification digit is valid' do
            let(:document) { '12345670088' }

            it 'adds no error' do
              cpf_or_cnpj_validator.validate_each(record, :document, document)

              expect(record.errors).to be_empty
            end
          end
        end
      end
    end

    context 'when the formatted option is true' do
      context 'and no custom message is given' do
        subject(:cpf_or_cnpj_validator) { described_class.new(attributes: [:document], formatted: true) }

        context 'but the document does not have the formatted CPF format' do
          context 'and it does not have the formatted CNPJ format either' do
            context 'but it matches no CPF or CNPJ format' do
              let(:document) { '123456' }

              it 'adds an invalid format error' do
                cpf_or_cnpj_validator.validate_each(record, :document, document)

                expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
              end
            end

            context 'but it has the raw CPF format' do
              let(:document) { '12345670088' }

              it 'adds an invalid format error' do
                cpf_or_cnpj_validator.validate_each(record, :document, document)

                expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
              end
            end

            context 'but it has the raw CNPJ format' do
              let(:document) { '32648824000169' }

              it 'adds an invalid format error' do
                cpf_or_cnpj_validator.validate_each(record, :document, document)

                expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
              end
            end
          end

          context 'and it has the formatted CNPJ format' do
            context 'but its verification digit is invalid' do
              context 'and its digits alone form no valid CPF' do
                let(:document) { '32.648.824/0001-64' }

                it 'adds an invalid verification digit error' do
                  cpf_or_cnpj_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_verification_digit }])
                end
              end

              context 'but its digits alone form a valid CPF' do
                let(:document) { 'AB.C12.345/6700-88' }

                it 'adds an invalid verification digit error' do
                  cpf_or_cnpj_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_verification_digit }])
                end
              end
            end

            context 'and its verification digit is valid' do
              let(:document) { '32.648.824/0001-69' }

              it 'adds no error' do
                cpf_or_cnpj_validator.validate_each(record, :document, document)

                expect(record.errors).to be_empty
              end
            end
          end
        end

        context 'and the document has the formatted CPF format' do
          context 'but its verification digit is invalid' do
            let(:document) { '123.456.700-89' }

            it 'adds an invalid verification digit error' do
              cpf_or_cnpj_validator.validate_each(record, :document, document)

              expect(record.errors.details).to eq(document: [{ error: :invalid_verification_digit }])
            end
          end

          context 'and its verification digit is valid' do
            let(:document) { '123.456.700-88' }

            it 'adds no error' do
              cpf_or_cnpj_validator.validate_each(record, :document, document)

              expect(record.errors).to be_empty
            end
          end
        end
      end

      context 'and a custom message is given' do
        subject(:cpf_or_cnpj_validator) do
          described_class.new(attributes: [:document], formatted: true, message: :invalid)
        end

        context 'but the document does not have the formatted CPF format' do
          context 'and it does not have the formatted CNPJ format either' do
            context 'but it matches no CPF or CNPJ format' do
              let(:document) { '123456' }

              it 'adds the custom message error' do
                cpf_or_cnpj_validator.validate_each(record, :document, document)

                expect(record.errors.details).to eq(document: [{ error: :invalid }])
              end
            end

            context 'but it has the raw CPF format' do
              let(:document) { '12345670088' }

              it 'adds the custom message error' do
                cpf_or_cnpj_validator.validate_each(record, :document, document)

                expect(record.errors.details).to eq(document: [{ error: :invalid }])
              end
            end

            context 'but it has the raw CNPJ format' do
              let(:document) { '32648824000169' }

              it 'adds the custom message error' do
                cpf_or_cnpj_validator.validate_each(record, :document, document)

                expect(record.errors.details).to eq(document: [{ error: :invalid }])
              end
            end
          end

          context 'and it has the formatted CNPJ format' do
            context 'but its verification digit is invalid' do
              context 'and its digits alone form no valid CPF' do
                let(:document) { '32.648.824/0001-64' }

                it 'adds the custom message error' do
                  cpf_or_cnpj_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid }])
                end
              end

              context 'but its digits alone form a valid CPF' do
                let(:document) { 'AB.C12.345/6700-88' }

                it 'adds the custom message error' do
                  cpf_or_cnpj_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid }])
                end
              end
            end

            context 'and its verification digit is valid' do
              let(:document) { '32.648.824/0001-69' }

              it 'adds no error' do
                cpf_or_cnpj_validator.validate_each(record, :document, document)

                expect(record.errors).to be_empty
              end
            end
          end
        end

        context 'and the document has the formatted CPF format' do
          context 'but its verification digit is invalid' do
            let(:document) { '123.456.700-89' }

            it 'adds the custom message error' do
              cpf_or_cnpj_validator.validate_each(record, :document, document)

              expect(record.errors.details).to eq(document: [{ error: :invalid }])
            end
          end

          context 'and its verification digit is valid' do
            let(:document) { '123.456.700-88' }

            it 'adds no error' do
              cpf_or_cnpj_validator.validate_each(record, :document, document)

              expect(record.errors).to be_empty
            end
          end
        end
      end
    end
  end
end
