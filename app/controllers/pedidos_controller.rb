class PedidosController < ApplicationController
    before_action :exigir_carrinho, only: [:new, :create]
    before_action :carregar_pedido_da_sessao, only: [:show, :update]

    def new
        @car = current_car
        @pedido = Pedido.new
    end

    def create
        @car = current_car
        @pedido = Pedido.new(pedido_params)
        @pedido.total = @car.total
        @pedido.status = "criado" # Garante que o pedido nasce com o status correto

        if @pedido.save
        @car.line_items.update_all(pedido_id: @pedido.id)
        session.delete(:car_id)
        session[:pedidos_autorizados] = (Array(session[:pedidos_autorizados]) + [@pedido.id]).uniq.last(20)
        redirect_to @pedido, status: :see_other, notice: "Pedido criado com sucesso!"
        else
        render :new, status: :unprocessable_entity
        end
    end

    def show
    end

    def update
        # Verifica qual botão o cliente clicou
        case params[:acao]
        when "finalizar"
        @pedido.finalizar!
        redirect_to pedido_path(@pedido), notice: "Compra finalizada com sucesso!", status: :see_other
        when "cancelar"
        @pedido.cancelar!
        redirect_to pedido_path(@pedido), notice: "Pedido cancelado.", status: :see_other
        else
        redirect_to pedido_path(@pedido), alert: "Ação inválida.", status: :see_other
        end
    end

    private

    def carregar_pedido_da_sessao
        @pedido = Pedido.where(id: Array(session[:pedidos_autorizados])).find(params[:id])
    end

    def exigir_carrinho
        redirect_to carrinho_path if current_car.line_items.empty?
    end

    def pedido_params
        params.expect(pedido: [:nome, :cpf, :email, :endereco, :forma_pagamento])
    end
end