class Pedido < ApplicationRecord
    FORMAS_PAGAMENTO = {
        "credito" => "Cartão de crédito",
        "debito"  => "Cartão de débito",
        "pix"     => "Pix"
    }.freeze

    # ADICIONEI "finalizado" NA LISTA DE STATUS
    STATUS = %w[criado finalizado em_separacao enviado cancelado].freeze
    
    STATUS_ROTULOS = {
        "criado"       => "Aguardando finalização",
        "finalizado"   => "Novo (finalizado)",
        "em_separacao" => "Em separação",
        "enviado"      => "Enviado",
        "cancelado"    => "Cancelado"
    }.freeze
    
    STATUS_VENDIDOS = %w[finalizado em_separacao enviado].freeze

    has_many :line_items
    has_many :pedido_logs, dependent: :destroy

    before_validation :limpar_cpf

    validates :nome, :email, :endereco, presence: true
    validates :cpf, presence: true, cpf: true
    validates :forma_pagamento, inclusion: { in: FORMAS_PAGAMENTO.keys }
    validates :status, inclusion: { in: STATUS }

    # --- MÉTODOS PÚBLICOS ---

    def cancelado?
        status == "cancelado"
    end

    def pode_finalizar?
        status == "criado"
    end

    def pode_cancelar?
        !cancelado? && status != "enviado"
    end

    def status_rotulo
        STATUS_ROTULOS[status] || status.humanize
    end

    def finalizar!
        if pode_finalizar?
        mudar_status!("finalizado")
        end
    end

    def cancelar!
        if pode_cancelar?
        mudar_status!("cancelado")
        end
    end

    def mudar_status!(novo_status, admin: nil)
        return if novo_status == status
        return unless STATUS.include?(novo_status)

        transaction do
        pedido_logs.create!(status_anterior: status, status_novo: novo_status, admin_user: admin)
        update!(status: novo_status)
        end
    end

    private

    def limpar_cpf
        self.cpf = cpf.to_s.gsub(/\D/, "")
    end
end