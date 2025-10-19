require 'rails_helper'

RSpec.describe TransactionValidator, type: :service do
  let(:user_id) { 1 }
  let(:base_attrs) do
    {
      transaction_id: 12345,
      merchant_id: 1,
      user_id: user_id,
      card_number: '411111******1111',
      transaction_date: Time.now,
      transaction_amount: 100,
      device_id: 1
    }
  end
  let(:transaction) { Transaction.new(base_attrs) }
  let(:validator) { TransactionValidator.new(transaction) }

  describe '#should_approve?' do
    it 'approves a valid transaction' do
      expect(validator.should_approve?).to eq(true)
    end

    context 'user had chargeback before' do
      before do
        Transaction.create!(base_attrs.merge(has_cbk: true))
      end

      it 'returns false' do
        expect(validator.should_approve?).to eq(false)
      end
    end

    context 'when transaction is above threshold' do
      let(:transaction) { Transaction.new(base_attrs.merge(transaction_amount: 5000)) }

      it 'returns false' do
        expect(validator.should_approve?).to eq(false)
      end
    end
  end
end
