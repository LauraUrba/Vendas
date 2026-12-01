class AddAtivoToProdutos < ActiveRecord::Migration[8.1]
  def change
    add_column :produtos, :ativo, :boolean, default: true, null: false
  end
end
