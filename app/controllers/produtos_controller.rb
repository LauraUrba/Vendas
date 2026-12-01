class ProdutosController < ApplicationController
  def buscar
    termo = params[:q].to_s.strip
    @produtos = Produto.ativos.with_attached_imagens

    if termo.present?
      busca = "%#{Produto.sanitize_sql_like(termo)}%"
      @produtos = @produtos.where("nome ILIKE ? OR descricao ILIKE ?", busca, busca)
    end

    respond_to do |format|
      format.json { render :index }
    end
  end
end
