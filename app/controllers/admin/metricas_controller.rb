class Admin::MetricasController < Admin::BaseController
    def index
        @ano = params[:ano].presence&.to_i || Date.current.year
        @ano = Date.current.year unless (2000..2100).cover?(@ano)

        @mes = params[:mes].presence&.to_i || Date.current.month
        @mes = Date.current.month unless (1..12).cover?(@mes)

        @mensal = calcular(Time.zone.local(@ano, @mes, 1).all_month)
        @anual = calcular(Time.zone.local(@ano, 1, 1).all_year)
    end

    private

    def calcular(periodo)
        pedidos = Pedido.where.not(status: "cancelado").where(created_at: periodo)
        quantidade = pedidos.count
        faturamento = pedidos.sum(:total)

        {
        pedidos: quantidade,
        itens: LineItem.where(pedido_id: pedidos.select(:id)).sum(:quantidade),
        faturamento: faturamento,
        ticket_medio: quantidade.zero? ? 0 : faturamento / quantidade
        }
    end
end