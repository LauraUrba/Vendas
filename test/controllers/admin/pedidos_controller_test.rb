require "test_helper"

class Admin::PedidosControllerTest < ActionDispatch::IntegrationTest
  setup do
    admin = AdminUser.create!(
      username: "admin-pedidos-test",
      email: "admin-pedidos-test@example.com",
      password: "valid-password-123"
    )
    post admin_user_session_url, params: {
      admin_user: { email: admin.email, password: "valid-password-123" }
    }

    @pedido = Pedido.create!(
      nome: "Harry Potter",
      cpf: "529.982.247-25",
      email: "harry@example.com",
      endereco: "Rua dos Alfeneiros, 4",
      forma_pagamento: "pix",
      status: "criado",
      total: 25.0
    )
  end

  test "index lists orders" do
    get admin_pedidos_url

    assert_response :success
    assert_select "h1", "Pedidos"
    assert_select "td", /Harry Potter/
  end

  test "show displays order details and links to the label" do
    get admin_pedido_url(@pedido)

    assert_response :success
    assert_select "h1", "Pedido ##{@pedido.id}"
    assert_select "dd", "Rua dos Alfeneiros, 4"
    assert_select "a[href='#{etiquetas_admin_pedido_path(@pedido)}']", "Imprimir etiqueta"
  end

  test "label renders the address and print action" do
    get etiquetas_admin_pedido_url(@pedido)

    assert_response :success
    assert_select "strong", "Pedido ##{@pedido.id}"
    assert_select "p", /Rua dos Alfeneiros, 4/
    assert_select "[data-imprimir]", "Imprimir etiqueta"
  end
end
