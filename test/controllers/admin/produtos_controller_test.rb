require "test_helper"

class Admin::ProdutosControllerTest < ActionDispatch::IntegrationTest
  setup do
    @produto = produtos(:one)
    admin = AdminUser.create!(
      username: "admin-produtos-test",
      email: "admin-produtos-test@example.com",
      password: "valid-password-123"
    )
    post admin_user_session_url, params: {
      admin_user: { email: admin.email, password: "valid-password-123" }
    }
  end

  test "shows the admin product list and form pages" do
    get admin_produtos_url
    assert_response :success

    get new_admin_produto_url
    assert_response :success

    get edit_admin_produto_url(@produto)
    assert_response :success

    get admin_produto_url(@produto)
    assert_response :success
  end

  test "creates a product in the admin area" do
    assert_difference("Produto.count") do
      post admin_produtos_url, params: {
        produto: produto_params(nome: "Produto administrativo").merge(imagens: imagens_teste)
      }
    end

    assert_redirected_to admin_produto_url(Produto.order(:created_at).last)
  end

  test "creates a product with more than three photos" do
    assert_difference("Produto.count") do
      post admin_produtos_url, params: {
        produto: produto_params(nome: "Produto com quatro fotos").merge(imagens: imagens_teste(4))
      }
    end

    produto = Produto.find_by!(nome: "Produto com quatro fotos")
    assert_equal 4, produto.imagens.attachments.count
  end

  test "rejects a product with an existing name and shows a clear error" do
    assert_no_difference("Produto.count") do
      post admin_produtos_url, params: {
        produto: produto_params(nome: "  #{@produto.nome.upcase}  ").merge(imagens: imagens_teste)
      }
    end

    assert_response :unprocessable_content
    assert_match "Nome já está cadastrado", response.body
  end

  test "updates a product in the admin area" do
    patch admin_produto_url(@produto), params: {
      produto: produto_params(nome: "Produto atualizado").merge(imagens: imagens_teste)
    }

    assert_redirected_to admin_produto_url(@produto)
    assert_equal "Produto atualizado", @produto.reload.nome
  end

  test "disables and re-enables a product without deleting it" do
    @produto.imagens.attach(imagens_teste)

    patch desabilitar_admin_produto_url(@produto)
    assert_redirected_to admin_produto_url(@produto)
    assert_not @produto.reload.ativo?

    patch reabilitar_admin_produto_url(@produto)
    assert_redirected_to admin_produto_url(@produto)
    assert @produto.reload.ativo?
    assert Produto.exists?(@produto.id)
  end

  private

  def produto_params(nome: @produto.nome)
    { descricao: @produto.descricao, nome: nome, preco: @produto.preco }
  end

  def imagens_teste(quantidade = 3)
    quantidade.times.map do |indice|
      Rack::Test::UploadedFile.new(Rails.root.join("public/icon.png"), "image/png", original_filename: "produto-#{indice}.png")
    end
  end
end
