defmodule AiChatbotTest do
  use ExUnit.Case
  doctest AiChatbot

  test "greets the world" do
    assert AiChatbot.hello() == :world
  end
end
