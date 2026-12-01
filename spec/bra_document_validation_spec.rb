# frozen_string_literal: true

RSpec.describe BraDocumentValidation do
  describe '::VERSION' do
    it 'is a semantic version' do
      expect(described_class::VERSION).to match(/\A\d+\.\d+\.\d+\z/)
    end
  end
end
