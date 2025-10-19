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
    let(:parsed_response) { JSON.parse(response.body) }

    context 'when the transaction is valid' do
      it 'recommends to approve' do
        post :create, params: valid_attributes
        expect(response).to have_http_status(:success)
        expect(parsed_response['recommendation']).to eq('approve')
        expect(parsed_response['transaction_id']).to eq(valid_attributes[:transaction_id])
      end
    end

    context 'when user had a chargeback before' do
      before do
        Transaction.create!(valid_attributes.merge(has_cbk: true))
      end

      it 'recommends to reject' do
        post :create, params: valid_attributes.merge(transaction_id: 12346)
        expect(parsed_response['recommendation']).to eq('reject')
      end
    end

    context 'when user has done too many requests in a roll' do
      before do
        Rails.cache.clear
        5.times do |i|
          post :create, params: valid_attributes.merge(transaction_id: 12350 + i)
          expect(response).to have_http_status(:success)
        end
      end

      it 'recommends to reject' do
        post :create, params: valid_attributes.merge(transaction_id: 12360)
        expect(parsed_response['recommendation']).to eq('reject')
        expect(parsed_response['transaction_id']).to eq(12360)
      end
    end

    context 'when the transaction is above the threshold' do
      context 'when the user had exceeded the limit before' do
        before do
          Transaction.create!(valid_attributes.merge(transaction_amount: 5000))
        end

        it 'rejects if transaction amount is above threshold' do
          post :create, params: valid_attributes
          expect(parsed_response['recommendation']).to eq('reject')
        end
      end

      context 'when this transaction exceeds the limit per day' do
        before do
          Transaction.create!(valid_attributes.merge(transaction_amount: 3000))
        end

        it 'rejects if transaction amount is above threshold' do
          post :create, params: valid_attributes.merge(transaction_amount: 3000)
          expect(parsed_response['recommendation']).to eq('reject')
        end
      end
    end
  end
end
