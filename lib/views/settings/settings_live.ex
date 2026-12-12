defmodule Bonfire.UI.ValueFlows.SettingsLive do
  use Bonfire.UI.Common.Web, :live_view

  use AbsintheClient,
    schema: Bonfire.API.GraphQL.Schema,
    action: [mode: :internal]

  alias Bonfire.UI.ValueFlows.CreateUnitLive
  alias Bonfire.UI.ValueFlows.CreateValueCalculationLive
  alias Bonfire.UI.ValueFlows.CreateResourceSpecificationLive

  on_mount {LivePlugs, [Bonfire.UI.Me.LivePlugs.LoadCurrentUser]}

  def mount(_params, _session, socket) do
    settings_queries = settings_queries(socket)

    {:ok,
     assign(
       socket,
       page_title: l("Settings"),
       all_units: Bonfire.API.GraphQL.connection_nodes(e(settings_queries, :units, nil)),
       all_resources:
         Bonfire.API.GraphQL.connection_nodes(e(settings_queries, :resource_specifications, nil)),
       all_value_calculations:
         Bonfire.API.GraphQL.connection_nodes(e(settings_queries, :value_calculations, nil)),
       actions: e(settings_queries, :actions, [])
     )}
  end

  def handle_info({:add_unit, unit}, socket) do
    {:noreply,
     socket
     |> assign(all_units: [unit] ++ assigns(socket).all_units)
     |> assign_flash(:info, "Unit successfully created!")}
  end

  def handle_info({:add_resource_specification, resource}, socket) do
    {:noreply,
     socket
     |> assign(all_units: [resource] ++ assigns(socket).all_resources)
     |> assign_flash(:info, "Resource specification successfully created!")}
  end

  def handle_info({:add_vc, vc}, socket) do
    {:noreply,
     socket
     |> assign_flash(:info, "Value calculation successfully created!")
     |> assign(all_value_calculations: [vc] ++ assigns(socket).all_value_calculations)}
  end

  @graphql """
    {
      units(first: 100) {
        edges {
          node {
            id
            label
            symbol
          }
        }
      }
      actions {
        id
        label
      }
      resource_specifications(first: 100) {
        edges {
          node {
            id
            note
            name
            default_unit_of_effort {
              label
              id
            }
          }
        }
      }
      value_calculations(first: 100) {
        edges {
          node {
            id
            note
            name
          }
        }
      }
    }
  """

  def settings_queries(params \\ %{}, socket),
    do: liveql(socket, :settings_queries, params)
end
