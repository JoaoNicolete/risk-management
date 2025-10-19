# frozen_string_literal: true

class TransactionsController < ApplicationController
  skip_before_action :verify_authenticity_token

  # POST /transactions
  def create
    transaction = Transaction.new(transaction_params)
    recommendation = recommend_transaction(transaction)
    transaction.save if recommendation == 'approve'
    render json: {
      transaction_id: transaction.transaction_id,
      recommendation:
    }
  end

  private

  def transaction_params
    params.permit(:transaction_id, :merchant_id, :user_id, :card_number, :transaction_date, :transaction_amount,
                  :device_id)
  end

  def recommend_transaction(transaction)
    validator = TransactionValidator.new(transaction)
    validator.should_approve? ? 'approve' : 'reject'
  end
end
