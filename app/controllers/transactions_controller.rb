# frozen_string_literal: true

class TransactionsController < ApplicationController
  rate_limit to: 5, within: 1.minute,
    by: -> { params[:user_id] },
    with: -> { rate_limit_exceeded },
    only: :create

  skip_before_action :verify_authenticity_token

  def create
    transaction = Transaction.new(transaction_params)
    recommendation = recommend_transaction(transaction)
    transaction.save! if recommendation == 'approve'
    render json: {
      transaction_id: transaction.transaction_id,
      recommendation:
    }
  rescue => e
    Rails.logger.error("Transaction error: #{e.class} - #{e.message}\n#{e.backtrace.join("\n")}")
    render json: {
      error: e.message
    }, status: :internal_server_error
  end

  private

  def rate_limit_exceeded
    render json: {
      transaction_id: params[:transaction_id].to_i,
      recommendation: 'reject'
    }
  end

  def transaction_params
    params.permit(:transaction_id, :merchant_id, :user_id, :card_number, :transaction_date, :transaction_amount,
                  :device_id)
  end

  def recommend_transaction(transaction)
    validator = TransactionValidator.new(transaction)
    validator.should_approve? ? 'approve' : 'reject'
  end
end
