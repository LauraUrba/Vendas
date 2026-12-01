require "test_helper"

class LineItemsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @produto = produtos(:one)
  end

  test "rejects letters and symbols when adding a product" do
    ["e", "~", "^", "abc"].each do |valor|
      assert_no_difference("LineItem.count") do
        post line_items_url, params: { produto_id: @produto.id, quantidade: valor }
      end

      assert_redirected_to catalogo_produto_url(@produto)
      assert_equal "Quantidade inválida.", flash[:alert]
    end
  end

  test "rejects letters and symbols when updating quantity without removing the item" do
    post line_items_url, params: { produto_id: @produto.id, quantidade: "2" }
    item = LineItem.order(id: :desc).first

    patch line_item_url(item), params: { quantidade: "^" }

    assert_redirected_to carrinho_url
    assert_equal 2, item.reload.quantidade
    assert_equal "Quantidade inválida.", flash[:alert]
  end

  test "rejects zero when adding a product with a minimum-quantity error" do
    assert_no_difference("LineItem.count") do
      post line_items_url, params: { produto_id: @produto.id, quantidade: "0" }
    end

    assert_redirected_to catalogo_produto_url(@produto)
    assert_equal "A quantidade precisa ser maior que zero.", flash[:alert]
  end

  test "zero removes an item from the cart" do
    post line_items_url, params: { produto_id: @produto.id, quantidade: "2" }
    item = LineItem.order(id: :desc).first

    patch line_item_url(item), params: { quantidade: "0" }

    assert_redirected_to carrinho_url
    assert_not LineItem.exists?(item.id)
  end
end
