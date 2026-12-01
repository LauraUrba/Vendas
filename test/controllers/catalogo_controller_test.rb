require "test_helper"

class CatalogoControllerTest < ActionDispatch::IntegrationTest
  test "should get index" do
    get catalogo_url
    assert_response :success
  end

  test "layout exposes a keyboard skip link and main landmark" do
    get catalogo_url

    assert_response :success
    assert_select "html[lang='pt-BR']"
    assert_select "a.skip-link[href='#main-content']", "Pular para o conteúdo principal"
    assert_select "main#main-content[tabindex='-1']"
  end

  test "searches by product name" do
    produto = Produto.new(nome: "Varinha Teste", descricao: "Produto mágico", preco: 10)
    produto.save!(validate: false)
    (1..3).each do |numero|
      produto.imagens.attach(
        io: StringIO.new("imagem"),
        filename: "imagem-#{numero}.jpg",
        content_type: "image/jpeg"
      )
    end

    get catalogo_url, params: { busca: "Varinha" }

    assert_response :success
    assert_select ".produto", minimum: 1
  end

  test "does not list disabled products" do
    produto = produtos(:one)
    produto.update_columns(nome: "Produto oculto", ativo: false)

    get catalogo_url

    assert_response :success
    assert_no_match "Produto oculto", response.body
  end
end
