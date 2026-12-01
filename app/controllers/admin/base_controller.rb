class Admin::BaseController < ApplicationController
    before_action :authenticate_admin_user!
    helper_method :pedidos_novos_count

    private

    def pedidos_novos_count
        @pedidos_novos_count ||= Pedido.where(status: "criado").count
    end
end