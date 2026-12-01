class Produto < ApplicationRecord
    has_many_attached :imagens
    has_many :line_items, dependent: :destroy

    scope :ativos, -> { where(ativo: true) }

    before_validation :normalizar_nome

    validates :nome, :descricao, presence: true
    validates :nome, uniqueness: { case_sensitive: false, message: "já está cadastrado" }
    validates :preco, presence: true,
                    numericality: { greater_than_or_equal_to: 0 }
    validates :ativo, inclusion: { in: [true, false] }
    validate :somente_imagens
    validate :quantidade_de_fotos

    private

    def normalizar_nome
        self.nome = nome.strip if nome.present?
    end

    def somente_imagens
        imagens.each do |imagem|
        unless imagem.content_type.to_s.start_with?("image/")
            errors.add(:imagens, "devem ser arquivos de imagem")
        end
        end
    end

    def quantidade_de_fotos
        errors.add(:imagens, "devem conter pelo menos 3 fotos") unless imagens.attachments.size >= 3
    end
end