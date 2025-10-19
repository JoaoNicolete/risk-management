require 'rails_helper'

RSpec.describe TransactionsController, type: :controller do
  describe 'POST #create' do
    let(:valid_attributes) do
      {
        transaction_id: 12345,
        merchant_id: 1,
        user_id: 1,
        card_number: '411111******1111',
        transaction_date: Time.now,
        transaction_amount: 100,
        device_id: 1
      }
    end

    it 'approves a valid transaction' do
      post :create, params: valid_attributes
      expect(response).to have_http_status(:success)
      json = JSON.parse(response.body)
      expect(json['recommendation']).to eq('approve')
      expect(json['transaction_id']).to eq(valid_attributes[:transaction_id])
    end

    it 'rejects if user had chargeback before' do
      Transaction.create!(valid_attributes.merge(has_cbk: true))
      post :create, params: valid_attributes.merge(transaction_id: 12346)
      json = JSON.parse(response.body)
      expect(json['recommendation']).to eq('reject')
    end

    it 'rejects if too many transactions in a row' do
      3.times do |i|
        Transaction.create!(valid_attributes.merge(transaction_id: 12350 + i, transaction_date: Time.now))
      end
      post :create, params: valid_attributes.merge(transaction_id: 12360)
      json = JSON.parse(response.body)
      expect(json['recommendation']).to eq('reject')
    end

    it 'rejects if transaction amount is above threshold' do
      post :create, params: valid_attributes.merge(transaction_amount: 2000)
      json = JSON.parse(response.body)
      expect(json['recommendation']).to eq('reject')
    end
  end
end
