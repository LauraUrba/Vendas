require "test_helper"

class ProdutoTest < ActiveSupport::TestCase
  test "requires name description and non-negative price" do
    produto = Produto.new

    assert_not produto.valid?
    assert produto.errors[:nome].present?
    assert produto.errors[:descricao].present?
    assert produto.errors[:preco].present?
  end

  test "requires at least three photos" do
    produto = Produto.new(nome: "Varinha", descricao: "Descrição", preco: 10)
    anexar_fotos(produto, 2)

    assert_not produto.valid?
    assert_match "devem conter pelo menos 3 fotos", produto.errors[:imagens].join
  end

  test "accepts three or more photos" do
    produto = Produto.new(nome: "Varinha", descricao: "Descrição", preco: 10)
    anexar_fotos(produto, 4)

    assert produto.valid?
  end

  private

  def anexar_fotos(produto, quantidade)
    quantidade.times do |indice|
      produto.imagens.attach(
        io: StringIO.new("imagem"),
        filename: "foto-#{indice}.jpg",
        content_type: "image/jpeg"
      )
    end
  end
end
