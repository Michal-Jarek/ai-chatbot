defmodule AiChatbot do
  alias AiChatbot.Ollama
  alias AiChatbot.Session

  def list do
    case Ollama.list_models() do
      {:ok, models} ->
        IO.inspect(models, label: "Dostępne modele")
        :ok

      {:error, msg} ->
        IO.puts(IO.ANSI.red() <> msg <> IO.ANSI.reset())
    end
  end

  def model(name) do
    {:ok, models} = Ollama.list_models()

    if name in models do
      Session.set_model(name)
      IO.puts("[Połączono z modelem #{name}]")
    else
      IO.puts("Model #{name} nie znaleziony na liście.")
    end
  end

  def ask(prompt) do
    current_model = Session.get_model()

    if current_model do
      IO.write("Myślę...")

      case Ollama.generate(current_model, prompt) do
        {:ok, response} ->
          IO.write("\r")
          Session.add_history(prompt, response)
          IO.puts(IO.ANSI.green() <> response <> IO.ANSI.reset())

        {:error, msg} ->
          IO.puts("Błąd: #{msg}")
      end
    else
      IO.puts("Najpierw wybierz model komendą: model 'nazwa'")
    end
  end

  def show(name) do
    case Ollama.show_model(name) do
      {:ok, info} -> IO.inspect(info)
      {:error, msg} -> IO.puts(msg)
    end
  end

  def pull(name) do
    Ollama.pull_model(name)
    IO.puts("[Pobrano model #{name}]")
  end

  def history do
    Session.get_history() |> IO.inspect(label: "Historia")
  end

  def main(args) do
    {opts, _, _} =
      OptionParser.parse(args,
        switches: [
          model: :string,
          prompt: :string,
          list: :boolean,
          show: :string,
          pull: :string
        ]
      )

    run_cli(opts)
  end

  defp run_cli(list: true), do: list()
  defp run_cli(show: name), do: show(name)
  defp run_cli(pull: name), do: pull(name)

  defp run_cli(model: model, prompt: prompt) do
    case Ollama.generate(model, prompt) do
      {:ok, resp} -> IO.puts(resp)
      {:error, err} -> IO.puts("Błąd: #{err}")
    end
  end

  defp run_cli(_) do
    IO.puts("Użycie: ./chatbot --list | --model X --prompt Y")
  end
end
