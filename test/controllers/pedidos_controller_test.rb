require "test_helper"

class PedidosControllerTest < ActionDispatch::IntegrationTest
  test "customer can access an order created in the same session" do
    produto = produtos(:one)
    post line_items_url, params: { produto_id: produto.id, quantidade: "1" }

    post pedidos_url, params: {
      pedido: {
        nome: "Harry Potter",
        cpf: "529.982.247-25",
        email: "harry@example.com",
        endereco: "Rua dos Alfeneiros, 4",
        forma_pagamento: "pix"
      }
    }

    pedido = Pedido.order(:id).last
    assert_redirected_to pedido_url(pedido)

    follow_redirect!
    assert_response :success
    assert_select "h1", "Pedido ##{pedido.id}"
  end

  test "customer cannot view or update another session's order" do
    pedido = Pedido.create!(
      nome: "Hermione Granger",
      cpf: "529.982.247-25",
      email: "hermione@example.com",
      endereco: "Rua dos Alfeneiros, 5",
      forma_pagamento: "pix",
      status: "criado",
      total: 25.0
    )

    get pedido_url(pedido)
    assert_response :not_found

    patch pedido_url(pedido), params: { acao: "cancelar" }
    assert_response :not_found
    assert_equal "criado", pedido.reload.status
  end
end
