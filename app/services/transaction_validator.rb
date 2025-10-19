# frozen_string_literal: true

class TransactionValidator
  REJECTION_RULES = [
    :too_many_recent_transactions?,
    :amount_above_threshold?,
    :user_had_chargeback?
  ].freeze

  def initialize(transaction)
    @transaction = transaction
  end

  def should_approve?
    REJECTION_RULES.each do |rule|
      return false if send(rule)
    end

    true
  end

  private

  def too_many_recent_transactions?
    recent_count = Transaction.where(user_id: @transaction.user_id)
                              .where('transaction_date > ?', 1.minute.ago)
                              .count
    recent_count >= 3
  end

  def amount_above_threshold?
    threshold = 1000
    period = 1.hour.ago
    recent_high = Transaction.where(user_id: @transaction.user_id)
                             .where('transaction_date > ?', period)
                             .exists?(['transaction_amount > ?', threshold])
    @transaction.transaction_amount > threshold || recent_high
  end

  def user_had_chargeback?
    Transaction.exists?(user_id: @transaction.user_id, has_cbk: true)
  end
end