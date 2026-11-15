defmodule Bonfire.UI.ValueFlows.AnonymousProcessStatusTest do
  @moduledoc """
  Marking a process finished changes someone else's work, so it needs a signed-in user who may change that process. A visitor without a session who sends the event through the plain `/LiveHandler` route must not change the process, and neither may a signed-in user it does not belong to.
  """

  use Bonfire.UI.ValueFlows.ConnCase, async: false

  import ValueFlows.Simulate, only: [fake_process!: 2]

  alias ValueFlows.Process.Processes

  setup do
    account = fake_account!()
    owner = fake_user!(account)
    process = fake_process!(owner, %{finished: false, is_public: true})

    {:ok, account: account, owner: owner, process: process}
  end

  defp finished?(process) do
    {:ok, process} = Processes.one(id: process.id)
    process.finished
  end

  test "a process can be marked finished (control)", %{process: process} do
    refute finished?(process)

    {:ok, _} = Processes.update(process, %{finished: true}, skip_boundary_check: true)

    assert finished?(process)
  end

  test "a visitor without a session cannot mark a process finished", %{process: process} do
    get(build_conn(), "/LiveHandler/ValueFlows.Process/status:finished?id=#{process.id}")

    refute finished?(process)
  end

  test "a signed-in user cannot update a process that belongs to someone else", %{
    account: account,
    process: process
  } do
    {:ok, view, _html} =
      live(conn(user: fake_user!(account), account: account), "/kanban/b/#{process.id}")

    # the board only holds the process once it has been searched
    render_keyup(view, "search", %{"key" => "Enter", "value" => ""})

    render_hook(view, "ValueFlows.Process:update", %{"process" => %{"note" => "taken over"}})

    {:ok, reloaded} = Processes.one(id: process.id)
    assert reloaded.note == process.note
  end
end
