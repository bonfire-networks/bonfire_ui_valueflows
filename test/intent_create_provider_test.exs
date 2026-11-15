defmodule Bonfire.UI.ValueFlows.IntentCreateProviderTest do
  @moduledoc """
  An intent names who provides or receives the thing. Creating an intent must not let a signed-in user name another user as its provider, since that puts an offer under someone else's name.
  """

  use Bonfire.UI.ValueFlows.ConnCase, async: false

  import Ecto.Query
  alias ValueFlows.Planning.Intent

  setup do
    account = fake_account!()
    me = fake_user!(account)
    other = fake_user!(fake_account!())

    {:ok,
     account: account, me: me, other: other, name: "Intent #{System.unique_integer([:positive])}"}
  end

  defp create_intent(ctx, extra) do
    {:ok, view, _html} = live(conn(user: ctx.me, account: ctx.ctx_account), "/feed")

    render_hook(
      view,
      "ValueFlows.Planning.Intent:create",
      Map.merge(%{"name" => ctx.name, "type" => "offer", "action_id" => "produce"}, extra)
    )

    Bonfire.Common.Config.repo().one(from(i in Intent, where: i.name == ^ctx.name))
  end

  test "an offer created without naming a provider is provided by its creator (control)", ctx do
    ctx = Map.put(ctx, :ctx_account, ctx.account)

    intent = create_intent(ctx, %{})

    assert intent
    assert intent.provider_id == ctx.me.id
  end

  test "a signed-in user cannot create an intent provided by another user", ctx do
    ctx = Map.put(ctx, :ctx_account, ctx.account)

    intent = create_intent(ctx, %{"provider" => ctx.other.id})

    refute intent && intent.provider_id == ctx.other.id
  end
end
