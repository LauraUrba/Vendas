class LineItemsController < ApplicationController
    def create
        produto = Produto.find(params[:produto_id])
        qtd = quantidade_inteira(params.fetch(:quantidade, "1"))
        if qtd.nil?
            redirect_to catalogo_produto_path(produto), alert: "Quantidade inválida."
            return
        end
        unless qtd.positive?
            redirect_to catalogo_produto_path(produto), alert: "A quantidade precisa ser maior que zero."
            return
        end

        item = current_car.line_items.find_or_initialize_by(produto: produto)
        #O current_car cria ou recupera o carrinho pela sessão 
        
        item.quantidade = item.new_record? ? qtd : item.quantidade + qtd
        item.save!

        redirect_to carrinho_path, notice: "#{produto.nome} adicionado ao carrinho."
    end 

    def update 
        item = current_car.line_items.find(params[:id])
        quantidade = quantidade_inteira(params[:quantidade])

        if quantidade.nil?
            redirect_to carrinho_path, alert: "Quantidade inválida."
            return
        end

        if quantidade > 0
            item.update!(quantidade: quantidade)
            redirect_to carrinho_path, notice: "Quantidade atualizada.", status: :see_other
        else 
            item.destroy
            redirect_to carrinho_path, notice: "Item removido do carrinho.", status: :see_other
        end
    end

    def destroy 
        current_car.line_items.find(params[:id]).destroy
        redirect_to carrinho_path, notice: "Item removido do carrinho.", status: :see_other
    end

    private

    def quantidade_inteira(valor)
        texto = valor.to_s
        return unless texto.match?(/\A[0-9]+\z/)

        Integer(texto, 10)
    end
end
