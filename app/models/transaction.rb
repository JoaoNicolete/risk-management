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
class Transaction < ApplicationRecord
end
