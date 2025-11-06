defmodule MessagingServiceWeb.Router do
  use MessagingServiceWeb, :router

  pipeline :api do
    plug :accepts, ["json"]
  end

  scope "/api", MessagingServiceWeb do
    pipe_through :api

    # Message sending endpoints
    post "/messages/sms", MessageController, :send_sms
    post "/messages/email", MessageController, :send_email

    # Webhook endpoints for receiving messages
    post "/webhooks/sms", WebhookController, :receive_sms
    post "/webhooks/email", WebhookController, :receive_email

    # Conversation management
    get "/conversations", ConversationController, :index
    get "/conversations/:id/messages", ConversationController, :show_messages
  end

  # Enable LiveDashboard in development
  if Application.compile_env(:messaging_service, :dev_routes) do
    # If you want to use the LiveDashboard in production, you should put
    # it behind authentication and allow only admins to access it.
    # If your application does not have an admins-only section yet,
    # you can use Plug.BasicAuth to set up some basic authentication
    # as long as you are also using SSL (which you should anyway).
    import Phoenix.LiveDashboard.Router

    scope "/dev" do
      pipe_through [:fetch_session, :protect_from_forgery]

      live_dashboard "/dashboard", metrics: MessagingServiceWeb.Telemetry
    end
  end
end
