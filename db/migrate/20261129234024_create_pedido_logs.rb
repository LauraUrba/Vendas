class CreatePedidoLogs < ActiveRecord::Migration[8.1]
  def change
    create_table :pedido_logs do |t|
      t.references :pedido, null: false, foreign_key: true
      t.string :status_anterior
      t.string :status_novo
      t.references :admin_user, foreign_key: true

      t.timestamps
    end
  end
end
