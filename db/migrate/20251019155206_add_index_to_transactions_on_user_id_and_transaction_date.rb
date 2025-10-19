class AddIndexToTransactionsOnUserIdAndTransactionDate < ActiveRecord::Migration[7.2]
  def change
    add_index :transactions, [:user_id, :transaction_date]
  end
end
