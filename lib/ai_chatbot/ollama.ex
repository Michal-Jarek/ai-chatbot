defmodule AiChatbot.Ollama do
  defp client do
    Req.new(base_url: "http://localhost:11434/api", receive_timeout: 120_000)
  end

  def list_models do
    case Req.get(client(), url: "/tags") do
      {:ok, %{status: 200, body: %{"models" => models}}} ->
        {:ok, Enum.map(models, & &1["name"])}

      _ ->
        {:error, "Ollama nie odpowiada"}
    end
  end

  def generate(model, prompt) do
    case Req.post(client(),
           url: "/generate",
           json: %{model: model, prompt: prompt, stream: false}
         ) do
      {:ok, %{status: 200, body: %{"response" => resp}}} -> {:ok, resp}
      {:ok, %{status: 404}} -> {:error, "Model nie istnieje"}
      _ -> {:error, "Błąd API"}
    end
  end

  def pull_model(name) do
    Req.post!(client(),
      url: "/pull",
      json: %{name: name, stream: false},
      receive_timeout: 600_000
    )

    {:ok, "Pobrano"}
  end

  def show_model(name) do
    case Req.post(client(), url: "/show", json: %{name: name}) do
      {:ok, %{status: 200, body: body}} -> {:ok, body}
      _ -> {:error, "Błąd"}
    end
  end
end
