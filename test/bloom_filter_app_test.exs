defmodule BloomFilterAPPTest do
  use ExUnit.Case
  doctest BloomFilterAPP

  test "greets the world" do
    assert BloomFilterAPP.hello() == :world
  end
end
