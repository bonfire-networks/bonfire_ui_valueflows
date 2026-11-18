defmodule Bonfire.UI.ValueFlows.HostileTextRenderTest do
  @moduledoc """
  Names and notes of ValueFlows things are written by users and kept as received, so they must never come out as raw HTML.
  """
  use Bonfire.UI.ValueFlows.ConnCase, async: false
  use Surface.LiveViewTest

  @moduletag :ui

  alias Bonfire.UI.ValueFlows.ResourceHeroLive
  alias Bonfire.UI.ValueFlows.Preview.EconomicEventLive
  alias Bonfire.UI.ValueFlows.EditDescriptionLive

  @payload "<img src=x onerror=alert(1)>"

  defp live_onerror?(html), do: html =~ ~r/<img[^>]*onerror/i

  defp resource(attrs),
    do:
      Map.merge(
        %{
          id: Needle.UID.generate(),
          name: "Bike",
          note: "A note",
          conforms_to: nil,
          image: %{url: "https://remote.local/bike.png"}
        },
        attrs
      )

  defp render_resource_hero(resource) do
    assigns = %{resource: resource}

    render_surface do
      ~F"""
      <ResourceHeroLive resource={@resource} />
      """
    end
  end

  defp render_event(event) do
    assigns = %{event: event}

    render_surface do
      ~F"""
      <EconomicEventLive object={@event} />
      """
    end
  end

  defp render_description(item) do
    assigns = %{item: item}

    render_surface do
      ~F"""
      <EditDescriptionLive item={@item} is_editable?={false} />
      """
    end
  end

  describe "resource hero" do
    test "a hostile name, spec name and note render without a live onerror" do
      for attrs <- [
            %{name: @payload},
            %{conforms_to: %{name: @payload, note: "spec"}},
            %{note: @payload}
          ] do
        refute live_onerror?(render_resource_hero(resource(attrs))), inspect(attrs)
      end
    end

    test "a plain name and note are shown (control)" do
      html = render_resource_hero(resource(%{name: "Cargo bike", note: "Seats two"}))
      assert html =~ "Cargo bike"
      assert html =~ "Seats two"
    end
  end

  describe "economic event preview" do
    test "a hostile note renders without a live onerror" do
      refute live_onerror?(render_event(%{id: "01HZZ0EventTEST", note: @payload}))
    end

    test "a plain note is shown (control)" do
      assert render_event(%{id: "01HZZ0EventTEST", note: "Picked up"}) =~ "Picked up"
    end
  end

  describe "description" do
    test "a hostile note renders without a live onerror" do
      refute live_onerror?(render_description(%{id: "01HZZ0DescTEST", note: @payload}))
    end

    test "a plain note is shown (control)" do
      assert render_description(%{id: "01HZZ0DescTEST", note: "Some **bold** words"}) =~
               "<strong>bold</strong>"
    end
  end
end
