# frozen_string_literal: true

class TransactionValidator
  REJECTION_RULES = [
    :amount_above_threshold?,
    :user_had_chargeback?
  ].freeze

  THRESHOLD = 5000
  THRESHOLD_PERIOD = 1.day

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

  def amount_above_threshold?
    amount_spent_in_the_day = Transaction.by_user_id(@transaction.user_id)
                                         .where('transaction_date > ?', THRESHOLD_PERIOD.ago)
                                         .sum(:transaction_amount)

    @transaction.transaction_amount + amount_spent_in_the_day >= THRESHOLD
  end

  def user_had_chargeback?
    Transaction.exists?(user_id: @transaction.user_id, has_cbk: true)
  end
end