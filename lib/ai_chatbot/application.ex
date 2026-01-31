defmodule AiChatbot.Application do
  # See https://hexdocs.pm/elixir/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      # Starts a worker by calling: AiChatbot.Worker.start_link(arg)
      # {AiChatbot.Worker, arg}
      AiChatbot.Session
    ]

    # See https://hexdocs.pm/elixir/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: AiChatbot.Supervisor]
    Supervisor.start_link(children, opts)
  end
end
