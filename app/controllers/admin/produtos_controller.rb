class Admin::ProdutosController < Admin::BaseController
  before_action :authenticate_admin_user!
  before_action :set_produto, only: %i[show edit update desabilitar reabilitar]

  def index
    @produtos = Produto.with_attached_imagens.order(:nome)
  end

  def show
  end

  def new
    @produto = Produto.new
  end

  def edit
  end

  def create
    @produto = Produto.new(produto_params)

    if @produto.save
      redirect_to admin_produto_path(@produto), notice: "Produto criado com sucesso."
    else
      render :new, status: :unprocessable_content
    end
  end

  def update
    if @produto.update(produto_params)
      redirect_to admin_produto_path(@produto), notice: "Produto atualizado com sucesso.", status: :see_other
    else
      render :edit, status: :unprocessable_content
    end
  end

  def desabilitar
    @produto.update!(ativo: false)
    redirect_to admin_produto_path(@produto), notice: "Produto desabilitado."
  end

  def reabilitar
    @produto.update!(ativo: true)
    redirect_to admin_produto_path(@produto), notice: "Produto reabilitado."
  end

  private

  def set_produto
    @produto = Produto.find(params.expect(:id))
  end

  def produto_params
    params.expect(produto: [:nome, :descricao, :preco, imagens: []])
  end
end
