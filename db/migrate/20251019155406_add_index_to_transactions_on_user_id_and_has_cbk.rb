class AddIndexToTransactionsOnUserIdAndHasCbk < ActiveRecord::Migration[7.2]
  def change
    add_index :transactions, [:user_id, :has_cbk]
  end
end
