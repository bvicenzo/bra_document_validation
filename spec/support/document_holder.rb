# frozen_string_literal: true

# A minimal ActiveModel record for the validators to write their errors to.
class DocumentHolder
  include ActiveModel::Validations

  attr_accessor :document
end
