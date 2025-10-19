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
      recommendation: recommendation
    }
  end

  private

  def transaction_params
    params.permit(:transaction_id, :merchant_id, :user_id, :card_number, :transaction_date, :transaction_amount,
                  :device_id)
  end

  def recommend_transaction(transaction)
    # Rule 1: Reject if user is trying too many transactions in a row (e.g., >3 in last 1 minute)
    recent_count = Transaction.where(user_id: transaction.user_id)
                              .where('transaction_date > ?', 1.minute.ago)
                              .count
    return 'reject' if recent_count >= 3

    # Rule 2: Reject if transaction amount is above a threshold in a period (e.g., > 1000 in last 1 hour)
    threshold = 1000
    period = 1.hour.ago
    recent_high = Transaction.where(user_id: transaction.user_id)
                             .where('transaction_date > ?', period)
                             .exists?(['transaction_amount > ?', threshold])
    return 'reject' if transaction.transaction_amount > threshold || recent_high

    # Rule 3: Reject if user had a chargeback before
    had_cbk = Transaction.exists?(user_id: transaction.user_id, has_cbk: true)
    return 'reject' if had_cbk

    'approve'
  end
end
