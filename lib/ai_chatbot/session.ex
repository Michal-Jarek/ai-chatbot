defmodule AiChatbot.Session do
  use GenServer

  defstruct model: nil, history: []

  def start_link(_opts) do
    GenServer.start_link(__MODULE__, %__MODULE__{}, name: __MODULE__)
  end

  def set_model(name), do: GenServer.cast(__MODULE__, {:set_model, name})
  def get_model, do: GenServer.call(__MODULE__, :get_model)
  def add_history(prompt, response), do: GenServer.cast(__MODULE__, {:add, prompt, response})
  def get_history, do: GenServer.call(__MODULE__, :get_history)

  # --- CALLBACKS | server  ---

  @impl true
  def init(state), do: {:ok, state}

  @impl true
  def handle_cast({:set_model, name}, state) do
    {:noreply, %{state | model: name}}
  end

  @impl true
  def handle_cast({:add, prompt, response}, state) do
    entry = %{"prompt" => prompt, "response" => response}
    {:noreply, %{state | history: [entry | state.history]}}
  end

  @impl true
  def handle_call(:get_model, _from, state), do: {:reply, state.model, state}

  @impl true
  def handle_call(:get_history, _from, state), do: {:reply, Enum.reverse(state.history), state}
end
