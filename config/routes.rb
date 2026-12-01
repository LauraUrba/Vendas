Rails.application.routes.draw do
  # Avisa o Devise para usar o seu controller customizado
  devise_for :admin_users, 
            path: "admin", 
            path_names: { sign_in: "login", sign_out: "logout", sign_up: "cadastro" },
            controllers: { sessions: "admin/sessions" }

  get "admin", to: redirect("/admin/produtos")
  get "admin/sign_up", to: redirect("/admin/cadastro")

  namespace :admin do
    resources :produtos, except: [:destroy] do
      member do
        patch :desabilitar
        patch :reabilitar
      end
    end

    resources :pedidos, only: [:index, :show, :update] do
      member { get :etiquetas }
    end

    get "metricas", to: "metricas#index"
  end

  resources :produtos, only: [] do
    collection { get :buscar }
  end

  get "catalogo", to: "catalogo#index", as: :catalogo
  get "catalogo/:id", to: "catalogo#show", as: :catalogo_produto

  get "carrinho", to: "cars#show", as: :carrinho
  resources :line_items, path: "carrinho/itens", only: [:create, :update, :destroy]

  get "up" => "rails/health#show", as: :rails_health_check

  resources :pedidos, only: [:new, :create, :show, :update]

  root "catalogo#index"
end
