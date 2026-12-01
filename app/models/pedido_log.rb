class PedidoLog < ApplicationRecord
  belongs_to :pedido
  belongs_to :admin_user, optional: true
end