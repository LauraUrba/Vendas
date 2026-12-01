class Admin::PedidosController < Admin::BaseController
    before_action :set_pedido, only: %i[show update etiquetas]

    def index
        @pedidos = Pedido.order(created_at: :desc)
        @pedidos = @pedidos.where(id: params[:numero]) if params[:numero].present?

        if params[:nome].present?
        @pedidos = @pedidos.where("nome ILIKE ?", "%#{Pedido.sanitize_sql_like(params[:nome])}%")
        end

        if (data = parse_data(params[:data]))
        @pedidos = @pedidos.where(created_at: data.in_time_zone.all_day)
        end

        @novos = Pedido.where(status: "criado").order(created_at: :desc)
    end

    def show
        @itens = @pedido.line_items.includes(:produto)
        @logs = @pedido.pedido_logs.includes(:admin_user).order(created_at: :desc)
    end

    def update
        novo_status = params[:status].to_s

        if Pedido::STATUS.include?(novo_status)
        @pedido.mudar_status!(novo_status, admin: current_admin_user)
        redirect_to admin_pedido_path(@pedido), notice: "Status atualizado.", status: :see_other
        else
        redirect_to admin_pedido_path(@pedido), alert: "Status inválido.", status: :see_other
        end
    end

    def etiquetas
        render layout: false
    end

    private

    def set_pedido
        @pedido = Pedido.find(params[:id])
    end

    def parse_data(valor)
        Date.iso8601(valor) if valor.present?
    rescue Date::Error
        nil
    end
end