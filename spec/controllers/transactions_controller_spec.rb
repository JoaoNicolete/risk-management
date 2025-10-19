require 'rails_helper'

RSpec.describe TransactionsController, type: :controller do
  describe 'POST #create' do
    let(:valid_attributes) do
      {
        transaction_id:,
        merchant_id: 1,
        user_id: 1,
        card_number: '411111******1111',
        transaction_date: Time.now,
        transaction_amount:,
        device_id: 1
      }
    end
    let(:transaction_amount) { 100 }
    let(:transaction_id) { 12345 }
    let(:parsed_response) { JSON.parse(response.body) }

    before do
      Rails.cache.clear
    end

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

        it 'recommends the reject' do
          post :create, params: valid_attributes
          expect(parsed_response['recommendation']).to eq('reject')
        end
      end

      context 'when this transaction exceeds the limit per day' do
        let(:transaction_amount) { 3000 }

        before do
          Transaction.create!(valid_attributes)
        end

        it 'recommends the reject' do
          post :create, params: valid_attributes
          expect(parsed_response['recommendation']).to eq('reject')
        end
      end
    end

    context 'when an unexpected error occurs' do
      let(:validator_double) { instance_double(TransactionValidator) }

      before do
        allow(TransactionValidator).to receive(:new).and_return(validator_double)
        allow(validator_double).to receive(:should_approve?).and_raise('Unexpected failure')
      end

      it 'returns error json and status 500' do
        post :create, params: valid_attributes
        expect(response).to have_http_status(:internal_server_error)
        expect(parsed_response['error']).to eq('Unexpected failure')
      end
    end

    context 'when a param is null' do
      let(:transaction_id) { nil }

      it 'returns error json and status 500' do
        post :create, params: valid_attributes
        expect(response).to have_http_status(:internal_server_error)
        expect(parsed_response['error']).to eq("Validation failed: Transaction can't be blank")
      end
    end
  end
end
