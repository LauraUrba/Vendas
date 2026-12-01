require "test_helper"

class ProdutosControllerTest < ActionDispatch::IntegrationTest
  test "public search returns active products as JSON" do
    produto_ativo = produtos(:one)
    produto_ativo.update_columns(nome: "Varinha ativa", ativo: true)

    produto_inativo = produtos(:two)
    produto_inativo.update_columns(nome: "Varinha desabilitada", ativo: false)

    get buscar_produtos_url(format: :json), params: { q: "Varinha" }

    assert_response :success
    resposta = JSON.parse(response.body)
    assert_equal ["Varinha ativa"], resposta.map { |item| item.fetch("nome") }
  end
end
