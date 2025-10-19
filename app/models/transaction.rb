# == Schema Information
#
# Table name: transactions
#
#  id                 :bigint           not null, primary key
#  transaction_id     :integer
#  merchant_id        :integer
#  user_id            :integer
#  card_number        :string
#  transaction_date   :datetime
#  transaction_amount :integer
#  device_id          :integer
#  has_cbk            :boolean
#  created_at         :datetime         not null
#  updated_at         :datetime         not null
#
# Indexes
#
#  index_transactions_on_user_id_and_has_cbk           (user_id,has_cbk)
#  index_transactions_on_user_id_and_transaction_date  (user_id,transaction_date)
#
class Transaction < ApplicationRecord
  validates :transaction_id, :merchant_id, :user_id, :card_number, :transaction_date, :transaction_amount, presence: true

  scope :by_user_id, ->(user_id) {
    where(user_id:)
  }
end
