defmodule Bonfire.UI.ValueFlows.AnonymousResourceSpecSelectTest do
  @moduledoc """
  Choosing a resource specification that does not exist yet creates it, so only a signed-in user may do that. A visitor without a session who sends a free-text name through the plain `/LiveHandler` route must leave no resource specification behind.
  """

  use Bonfire.UI.ValueFlows.ConnCase, async: false

  import Ecto.Query
  alias ValueFlows.Knowledge.ResourceSpecification

  setup do
    {:ok, name: "Anon Spec #{System.unique_integer([:positive])}"}
  end

  defp spec_exists?(name),
    do:
      Bonfire.Common.Config.repo().exists?(
        from(rs in ResourceSpecification, where: rs.name == ^name)
      )

  test "a signed-in user's free-text choice creates the resource specification (control)", %{
    name: name
  } do
    assert {^name, id} =
             ValueFlows.Knowledge.ResourceSpecification.LiveHandler.create_in_autocomplete(
               fake_user!(),
               name
             )

    assert is_binary(id)
    assert spec_exists?(name)
  end

  test "a visitor without a session creates no resource specification", %{name: name} do
    # the request may fail while the new specification is being published, what matters is whether one is left behind
    try do
      get(
        build_conn(),
        "/LiveHandler/ValueFlows.Knowledge.ResourceSpecification/select?" <>
          URI.encode_query(%{"id" => name, "name" => name})
      )
    rescue
      _ -> :ok
    end

    refute spec_exists?(name)
  end
end
