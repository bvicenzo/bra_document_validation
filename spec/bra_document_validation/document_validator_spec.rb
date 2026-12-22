# frozen_string_literal: true

RSpec.describe BraDocumentValidation::DocumentValidator do
  describe '#initialize' do
    context 'when the validator does not declare its document kinds' do
      subject(:validator_class) { described_class }

      it 'raises NotImplementedError naming the validator' do
        expect { validator_class.new(attributes: [:document]) }
          .to raise_error(NotImplementedError, /BraDocumentValidation::DocumentValidator/)
      end
    end

    context 'when the validator declares its document kinds' do
      context 'but the declaration is nil' do
        subject(:validator_class) { Class.new(described_class) { define_method(:document_kinds) { nil } } }

        it 'raises ArgumentError asking for a kind' do
          expect { validator_class.new(attributes: [:document]) }
            .to raise_error(ArgumentError, /at least one document kind/)
        end
      end

      context 'and the declaration is a list' do
        context 'but it is empty' do
          subject(:validator_class) { Class.new(described_class) { define_method(:document_kinds) { [] } } }

          it 'raises ArgumentError asking for a kind' do
            expect { validator_class.new(attributes: [:document]) }
              .to raise_error(ArgumentError, /at least one document kind/)
          end
        end

        context 'and it has kinds' do
          context 'but none of them is known' do
            subject(:validator_class) { Class.new(described_class) { define_method(:document_kinds) { %i[rg cnh] } } }

            it 'raises ArgumentError naming the unknown kinds' do
              expect { validator_class.new(attributes: [:document]) }
                .to raise_error(ArgumentError, /unknown document kinds: rg, cnh\./)
            end
          end

          context 'but only some of them are known' do
            subject(:validator_class) { Class.new(described_class) { define_method(:document_kinds) { %i[cpf rg] } } }

            it 'raises ArgumentError naming only the unknown kinds' do
              expect { validator_class.new(attributes: [:document]) }
                .to raise_error(ArgumentError, /unknown document kinds: rg\./)
            end
          end

          context 'and all of them are known' do
            subject(:validator_class) { Class.new(described_class) { define_method(:document_kinds) { %i[cpf cnpj] } } }

            it 'builds the validator' do
              expect(validator_class.new(attributes: [:document])).to be_a(described_class)
            end
          end
        end
      end
    end
  end

  describe '#validate_each' do
    let(:record) { DocumentHolder.new }

    context 'when a single document kind is declared' do
      let(:validator_class) { Class.new(described_class) { define_method(:document_kinds) { %i[cpf] } } }

      context 'and the formatted option is not informed' do
        context 'and no custom message is given' do
          subject(:document_validator) { validator_class.new(attributes: [:document]) }

          context 'but the document is nil' do
            let(:document) { nil }

            it 'adds an invalid format error' do
              document_validator.validate_each(record, :document, document)

              expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
            end
          end

          context 'and the document is informed' do
            context 'but it does not have the format of the declared kind' do
              context 'and it has the format of no kind' do
                let(:document) { '123456' }

                it 'adds an invalid format error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
                end
              end

              context 'but it has the formatted format of the declared kind' do
                let(:document) { '123.456.700-88' }

                it 'adds an invalid format error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
                end
              end

              context 'but it has the raw format of a kind that is not declared' do
                let(:document) { '32648824000169' }

                it 'adds an invalid format error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
                end
              end
            end

            context 'and it has the raw format of the declared kind' do
              context 'but its verification digit is invalid' do
                let(:document) { '12345670089' }

                it 'adds an invalid verification digit error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_verification_digit }])
                end
              end

              context 'and its verification digit is valid' do
                context 'and it is a String' do
                  let(:document) { '12345670088' }

                  it 'adds no error' do
                    document_validator.validate_each(record, :document, document)

                    expect(record.errors).to be_empty
                  end
                end

                context 'and it is an Integer' do
                  let(:document) { 12_345_670_088 }

                  it 'adds no error' do
                    document_validator.validate_each(record, :document, document)

                    expect(record.errors).to be_empty
                  end
                end
              end
            end
          end
        end

        context 'and the message option is nil' do
          subject(:document_validator) { validator_class.new(attributes: [:document], message: nil) }

          context 'but the document is nil' do
            let(:document) { nil }

            it 'adds an invalid format error' do
              document_validator.validate_each(record, :document, document)

              expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
            end
          end

          context 'and the document is informed' do
            context 'but it does not have the format of the declared kind' do
              context 'and it has the format of no kind' do
                let(:document) { '123456' }

                it 'adds an invalid format error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
                end
              end

              context 'but it has the formatted format of the declared kind' do
                let(:document) { '123.456.700-88' }

                it 'adds an invalid format error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
                end
              end

              context 'but it has the raw format of a kind that is not declared' do
                let(:document) { '32648824000169' }

                it 'adds an invalid format error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
                end
              end
            end

            context 'and it has the raw format of the declared kind' do
              context 'but its verification digit is invalid' do
                let(:document) { '12345670089' }

                it 'adds an invalid verification digit error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_verification_digit }])
                end
              end

              context 'and its verification digit is valid' do
                context 'and it is a String' do
                  let(:document) { '12345670088' }

                  it 'adds no error' do
                    document_validator.validate_each(record, :document, document)

                    expect(record.errors).to be_empty
                  end
                end

                context 'and it is an Integer' do
                  let(:document) { 12_345_670_088 }

                  it 'adds no error' do
                    document_validator.validate_each(record, :document, document)

                    expect(record.errors).to be_empty
                  end
                end
              end
            end
          end
        end

        context 'and the message option is false' do
          subject(:document_validator) { validator_class.new(attributes: [:document], message: false) }

          context 'but the document is nil' do
            let(:document) { nil }

            it 'adds an invalid format error' do
              document_validator.validate_each(record, :document, document)

              expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
            end
          end

          context 'and the document is informed' do
            context 'but it does not have the format of the declared kind' do
              context 'and it has the format of no kind' do
                let(:document) { '123456' }

                it 'adds an invalid format error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
                end
              end

              context 'but it has the formatted format of the declared kind' do
                let(:document) { '123.456.700-88' }

                it 'adds an invalid format error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
                end
              end

              context 'but it has the raw format of a kind that is not declared' do
                let(:document) { '32648824000169' }

                it 'adds an invalid format error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
                end
              end
            end

            context 'and it has the raw format of the declared kind' do
              context 'but its verification digit is invalid' do
                let(:document) { '12345670089' }

                it 'adds an invalid verification digit error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_verification_digit }])
                end
              end

              context 'and its verification digit is valid' do
                context 'and it is a String' do
                  let(:document) { '12345670088' }

                  it 'adds no error' do
                    document_validator.validate_each(record, :document, document)

                    expect(record.errors).to be_empty
                  end
                end

                context 'and it is an Integer' do
                  let(:document) { 12_345_670_088 }

                  it 'adds no error' do
                    document_validator.validate_each(record, :document, document)

                    expect(record.errors).to be_empty
                  end
                end
              end
            end
          end
        end

        context 'and a custom message is given' do
          subject(:document_validator) { validator_class.new(attributes: [:document], message: :invalid) }

          context 'but the document is nil' do
            let(:document) { nil }

            it 'adds the custom message error' do
              document_validator.validate_each(record, :document, document)

              expect(record.errors.details).to eq(document: [{ error: :invalid }])
            end
          end

          context 'and the document is informed' do
            context 'but it does not have the format of the declared kind' do
              context 'and it has the format of no kind' do
                let(:document) { '123456' }

                it 'adds the custom message error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid }])
                end
              end

              context 'but it has the formatted format of the declared kind' do
                let(:document) { '123.456.700-88' }

                it 'adds the custom message error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid }])
                end
              end

              context 'but it has the raw format of a kind that is not declared' do
                let(:document) { '32648824000169' }

                it 'adds the custom message error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid }])
                end
              end
            end

            context 'and it has the raw format of the declared kind' do
              context 'but its verification digit is invalid' do
                let(:document) { '12345670089' }

                it 'adds the custom message error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid }])
                end
              end

              context 'and its verification digit is valid' do
                context 'and it is a String' do
                  let(:document) { '12345670088' }

                  it 'adds no error' do
                    document_validator.validate_each(record, :document, document)

                    expect(record.errors).to be_empty
                  end
                end

                context 'and it is an Integer' do
                  let(:document) { 12_345_670_088 }

                  it 'adds no error' do
                    document_validator.validate_each(record, :document, document)

                    expect(record.errors).to be_empty
                  end
                end
              end
            end
          end
        end
      end

      context 'and the formatted option is false' do
        context 'and no custom message is given' do
          subject(:document_validator) { validator_class.new(attributes: [:document], formatted: false) }

          context 'but the document is nil' do
            let(:document) { nil }

            it 'adds an invalid format error' do
              document_validator.validate_each(record, :document, document)

              expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
            end
          end

          context 'and the document is informed' do
            context 'but it does not have the format of the declared kind' do
              context 'and it has the format of no kind' do
                let(:document) { '123456' }

                it 'adds an invalid format error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
                end
              end

              context 'but it has the formatted format of the declared kind' do
                let(:document) { '123.456.700-88' }

                it 'adds an invalid format error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
                end
              end

              context 'but it has the raw format of a kind that is not declared' do
                let(:document) { '32648824000169' }

                it 'adds an invalid format error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
                end
              end
            end

            context 'and it has the raw format of the declared kind' do
              context 'but its verification digit is invalid' do
                let(:document) { '12345670089' }

                it 'adds an invalid verification digit error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_verification_digit }])
                end
              end

              context 'and its verification digit is valid' do
                context 'and it is a String' do
                  let(:document) { '12345670088' }

                  it 'adds no error' do
                    document_validator.validate_each(record, :document, document)

                    expect(record.errors).to be_empty
                  end
                end

                context 'and it is an Integer' do
                  let(:document) { 12_345_670_088 }

                  it 'adds no error' do
                    document_validator.validate_each(record, :document, document)

                    expect(record.errors).to be_empty
                  end
                end
              end
            end
          end
        end

        context 'and the message option is nil' do
          subject(:document_validator) { validator_class.new(attributes: [:document], formatted: false, message: nil) }

          context 'but the document is nil' do
            let(:document) { nil }

            it 'adds an invalid format error' do
              document_validator.validate_each(record, :document, document)

              expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
            end
          end

          context 'and the document is informed' do
            context 'but it does not have the format of the declared kind' do
              context 'and it has the format of no kind' do
                let(:document) { '123456' }

                it 'adds an invalid format error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
                end
              end

              context 'but it has the formatted format of the declared kind' do
                let(:document) { '123.456.700-88' }

                it 'adds an invalid format error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
                end
              end

              context 'but it has the raw format of a kind that is not declared' do
                let(:document) { '32648824000169' }

                it 'adds an invalid format error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
                end
              end
            end

            context 'and it has the raw format of the declared kind' do
              context 'but its verification digit is invalid' do
                let(:document) { '12345670089' }

                it 'adds an invalid verification digit error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_verification_digit }])
                end
              end

              context 'and its verification digit is valid' do
                context 'and it is a String' do
                  let(:document) { '12345670088' }

                  it 'adds no error' do
                    document_validator.validate_each(record, :document, document)

                    expect(record.errors).to be_empty
                  end
                end

                context 'and it is an Integer' do
                  let(:document) { 12_345_670_088 }

                  it 'adds no error' do
                    document_validator.validate_each(record, :document, document)

                    expect(record.errors).to be_empty
                  end
                end
              end
            end
          end
        end

        context 'and the message option is false' do
          subject(:document_validator) do
            validator_class.new(attributes: [:document], formatted: false, message: false)
          end

          context 'but the document is nil' do
            let(:document) { nil }

            it 'adds an invalid format error' do
              document_validator.validate_each(record, :document, document)

              expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
            end
          end

          context 'and the document is informed' do
            context 'but it does not have the format of the declared kind' do
              context 'and it has the format of no kind' do
                let(:document) { '123456' }

                it 'adds an invalid format error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
                end
              end

              context 'but it has the formatted format of the declared kind' do
                let(:document) { '123.456.700-88' }

                it 'adds an invalid format error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
                end
              end

              context 'but it has the raw format of a kind that is not declared' do
                let(:document) { '32648824000169' }

                it 'adds an invalid format error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
                end
              end
            end

            context 'and it has the raw format of the declared kind' do
              context 'but its verification digit is invalid' do
                let(:document) { '12345670089' }

                it 'adds an invalid verification digit error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_verification_digit }])
                end
              end

              context 'and its verification digit is valid' do
                context 'and it is a String' do
                  let(:document) { '12345670088' }

                  it 'adds no error' do
                    document_validator.validate_each(record, :document, document)

                    expect(record.errors).to be_empty
                  end
                end

                context 'and it is an Integer' do
                  let(:document) { 12_345_670_088 }

                  it 'adds no error' do
                    document_validator.validate_each(record, :document, document)

                    expect(record.errors).to be_empty
                  end
                end
              end
            end
          end
        end

        context 'and a custom message is given' do
          subject(:document_validator) do
            validator_class.new(attributes: [:document], formatted: false, message: :invalid)
          end

          context 'but the document is nil' do
            let(:document) { nil }

            it 'adds the custom message error' do
              document_validator.validate_each(record, :document, document)

              expect(record.errors.details).to eq(document: [{ error: :invalid }])
            end
          end

          context 'and the document is informed' do
            context 'but it does not have the format of the declared kind' do
              context 'and it has the format of no kind' do
                let(:document) { '123456' }

                it 'adds the custom message error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid }])
                end
              end

              context 'but it has the formatted format of the declared kind' do
                let(:document) { '123.456.700-88' }

                it 'adds the custom message error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid }])
                end
              end

              context 'but it has the raw format of a kind that is not declared' do
                let(:document) { '32648824000169' }

                it 'adds the custom message error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid }])
                end
              end
            end

            context 'and it has the raw format of the declared kind' do
              context 'but its verification digit is invalid' do
                let(:document) { '12345670089' }

                it 'adds the custom message error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid }])
                end
              end

              context 'and its verification digit is valid' do
                context 'and it is a String' do
                  let(:document) { '12345670088' }

                  it 'adds no error' do
                    document_validator.validate_each(record, :document, document)

                    expect(record.errors).to be_empty
                  end
                end

                context 'and it is an Integer' do
                  let(:document) { 12_345_670_088 }

                  it 'adds no error' do
                    document_validator.validate_each(record, :document, document)

                    expect(record.errors).to be_empty
                  end
                end
              end
            end
          end
        end
      end

      context 'and the formatted option is true' do
        context 'and no custom message is given' do
          subject(:document_validator) { validator_class.new(attributes: [:document], formatted: true) }

          context 'but the document is nil' do
            let(:document) { nil }

            it 'adds an invalid format error' do
              document_validator.validate_each(record, :document, document)

              expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
            end
          end

          context 'and the document is informed' do
            context 'but it does not have the format of the declared kind' do
              context 'and it has the format of no kind' do
                let(:document) { '123456' }

                it 'adds an invalid format error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
                end
              end

              context 'but it has the raw format of the declared kind' do
                let(:document) { '12345670088' }

                it 'adds an invalid format error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
                end
              end

              context 'but it has the formatted format of a kind that is not declared' do
                let(:document) { '32.648.824/0001-69' }

                it 'adds an invalid format error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
                end
              end
            end

            context 'and it has the formatted format of the declared kind' do
              context 'but its verification digit is invalid' do
                let(:document) { '123.456.700-89' }

                it 'adds an invalid verification digit error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_verification_digit }])
                end
              end

              context 'and its verification digit is valid' do
                let(:document) { '123.456.700-88' }

                it 'adds no error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors).to be_empty
                end
              end
            end
          end
        end

        context 'and the message option is nil' do
          subject(:document_validator) { validator_class.new(attributes: [:document], formatted: true, message: nil) }

          context 'but the document is nil' do
            let(:document) { nil }

            it 'adds an invalid format error' do
              document_validator.validate_each(record, :document, document)

              expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
            end
          end

          context 'and the document is informed' do
            context 'but it does not have the format of the declared kind' do
              context 'and it has the format of no kind' do
                let(:document) { '123456' }

                it 'adds an invalid format error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
                end
              end

              context 'but it has the raw format of the declared kind' do
                let(:document) { '12345670088' }

                it 'adds an invalid format error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
                end
              end

              context 'but it has the formatted format of a kind that is not declared' do
                let(:document) { '32.648.824/0001-69' }

                it 'adds an invalid format error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
                end
              end
            end

            context 'and it has the formatted format of the declared kind' do
              context 'but its verification digit is invalid' do
                let(:document) { '123.456.700-89' }

                it 'adds an invalid verification digit error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_verification_digit }])
                end
              end

              context 'and its verification digit is valid' do
                let(:document) { '123.456.700-88' }

                it 'adds no error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors).to be_empty
                end
              end
            end
          end
        end

        context 'and the message option is false' do
          subject(:document_validator) { validator_class.new(attributes: [:document], formatted: true, message: false) }

          context 'but the document is nil' do
            let(:document) { nil }

            it 'adds an invalid format error' do
              document_validator.validate_each(record, :document, document)

              expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
            end
          end

          context 'and the document is informed' do
            context 'but it does not have the format of the declared kind' do
              context 'and it has the format of no kind' do
                let(:document) { '123456' }

                it 'adds an invalid format error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
                end
              end

              context 'but it has the raw format of the declared kind' do
                let(:document) { '12345670088' }

                it 'adds an invalid format error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
                end
              end

              context 'but it has the formatted format of a kind that is not declared' do
                let(:document) { '32.648.824/0001-69' }

                it 'adds an invalid format error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
                end
              end
            end

            context 'and it has the formatted format of the declared kind' do
              context 'but its verification digit is invalid' do
                let(:document) { '123.456.700-89' }

                it 'adds an invalid verification digit error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_verification_digit }])
                end
              end

              context 'and its verification digit is valid' do
                let(:document) { '123.456.700-88' }

                it 'adds no error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors).to be_empty
                end
              end
            end
          end
        end

        context 'and a custom message is given' do
          subject(:document_validator) do
            validator_class.new(attributes: [:document], formatted: true, message: :invalid)
          end

          context 'but the document is nil' do
            let(:document) { nil }

            it 'adds the custom message error' do
              document_validator.validate_each(record, :document, document)

              expect(record.errors.details).to eq(document: [{ error: :invalid }])
            end
          end

          context 'and the document is informed' do
            context 'but it does not have the format of the declared kind' do
              context 'and it has the format of no kind' do
                let(:document) { '123456' }

                it 'adds the custom message error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid }])
                end
              end

              context 'but it has the raw format of the declared kind' do
                let(:document) { '12345670088' }

                it 'adds the custom message error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid }])
                end
              end

              context 'but it has the formatted format of a kind that is not declared' do
                let(:document) { '32.648.824/0001-69' }

                it 'adds the custom message error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid }])
                end
              end
            end

            context 'and it has the formatted format of the declared kind' do
              context 'but its verification digit is invalid' do
                let(:document) { '123.456.700-89' }

                it 'adds the custom message error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid }])
                end
              end

              context 'and its verification digit is valid' do
                let(:document) { '123.456.700-88' }

                it 'adds no error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors).to be_empty
                end
              end
            end
          end
        end
      end

      context 'and the formatted option is a truthy value other than true' do
        context 'and no custom message is given' do
          subject(:document_validator) { validator_class.new(attributes: [:document], formatted: 'no') }

          context 'but the document is nil' do
            let(:document) { nil }

            it 'adds an invalid format error' do
              document_validator.validate_each(record, :document, document)

              expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
            end
          end

          context 'and the document is informed' do
            context 'but it does not have the format of the declared kind' do
              context 'and it has the format of no kind' do
                let(:document) { '123456' }

                it 'adds an invalid format error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
                end
              end

              context 'but it has the raw format of the declared kind' do
                let(:document) { '12345670088' }

                it 'adds an invalid format error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
                end
              end

              context 'but it has the formatted format of a kind that is not declared' do
                let(:document) { '32.648.824/0001-69' }

                it 'adds an invalid format error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
                end
              end
            end

            context 'and it has the formatted format of the declared kind' do
              context 'but its verification digit is invalid' do
                let(:document) { '123.456.700-89' }

                it 'adds an invalid verification digit error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_verification_digit }])
                end
              end

              context 'and its verification digit is valid' do
                let(:document) { '123.456.700-88' }

                it 'adds no error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors).to be_empty
                end
              end
            end
          end
        end

        context 'and the message option is nil' do
          subject(:document_validator) { validator_class.new(attributes: [:document], formatted: 'no', message: nil) }

          context 'but the document is nil' do
            let(:document) { nil }

            it 'adds an invalid format error' do
              document_validator.validate_each(record, :document, document)

              expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
            end
          end

          context 'and the document is informed' do
            context 'but it does not have the format of the declared kind' do
              context 'and it has the format of no kind' do
                let(:document) { '123456' }

                it 'adds an invalid format error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
                end
              end

              context 'but it has the raw format of the declared kind' do
                let(:document) { '12345670088' }

                it 'adds an invalid format error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
                end
              end

              context 'but it has the formatted format of a kind that is not declared' do
                let(:document) { '32.648.824/0001-69' }

                it 'adds an invalid format error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
                end
              end
            end

            context 'and it has the formatted format of the declared kind' do
              context 'but its verification digit is invalid' do
                let(:document) { '123.456.700-89' }

                it 'adds an invalid verification digit error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_verification_digit }])
                end
              end

              context 'and its verification digit is valid' do
                let(:document) { '123.456.700-88' }

                it 'adds no error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors).to be_empty
                end
              end
            end
          end
        end

        context 'and the message option is false' do
          subject(:document_validator) { validator_class.new(attributes: [:document], formatted: 'no', message: false) }

          context 'but the document is nil' do
            let(:document) { nil }

            it 'adds an invalid format error' do
              document_validator.validate_each(record, :document, document)

              expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
            end
          end

          context 'and the document is informed' do
            context 'but it does not have the format of the declared kind' do
              context 'and it has the format of no kind' do
                let(:document) { '123456' }

                it 'adds an invalid format error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
                end
              end

              context 'but it has the raw format of the declared kind' do
                let(:document) { '12345670088' }

                it 'adds an invalid format error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
                end
              end

              context 'but it has the formatted format of a kind that is not declared' do
                let(:document) { '32.648.824/0001-69' }

                it 'adds an invalid format error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
                end
              end
            end

            context 'and it has the formatted format of the declared kind' do
              context 'but its verification digit is invalid' do
                let(:document) { '123.456.700-89' }

                it 'adds an invalid verification digit error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_verification_digit }])
                end
              end

              context 'and its verification digit is valid' do
                let(:document) { '123.456.700-88' }

                it 'adds no error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors).to be_empty
                end
              end
            end
          end
        end

        context 'and a custom message is given' do
          subject(:document_validator) do
            validator_class.new(attributes: [:document], formatted: 'no', message: :invalid)
          end

          context 'but the document is nil' do
            let(:document) { nil }

            it 'adds the custom message error' do
              document_validator.validate_each(record, :document, document)

              expect(record.errors.details).to eq(document: [{ error: :invalid }])
            end
          end

          context 'and the document is informed' do
            context 'but it does not have the format of the declared kind' do
              context 'and it has the format of no kind' do
                let(:document) { '123456' }

                it 'adds the custom message error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid }])
                end
              end

              context 'but it has the raw format of the declared kind' do
                let(:document) { '12345670088' }

                it 'adds the custom message error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid }])
                end
              end

              context 'but it has the formatted format of a kind that is not declared' do
                let(:document) { '32.648.824/0001-69' }

                it 'adds the custom message error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid }])
                end
              end
            end

            context 'and it has the formatted format of the declared kind' do
              context 'but its verification digit is invalid' do
                let(:document) { '123.456.700-89' }

                it 'adds the custom message error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid }])
                end
              end

              context 'and its verification digit is valid' do
                let(:document) { '123.456.700-88' }

                it 'adds no error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors).to be_empty
                end
              end
            end
          end
        end
      end
    end

    context 'when more than one document kind is declared' do
      let(:validator_class) { Class.new(described_class) { define_method(:document_kinds) { %i[cpf cnpj] } } }

      context 'and the formatted option is not informed' do
        context 'and no custom message is given' do
          subject(:document_validator) { validator_class.new(attributes: [:document]) }

          context 'but the document is nil' do
            let(:document) { nil }

            it 'adds an invalid format error' do
              document_validator.validate_each(record, :document, document)

              expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
            end
          end

          context 'and the document is informed' do
            context 'but it has the format of none of the declared kinds' do
              context 'and it has the format of no kind' do
                let(:document) { '123456' }

                it 'adds an invalid format error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
                end
              end

              context 'but it has the formatted format of the first declared kind' do
                let(:document) { '123.456.700-88' }

                it 'adds an invalid format error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
                end
              end

              context 'but it has the formatted format of the other declared kind' do
                let(:document) { '32.648.824/0001-69' }

                it 'adds an invalid format error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
                end
              end
            end

            context 'and it has the raw format of the first declared kind' do
              context 'but its verification digit is invalid' do
                let(:document) { '12345670089' }

                it 'adds an invalid verification digit error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_verification_digit }])
                end
              end

              context 'and its verification digit is valid' do
                context 'and it is a String' do
                  let(:document) { '12345670088' }

                  it 'adds no error' do
                    document_validator.validate_each(record, :document, document)

                    expect(record.errors).to be_empty
                  end
                end

                context 'and it is an Integer' do
                  let(:document) { 12_345_670_088 }

                  it 'adds no error' do
                    document_validator.validate_each(record, :document, document)

                    expect(record.errors).to be_empty
                  end
                end
              end
            end

            context 'and it has the raw format of the other declared kind' do
              context 'but its verification digit is invalid' do
                context 'and its digits alone are not valid for the first kind' do
                  let(:document) { '32648824000164' }

                  it 'adds an invalid verification digit error' do
                    document_validator.validate_each(record, :document, document)

                    expect(record.errors.details).to eq(document: [{ error: :invalid_verification_digit }])
                  end
                end

                context 'but its digits alone are valid for the first kind' do
                  let(:document) { 'ABC12345670088' }

                  it 'adds an invalid verification digit error' do
                    document_validator.validate_each(record, :document, document)

                    expect(record.errors.details).to eq(document: [{ error: :invalid_verification_digit }])
                  end
                end
              end

              context 'and its verification digit is valid' do
                context 'and it is a String' do
                  let(:document) { '32648824000169' }

                  it 'adds no error' do
                    document_validator.validate_each(record, :document, document)

                    expect(record.errors).to be_empty
                  end
                end

                context 'and it is an Integer' do
                  let(:document) { 32_648_824_000_169 }

                  it 'adds no error' do
                    document_validator.validate_each(record, :document, document)

                    expect(record.errors).to be_empty
                  end
                end
              end
            end
          end
        end

        context 'and the message option is nil' do
          subject(:document_validator) { validator_class.new(attributes: [:document], message: nil) }

          context 'but the document is nil' do
            let(:document) { nil }

            it 'adds an invalid format error' do
              document_validator.validate_each(record, :document, document)

              expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
            end
          end

          context 'and the document is informed' do
            context 'but it has the format of none of the declared kinds' do
              context 'and it has the format of no kind' do
                let(:document) { '123456' }

                it 'adds an invalid format error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
                end
              end

              context 'but it has the formatted format of the first declared kind' do
                let(:document) { '123.456.700-88' }

                it 'adds an invalid format error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
                end
              end

              context 'but it has the formatted format of the other declared kind' do
                let(:document) { '32.648.824/0001-69' }

                it 'adds an invalid format error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
                end
              end
            end

            context 'and it has the raw format of the first declared kind' do
              context 'but its verification digit is invalid' do
                let(:document) { '12345670089' }

                it 'adds an invalid verification digit error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_verification_digit }])
                end
              end

              context 'and its verification digit is valid' do
                context 'and it is a String' do
                  let(:document) { '12345670088' }

                  it 'adds no error' do
                    document_validator.validate_each(record, :document, document)

                    expect(record.errors).to be_empty
                  end
                end

                context 'and it is an Integer' do
                  let(:document) { 12_345_670_088 }

                  it 'adds no error' do
                    document_validator.validate_each(record, :document, document)

                    expect(record.errors).to be_empty
                  end
                end
              end
            end

            context 'and it has the raw format of the other declared kind' do
              context 'but its verification digit is invalid' do
                context 'and its digits alone are not valid for the first kind' do
                  let(:document) { '32648824000164' }

                  it 'adds an invalid verification digit error' do
                    document_validator.validate_each(record, :document, document)

                    expect(record.errors.details).to eq(document: [{ error: :invalid_verification_digit }])
                  end
                end

                context 'but its digits alone are valid for the first kind' do
                  let(:document) { 'ABC12345670088' }

                  it 'adds an invalid verification digit error' do
                    document_validator.validate_each(record, :document, document)

                    expect(record.errors.details).to eq(document: [{ error: :invalid_verification_digit }])
                  end
                end
              end

              context 'and its verification digit is valid' do
                context 'and it is a String' do
                  let(:document) { '32648824000169' }

                  it 'adds no error' do
                    document_validator.validate_each(record, :document, document)

                    expect(record.errors).to be_empty
                  end
                end

                context 'and it is an Integer' do
                  let(:document) { 32_648_824_000_169 }

                  it 'adds no error' do
                    document_validator.validate_each(record, :document, document)

                    expect(record.errors).to be_empty
                  end
                end
              end
            end
          end
        end

        context 'and the message option is false' do
          subject(:document_validator) { validator_class.new(attributes: [:document], message: false) }

          context 'but the document is nil' do
            let(:document) { nil }

            it 'adds an invalid format error' do
              document_validator.validate_each(record, :document, document)

              expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
            end
          end

          context 'and the document is informed' do
            context 'but it has the format of none of the declared kinds' do
              context 'and it has the format of no kind' do
                let(:document) { '123456' }

                it 'adds an invalid format error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
                end
              end

              context 'but it has the formatted format of the first declared kind' do
                let(:document) { '123.456.700-88' }

                it 'adds an invalid format error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
                end
              end

              context 'but it has the formatted format of the other declared kind' do
                let(:document) { '32.648.824/0001-69' }

                it 'adds an invalid format error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
                end
              end
            end

            context 'and it has the raw format of the first declared kind' do
              context 'but its verification digit is invalid' do
                let(:document) { '12345670089' }

                it 'adds an invalid verification digit error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_verification_digit }])
                end
              end

              context 'and its verification digit is valid' do
                context 'and it is a String' do
                  let(:document) { '12345670088' }

                  it 'adds no error' do
                    document_validator.validate_each(record, :document, document)

                    expect(record.errors).to be_empty
                  end
                end

                context 'and it is an Integer' do
                  let(:document) { 12_345_670_088 }

                  it 'adds no error' do
                    document_validator.validate_each(record, :document, document)

                    expect(record.errors).to be_empty
                  end
                end
              end
            end

            context 'and it has the raw format of the other declared kind' do
              context 'but its verification digit is invalid' do
                context 'and its digits alone are not valid for the first kind' do
                  let(:document) { '32648824000164' }

                  it 'adds an invalid verification digit error' do
                    document_validator.validate_each(record, :document, document)

                    expect(record.errors.details).to eq(document: [{ error: :invalid_verification_digit }])
                  end
                end

                context 'but its digits alone are valid for the first kind' do
                  let(:document) { 'ABC12345670088' }

                  it 'adds an invalid verification digit error' do
                    document_validator.validate_each(record, :document, document)

                    expect(record.errors.details).to eq(document: [{ error: :invalid_verification_digit }])
                  end
                end
              end

              context 'and its verification digit is valid' do
                context 'and it is a String' do
                  let(:document) { '32648824000169' }

                  it 'adds no error' do
                    document_validator.validate_each(record, :document, document)

                    expect(record.errors).to be_empty
                  end
                end

                context 'and it is an Integer' do
                  let(:document) { 32_648_824_000_169 }

                  it 'adds no error' do
                    document_validator.validate_each(record, :document, document)

                    expect(record.errors).to be_empty
                  end
                end
              end
            end
          end
        end

        context 'and a custom message is given' do
          subject(:document_validator) { validator_class.new(attributes: [:document], message: :invalid) }

          context 'but the document is nil' do
            let(:document) { nil }

            it 'adds the custom message error' do
              document_validator.validate_each(record, :document, document)

              expect(record.errors.details).to eq(document: [{ error: :invalid }])
            end
          end

          context 'and the document is informed' do
            context 'but it has the format of none of the declared kinds' do
              context 'and it has the format of no kind' do
                let(:document) { '123456' }

                it 'adds the custom message error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid }])
                end
              end

              context 'but it has the formatted format of the first declared kind' do
                let(:document) { '123.456.700-88' }

                it 'adds the custom message error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid }])
                end
              end

              context 'but it has the formatted format of the other declared kind' do
                let(:document) { '32.648.824/0001-69' }

                it 'adds the custom message error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid }])
                end
              end
            end

            context 'and it has the raw format of the first declared kind' do
              context 'but its verification digit is invalid' do
                let(:document) { '12345670089' }

                it 'adds the custom message error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid }])
                end
              end

              context 'and its verification digit is valid' do
                context 'and it is a String' do
                  let(:document) { '12345670088' }

                  it 'adds no error' do
                    document_validator.validate_each(record, :document, document)

                    expect(record.errors).to be_empty
                  end
                end

                context 'and it is an Integer' do
                  let(:document) { 12_345_670_088 }

                  it 'adds no error' do
                    document_validator.validate_each(record, :document, document)

                    expect(record.errors).to be_empty
                  end
                end
              end
            end

            context 'and it has the raw format of the other declared kind' do
              context 'but its verification digit is invalid' do
                context 'and its digits alone are not valid for the first kind' do
                  let(:document) { '32648824000164' }

                  it 'adds the custom message error' do
                    document_validator.validate_each(record, :document, document)

                    expect(record.errors.details).to eq(document: [{ error: :invalid }])
                  end
                end

                context 'but its digits alone are valid for the first kind' do
                  let(:document) { 'ABC12345670088' }

                  it 'adds the custom message error' do
                    document_validator.validate_each(record, :document, document)

                    expect(record.errors.details).to eq(document: [{ error: :invalid }])
                  end
                end
              end

              context 'and its verification digit is valid' do
                context 'and it is a String' do
                  let(:document) { '32648824000169' }

                  it 'adds no error' do
                    document_validator.validate_each(record, :document, document)

                    expect(record.errors).to be_empty
                  end
                end

                context 'and it is an Integer' do
                  let(:document) { 32_648_824_000_169 }

                  it 'adds no error' do
                    document_validator.validate_each(record, :document, document)

                    expect(record.errors).to be_empty
                  end
                end
              end
            end
          end
        end
      end

      context 'and the formatted option is false' do
        context 'and no custom message is given' do
          subject(:document_validator) { validator_class.new(attributes: [:document], formatted: false) }

          context 'but the document is nil' do
            let(:document) { nil }

            it 'adds an invalid format error' do
              document_validator.validate_each(record, :document, document)

              expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
            end
          end

          context 'and the document is informed' do
            context 'but it has the format of none of the declared kinds' do
              context 'and it has the format of no kind' do
                let(:document) { '123456' }

                it 'adds an invalid format error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
                end
              end

              context 'but it has the formatted format of the first declared kind' do
                let(:document) { '123.456.700-88' }

                it 'adds an invalid format error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
                end
              end

              context 'but it has the formatted format of the other declared kind' do
                let(:document) { '32.648.824/0001-69' }

                it 'adds an invalid format error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
                end
              end
            end

            context 'and it has the raw format of the first declared kind' do
              context 'but its verification digit is invalid' do
                let(:document) { '12345670089' }

                it 'adds an invalid verification digit error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_verification_digit }])
                end
              end

              context 'and its verification digit is valid' do
                context 'and it is a String' do
                  let(:document) { '12345670088' }

                  it 'adds no error' do
                    document_validator.validate_each(record, :document, document)

                    expect(record.errors).to be_empty
                  end
                end

                context 'and it is an Integer' do
                  let(:document) { 12_345_670_088 }

                  it 'adds no error' do
                    document_validator.validate_each(record, :document, document)

                    expect(record.errors).to be_empty
                  end
                end
              end
            end

            context 'and it has the raw format of the other declared kind' do
              context 'but its verification digit is invalid' do
                context 'and its digits alone are not valid for the first kind' do
                  let(:document) { '32648824000164' }

                  it 'adds an invalid verification digit error' do
                    document_validator.validate_each(record, :document, document)

                    expect(record.errors.details).to eq(document: [{ error: :invalid_verification_digit }])
                  end
                end

                context 'but its digits alone are valid for the first kind' do
                  let(:document) { 'ABC12345670088' }

                  it 'adds an invalid verification digit error' do
                    document_validator.validate_each(record, :document, document)

                    expect(record.errors.details).to eq(document: [{ error: :invalid_verification_digit }])
                  end
                end
              end

              context 'and its verification digit is valid' do
                context 'and it is a String' do
                  let(:document) { '32648824000169' }

                  it 'adds no error' do
                    document_validator.validate_each(record, :document, document)

                    expect(record.errors).to be_empty
                  end
                end

                context 'and it is an Integer' do
                  let(:document) { 32_648_824_000_169 }

                  it 'adds no error' do
                    document_validator.validate_each(record, :document, document)

                    expect(record.errors).to be_empty
                  end
                end
              end
            end
          end
        end

        context 'and the message option is nil' do
          subject(:document_validator) { validator_class.new(attributes: [:document], formatted: false, message: nil) }

          context 'but the document is nil' do
            let(:document) { nil }

            it 'adds an invalid format error' do
              document_validator.validate_each(record, :document, document)

              expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
            end
          end

          context 'and the document is informed' do
            context 'but it has the format of none of the declared kinds' do
              context 'and it has the format of no kind' do
                let(:document) { '123456' }

                it 'adds an invalid format error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
                end
              end

              context 'but it has the formatted format of the first declared kind' do
                let(:document) { '123.456.700-88' }

                it 'adds an invalid format error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
                end
              end

              context 'but it has the formatted format of the other declared kind' do
                let(:document) { '32.648.824/0001-69' }

                it 'adds an invalid format error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
                end
              end
            end

            context 'and it has the raw format of the first declared kind' do
              context 'but its verification digit is invalid' do
                let(:document) { '12345670089' }

                it 'adds an invalid verification digit error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_verification_digit }])
                end
              end

              context 'and its verification digit is valid' do
                context 'and it is a String' do
                  let(:document) { '12345670088' }

                  it 'adds no error' do
                    document_validator.validate_each(record, :document, document)

                    expect(record.errors).to be_empty
                  end
                end

                context 'and it is an Integer' do
                  let(:document) { 12_345_670_088 }

                  it 'adds no error' do
                    document_validator.validate_each(record, :document, document)

                    expect(record.errors).to be_empty
                  end
                end
              end
            end

            context 'and it has the raw format of the other declared kind' do
              context 'but its verification digit is invalid' do
                context 'and its digits alone are not valid for the first kind' do
                  let(:document) { '32648824000164' }

                  it 'adds an invalid verification digit error' do
                    document_validator.validate_each(record, :document, document)

                    expect(record.errors.details).to eq(document: [{ error: :invalid_verification_digit }])
                  end
                end

                context 'but its digits alone are valid for the first kind' do
                  let(:document) { 'ABC12345670088' }

                  it 'adds an invalid verification digit error' do
                    document_validator.validate_each(record, :document, document)

                    expect(record.errors.details).to eq(document: [{ error: :invalid_verification_digit }])
                  end
                end
              end

              context 'and its verification digit is valid' do
                context 'and it is a String' do
                  let(:document) { '32648824000169' }

                  it 'adds no error' do
                    document_validator.validate_each(record, :document, document)

                    expect(record.errors).to be_empty
                  end
                end

                context 'and it is an Integer' do
                  let(:document) { 32_648_824_000_169 }

                  it 'adds no error' do
                    document_validator.validate_each(record, :document, document)

                    expect(record.errors).to be_empty
                  end
                end
              end
            end
          end
        end

        context 'and the message option is false' do
          subject(:document_validator) do
            validator_class.new(attributes: [:document], formatted: false, message: false)
          end

          context 'but the document is nil' do
            let(:document) { nil }

            it 'adds an invalid format error' do
              document_validator.validate_each(record, :document, document)

              expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
            end
          end

          context 'and the document is informed' do
            context 'but it has the format of none of the declared kinds' do
              context 'and it has the format of no kind' do
                let(:document) { '123456' }

                it 'adds an invalid format error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
                end
              end

              context 'but it has the formatted format of the first declared kind' do
                let(:document) { '123.456.700-88' }

                it 'adds an invalid format error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
                end
              end

              context 'but it has the formatted format of the other declared kind' do
                let(:document) { '32.648.824/0001-69' }

                it 'adds an invalid format error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
                end
              end
            end

            context 'and it has the raw format of the first declared kind' do
              context 'but its verification digit is invalid' do
                let(:document) { '12345670089' }

                it 'adds an invalid verification digit error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_verification_digit }])
                end
              end

              context 'and its verification digit is valid' do
                context 'and it is a String' do
                  let(:document) { '12345670088' }

                  it 'adds no error' do
                    document_validator.validate_each(record, :document, document)

                    expect(record.errors).to be_empty
                  end
                end

                context 'and it is an Integer' do
                  let(:document) { 12_345_670_088 }

                  it 'adds no error' do
                    document_validator.validate_each(record, :document, document)

                    expect(record.errors).to be_empty
                  end
                end
              end
            end

            context 'and it has the raw format of the other declared kind' do
              context 'but its verification digit is invalid' do
                context 'and its digits alone are not valid for the first kind' do
                  let(:document) { '32648824000164' }

                  it 'adds an invalid verification digit error' do
                    document_validator.validate_each(record, :document, document)

                    expect(record.errors.details).to eq(document: [{ error: :invalid_verification_digit }])
                  end
                end

                context 'but its digits alone are valid for the first kind' do
                  let(:document) { 'ABC12345670088' }

                  it 'adds an invalid verification digit error' do
                    document_validator.validate_each(record, :document, document)

                    expect(record.errors.details).to eq(document: [{ error: :invalid_verification_digit }])
                  end
                end
              end

              context 'and its verification digit is valid' do
                context 'and it is a String' do
                  let(:document) { '32648824000169' }

                  it 'adds no error' do
                    document_validator.validate_each(record, :document, document)

                    expect(record.errors).to be_empty
                  end
                end

                context 'and it is an Integer' do
                  let(:document) { 32_648_824_000_169 }

                  it 'adds no error' do
                    document_validator.validate_each(record, :document, document)

                    expect(record.errors).to be_empty
                  end
                end
              end
            end
          end
        end

        context 'and a custom message is given' do
          subject(:document_validator) do
            validator_class.new(attributes: [:document], formatted: false, message: :invalid)
          end

          context 'but the document is nil' do
            let(:document) { nil }

            it 'adds the custom message error' do
              document_validator.validate_each(record, :document, document)

              expect(record.errors.details).to eq(document: [{ error: :invalid }])
            end
          end

          context 'and the document is informed' do
            context 'but it has the format of none of the declared kinds' do
              context 'and it has the format of no kind' do
                let(:document) { '123456' }

                it 'adds the custom message error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid }])
                end
              end

              context 'but it has the formatted format of the first declared kind' do
                let(:document) { '123.456.700-88' }

                it 'adds the custom message error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid }])
                end
              end

              context 'but it has the formatted format of the other declared kind' do
                let(:document) { '32.648.824/0001-69' }

                it 'adds the custom message error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid }])
                end
              end
            end

            context 'and it has the raw format of the first declared kind' do
              context 'but its verification digit is invalid' do
                let(:document) { '12345670089' }

                it 'adds the custom message error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid }])
                end
              end

              context 'and its verification digit is valid' do
                context 'and it is a String' do
                  let(:document) { '12345670088' }

                  it 'adds no error' do
                    document_validator.validate_each(record, :document, document)

                    expect(record.errors).to be_empty
                  end
                end

                context 'and it is an Integer' do
                  let(:document) { 12_345_670_088 }

                  it 'adds no error' do
                    document_validator.validate_each(record, :document, document)

                    expect(record.errors).to be_empty
                  end
                end
              end
            end

            context 'and it has the raw format of the other declared kind' do
              context 'but its verification digit is invalid' do
                context 'and its digits alone are not valid for the first kind' do
                  let(:document) { '32648824000164' }

                  it 'adds the custom message error' do
                    document_validator.validate_each(record, :document, document)

                    expect(record.errors.details).to eq(document: [{ error: :invalid }])
                  end
                end

                context 'but its digits alone are valid for the first kind' do
                  let(:document) { 'ABC12345670088' }

                  it 'adds the custom message error' do
                    document_validator.validate_each(record, :document, document)

                    expect(record.errors.details).to eq(document: [{ error: :invalid }])
                  end
                end
              end

              context 'and its verification digit is valid' do
                context 'and it is a String' do
                  let(:document) { '32648824000169' }

                  it 'adds no error' do
                    document_validator.validate_each(record, :document, document)

                    expect(record.errors).to be_empty
                  end
                end

                context 'and it is an Integer' do
                  let(:document) { 32_648_824_000_169 }

                  it 'adds no error' do
                    document_validator.validate_each(record, :document, document)

                    expect(record.errors).to be_empty
                  end
                end
              end
            end
          end
        end
      end

      context 'and the formatted option is true' do
        context 'and no custom message is given' do
          subject(:document_validator) { validator_class.new(attributes: [:document], formatted: true) }

          context 'but the document is nil' do
            let(:document) { nil }

            it 'adds an invalid format error' do
              document_validator.validate_each(record, :document, document)

              expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
            end
          end

          context 'and the document is informed' do
            context 'but it has the format of none of the declared kinds' do
              context 'and it has the format of no kind' do
                let(:document) { '123456' }

                it 'adds an invalid format error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
                end
              end

              context 'but it has the raw format of the first declared kind' do
                let(:document) { '12345670088' }

                it 'adds an invalid format error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
                end
              end

              context 'but it has the raw format of the other declared kind' do
                let(:document) { '32648824000169' }

                it 'adds an invalid format error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
                end
              end
            end

            context 'and it has the formatted format of the first declared kind' do
              context 'but its verification digit is invalid' do
                let(:document) { '123.456.700-89' }

                it 'adds an invalid verification digit error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_verification_digit }])
                end
              end

              context 'and its verification digit is valid' do
                let(:document) { '123.456.700-88' }

                it 'adds no error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors).to be_empty
                end
              end
            end

            context 'and it has the formatted format of the other declared kind' do
              context 'but its verification digit is invalid' do
                context 'and its digits alone are not valid for the first kind' do
                  let(:document) { '32.648.824/0001-64' }

                  it 'adds an invalid verification digit error' do
                    document_validator.validate_each(record, :document, document)

                    expect(record.errors.details).to eq(document: [{ error: :invalid_verification_digit }])
                  end
                end

                context 'but its digits alone are valid for the first kind' do
                  let(:document) { 'AB.C12.345/6700-88' }

                  it 'adds an invalid verification digit error' do
                    document_validator.validate_each(record, :document, document)

                    expect(record.errors.details).to eq(document: [{ error: :invalid_verification_digit }])
                  end
                end
              end

              context 'and its verification digit is valid' do
                let(:document) { '32.648.824/0001-69' }

                it 'adds no error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors).to be_empty
                end
              end
            end
          end
        end

        context 'and the message option is nil' do
          subject(:document_validator) { validator_class.new(attributes: [:document], formatted: true, message: nil) }

          context 'but the document is nil' do
            let(:document) { nil }

            it 'adds an invalid format error' do
              document_validator.validate_each(record, :document, document)

              expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
            end
          end

          context 'and the document is informed' do
            context 'but it has the format of none of the declared kinds' do
              context 'and it has the format of no kind' do
                let(:document) { '123456' }

                it 'adds an invalid format error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
                end
              end

              context 'but it has the raw format of the first declared kind' do
                let(:document) { '12345670088' }

                it 'adds an invalid format error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
                end
              end

              context 'but it has the raw format of the other declared kind' do
                let(:document) { '32648824000169' }

                it 'adds an invalid format error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
                end
              end
            end

            context 'and it has the formatted format of the first declared kind' do
              context 'but its verification digit is invalid' do
                let(:document) { '123.456.700-89' }

                it 'adds an invalid verification digit error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_verification_digit }])
                end
              end

              context 'and its verification digit is valid' do
                let(:document) { '123.456.700-88' }

                it 'adds no error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors).to be_empty
                end
              end
            end

            context 'and it has the formatted format of the other declared kind' do
              context 'but its verification digit is invalid' do
                context 'and its digits alone are not valid for the first kind' do
                  let(:document) { '32.648.824/0001-64' }

                  it 'adds an invalid verification digit error' do
                    document_validator.validate_each(record, :document, document)

                    expect(record.errors.details).to eq(document: [{ error: :invalid_verification_digit }])
                  end
                end

                context 'but its digits alone are valid for the first kind' do
                  let(:document) { 'AB.C12.345/6700-88' }

                  it 'adds an invalid verification digit error' do
                    document_validator.validate_each(record, :document, document)

                    expect(record.errors.details).to eq(document: [{ error: :invalid_verification_digit }])
                  end
                end
              end

              context 'and its verification digit is valid' do
                let(:document) { '32.648.824/0001-69' }

                it 'adds no error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors).to be_empty
                end
              end
            end
          end
        end

        context 'and the message option is false' do
          subject(:document_validator) { validator_class.new(attributes: [:document], formatted: true, message: false) }

          context 'but the document is nil' do
            let(:document) { nil }

            it 'adds an invalid format error' do
              document_validator.validate_each(record, :document, document)

              expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
            end
          end

          context 'and the document is informed' do
            context 'but it has the format of none of the declared kinds' do
              context 'and it has the format of no kind' do
                let(:document) { '123456' }

                it 'adds an invalid format error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
                end
              end

              context 'but it has the raw format of the first declared kind' do
                let(:document) { '12345670088' }

                it 'adds an invalid format error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
                end
              end

              context 'but it has the raw format of the other declared kind' do
                let(:document) { '32648824000169' }

                it 'adds an invalid format error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
                end
              end
            end

            context 'and it has the formatted format of the first declared kind' do
              context 'but its verification digit is invalid' do
                let(:document) { '123.456.700-89' }

                it 'adds an invalid verification digit error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_verification_digit }])
                end
              end

              context 'and its verification digit is valid' do
                let(:document) { '123.456.700-88' }

                it 'adds no error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors).to be_empty
                end
              end
            end

            context 'and it has the formatted format of the other declared kind' do
              context 'but its verification digit is invalid' do
                context 'and its digits alone are not valid for the first kind' do
                  let(:document) { '32.648.824/0001-64' }

                  it 'adds an invalid verification digit error' do
                    document_validator.validate_each(record, :document, document)

                    expect(record.errors.details).to eq(document: [{ error: :invalid_verification_digit }])
                  end
                end

                context 'but its digits alone are valid for the first kind' do
                  let(:document) { 'AB.C12.345/6700-88' }

                  it 'adds an invalid verification digit error' do
                    document_validator.validate_each(record, :document, document)

                    expect(record.errors.details).to eq(document: [{ error: :invalid_verification_digit }])
                  end
                end
              end

              context 'and its verification digit is valid' do
                let(:document) { '32.648.824/0001-69' }

                it 'adds no error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors).to be_empty
                end
              end
            end
          end
        end

        context 'and a custom message is given' do
          subject(:document_validator) do
            validator_class.new(attributes: [:document], formatted: true, message: :invalid)
          end

          context 'but the document is nil' do
            let(:document) { nil }

            it 'adds the custom message error' do
              document_validator.validate_each(record, :document, document)

              expect(record.errors.details).to eq(document: [{ error: :invalid }])
            end
          end

          context 'and the document is informed' do
            context 'but it has the format of none of the declared kinds' do
              context 'and it has the format of no kind' do
                let(:document) { '123456' }

                it 'adds the custom message error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid }])
                end
              end

              context 'but it has the raw format of the first declared kind' do
                let(:document) { '12345670088' }

                it 'adds the custom message error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid }])
                end
              end

              context 'but it has the raw format of the other declared kind' do
                let(:document) { '32648824000169' }

                it 'adds the custom message error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid }])
                end
              end
            end

            context 'and it has the formatted format of the first declared kind' do
              context 'but its verification digit is invalid' do
                let(:document) { '123.456.700-89' }

                it 'adds the custom message error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid }])
                end
              end

              context 'and its verification digit is valid' do
                let(:document) { '123.456.700-88' }

                it 'adds no error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors).to be_empty
                end
              end
            end

            context 'and it has the formatted format of the other declared kind' do
              context 'but its verification digit is invalid' do
                context 'and its digits alone are not valid for the first kind' do
                  let(:document) { '32.648.824/0001-64' }

                  it 'adds the custom message error' do
                    document_validator.validate_each(record, :document, document)

                    expect(record.errors.details).to eq(document: [{ error: :invalid }])
                  end
                end

                context 'but its digits alone are valid for the first kind' do
                  let(:document) { 'AB.C12.345/6700-88' }

                  it 'adds the custom message error' do
                    document_validator.validate_each(record, :document, document)

                    expect(record.errors.details).to eq(document: [{ error: :invalid }])
                  end
                end
              end

              context 'and its verification digit is valid' do
                let(:document) { '32.648.824/0001-69' }

                it 'adds no error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors).to be_empty
                end
              end
            end
          end
        end
      end

      context 'and the formatted option is a truthy value other than true' do
        context 'and no custom message is given' do
          subject(:document_validator) { validator_class.new(attributes: [:document], formatted: 'no') }

          context 'but the document is nil' do
            let(:document) { nil }

            it 'adds an invalid format error' do
              document_validator.validate_each(record, :document, document)

              expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
            end
          end

          context 'and the document is informed' do
            context 'but it has the format of none of the declared kinds' do
              context 'and it has the format of no kind' do
                let(:document) { '123456' }

                it 'adds an invalid format error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
                end
              end

              context 'but it has the raw format of the first declared kind' do
                let(:document) { '12345670088' }

                it 'adds an invalid format error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
                end
              end

              context 'but it has the raw format of the other declared kind' do
                let(:document) { '32648824000169' }

                it 'adds an invalid format error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
                end
              end
            end

            context 'and it has the formatted format of the first declared kind' do
              context 'but its verification digit is invalid' do
                let(:document) { '123.456.700-89' }

                it 'adds an invalid verification digit error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_verification_digit }])
                end
              end

              context 'and its verification digit is valid' do
                let(:document) { '123.456.700-88' }

                it 'adds no error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors).to be_empty
                end
              end
            end

            context 'and it has the formatted format of the other declared kind' do
              context 'but its verification digit is invalid' do
                context 'and its digits alone are not valid for the first kind' do
                  let(:document) { '32.648.824/0001-64' }

                  it 'adds an invalid verification digit error' do
                    document_validator.validate_each(record, :document, document)

                    expect(record.errors.details).to eq(document: [{ error: :invalid_verification_digit }])
                  end
                end

                context 'but its digits alone are valid for the first kind' do
                  let(:document) { 'AB.C12.345/6700-88' }

                  it 'adds an invalid verification digit error' do
                    document_validator.validate_each(record, :document, document)

                    expect(record.errors.details).to eq(document: [{ error: :invalid_verification_digit }])
                  end
                end
              end

              context 'and its verification digit is valid' do
                let(:document) { '32.648.824/0001-69' }

                it 'adds no error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors).to be_empty
                end
              end
            end
          end
        end

        context 'and the message option is nil' do
          subject(:document_validator) { validator_class.new(attributes: [:document], formatted: 'no', message: nil) }

          context 'but the document is nil' do
            let(:document) { nil }

            it 'adds an invalid format error' do
              document_validator.validate_each(record, :document, document)

              expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
            end
          end

          context 'and the document is informed' do
            context 'but it has the format of none of the declared kinds' do
              context 'and it has the format of no kind' do
                let(:document) { '123456' }

                it 'adds an invalid format error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
                end
              end

              context 'but it has the raw format of the first declared kind' do
                let(:document) { '12345670088' }

                it 'adds an invalid format error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
                end
              end

              context 'but it has the raw format of the other declared kind' do
                let(:document) { '32648824000169' }

                it 'adds an invalid format error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
                end
              end
            end

            context 'and it has the formatted format of the first declared kind' do
              context 'but its verification digit is invalid' do
                let(:document) { '123.456.700-89' }

                it 'adds an invalid verification digit error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_verification_digit }])
                end
              end

              context 'and its verification digit is valid' do
                let(:document) { '123.456.700-88' }

                it 'adds no error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors).to be_empty
                end
              end
            end

            context 'and it has the formatted format of the other declared kind' do
              context 'but its verification digit is invalid' do
                context 'and its digits alone are not valid for the first kind' do
                  let(:document) { '32.648.824/0001-64' }

                  it 'adds an invalid verification digit error' do
                    document_validator.validate_each(record, :document, document)

                    expect(record.errors.details).to eq(document: [{ error: :invalid_verification_digit }])
                  end
                end

                context 'but its digits alone are valid for the first kind' do
                  let(:document) { 'AB.C12.345/6700-88' }

                  it 'adds an invalid verification digit error' do
                    document_validator.validate_each(record, :document, document)

                    expect(record.errors.details).to eq(document: [{ error: :invalid_verification_digit }])
                  end
                end
              end

              context 'and its verification digit is valid' do
                let(:document) { '32.648.824/0001-69' }

                it 'adds no error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors).to be_empty
                end
              end
            end
          end
        end

        context 'and the message option is false' do
          subject(:document_validator) { validator_class.new(attributes: [:document], formatted: 'no', message: false) }

          context 'but the document is nil' do
            let(:document) { nil }

            it 'adds an invalid format error' do
              document_validator.validate_each(record, :document, document)

              expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
            end
          end

          context 'and the document is informed' do
            context 'but it has the format of none of the declared kinds' do
              context 'and it has the format of no kind' do
                let(:document) { '123456' }

                it 'adds an invalid format error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
                end
              end

              context 'but it has the raw format of the first declared kind' do
                let(:document) { '12345670088' }

                it 'adds an invalid format error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
                end
              end

              context 'but it has the raw format of the other declared kind' do
                let(:document) { '32648824000169' }

                it 'adds an invalid format error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_format }])
                end
              end
            end

            context 'and it has the formatted format of the first declared kind' do
              context 'but its verification digit is invalid' do
                let(:document) { '123.456.700-89' }

                it 'adds an invalid verification digit error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid_verification_digit }])
                end
              end

              context 'and its verification digit is valid' do
                let(:document) { '123.456.700-88' }

                it 'adds no error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors).to be_empty
                end
              end
            end

            context 'and it has the formatted format of the other declared kind' do
              context 'but its verification digit is invalid' do
                context 'and its digits alone are not valid for the first kind' do
                  let(:document) { '32.648.824/0001-64' }

                  it 'adds an invalid verification digit error' do
                    document_validator.validate_each(record, :document, document)

                    expect(record.errors.details).to eq(document: [{ error: :invalid_verification_digit }])
                  end
                end

                context 'but its digits alone are valid for the first kind' do
                  let(:document) { 'AB.C12.345/6700-88' }

                  it 'adds an invalid verification digit error' do
                    document_validator.validate_each(record, :document, document)

                    expect(record.errors.details).to eq(document: [{ error: :invalid_verification_digit }])
                  end
                end
              end

              context 'and its verification digit is valid' do
                let(:document) { '32.648.824/0001-69' }

                it 'adds no error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors).to be_empty
                end
              end
            end
          end
        end

        context 'and a custom message is given' do
          subject(:document_validator) do
            validator_class.new(attributes: [:document], formatted: 'no', message: :invalid)
          end

          context 'but the document is nil' do
            let(:document) { nil }

            it 'adds the custom message error' do
              document_validator.validate_each(record, :document, document)

              expect(record.errors.details).to eq(document: [{ error: :invalid }])
            end
          end

          context 'and the document is informed' do
            context 'but it has the format of none of the declared kinds' do
              context 'and it has the format of no kind' do
                let(:document) { '123456' }

                it 'adds the custom message error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid }])
                end
              end

              context 'but it has the raw format of the first declared kind' do
                let(:document) { '12345670088' }

                it 'adds the custom message error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid }])
                end
              end

              context 'but it has the raw format of the other declared kind' do
                let(:document) { '32648824000169' }

                it 'adds the custom message error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid }])
                end
              end
            end

            context 'and it has the formatted format of the first declared kind' do
              context 'but its verification digit is invalid' do
                let(:document) { '123.456.700-89' }

                it 'adds the custom message error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors.details).to eq(document: [{ error: :invalid }])
                end
              end

              context 'and its verification digit is valid' do
                let(:document) { '123.456.700-88' }

                it 'adds no error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors).to be_empty
                end
              end
            end

            context 'and it has the formatted format of the other declared kind' do
              context 'but its verification digit is invalid' do
                context 'and its digits alone are not valid for the first kind' do
                  let(:document) { '32.648.824/0001-64' }

                  it 'adds the custom message error' do
                    document_validator.validate_each(record, :document, document)

                    expect(record.errors.details).to eq(document: [{ error: :invalid }])
                  end
                end

                context 'but its digits alone are valid for the first kind' do
                  let(:document) { 'AB.C12.345/6700-88' }

                  it 'adds the custom message error' do
                    document_validator.validate_each(record, :document, document)

                    expect(record.errors.details).to eq(document: [{ error: :invalid }])
                  end
                end
              end

              context 'and its verification digit is valid' do
                let(:document) { '32.648.824/0001-69' }

                it 'adds no error' do
                  document_validator.validate_each(record, :document, document)

                  expect(record.errors).to be_empty
                end
              end
            end
          end
        end
      end
    end
  end
end
