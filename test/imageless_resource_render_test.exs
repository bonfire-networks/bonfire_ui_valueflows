defmodule Bonfire.UI.ValueFlows.ImagelessResourceRenderTest do
  @moduledoc """
  A resource with no image URL renders, with no background image, in the resource page's hero, in the resource preview and in the resource list item.
  """
  use Bonfire.UI.ValueFlows.ConnCase, async: false
  use Surface.LiveViewTest

  @moduletag :ui

  alias Bonfire.UI.ValueFlows.ResourceHeroLive
  alias Bonfire.UI.ValueFlows.ResourceItemLive
  alias Bonfire.UI.ValueFlows.Preview.EconomicResourceLive

  defp resource(attrs),
    do:
      Map.merge(
        %{id: Needle.UID.generate(), name: "Imageless bike", note: "A note", conforms_to: nil},
        attrs
      )

  # an image whose media type is an external one has no URL of its own to show
  defp external_image, do: %{media_type: "link"}

  test "a resource with an image shows it as the background (control)" do
    resource = resource(%{image: %{url: "https://remote.local/bike.png"}})
    assigns = %{resource: resource}

    html =
      render_surface do
        ~F"""
        <ResourceHeroLive resource={@resource} />
        """
      end

    assert html =~ "https://remote.local/bike.png"
    assert html =~ "Imageless bike"
  end

  test "the hero renders a resource with no image" do
    assigns = %{resource: resource(%{})}

    html =
      render_surface do
        ~F"""
        <ResourceHeroLive resource={@resource} />
        """
      end

    assert html =~ "Imageless bike"
    refute html =~ "background-image"
  end

  test "the list item renders a resource with no image" do
    assigns = %{resource: resource(%{})}

    html =
      render_surface do
        ~F"""
        <ResourceItemLive resource={@resource} resource_url_prefix="/resource/" />
        """
      end

    assert html =~ "Imageless bike"
    refute html =~ "background-image"
  end

  test "the preview renders a resource whose image has no URL" do
    assigns = %{object: resource(%{image: external_image()})}

    html =
      render_surface do
        ~F"""
        <EconomicResourceLive object={@object} />
        """
      end

    assert html =~ "Imageless bike"
    refute html =~ "background-image"
  end

  test "the preview shows the image of a resource that has one (control)" do
    assigns = %{object: resource(%{image: %{path: "https://remote.local/bike one.png"}})}

    html =
      render_surface do
        ~F"""
        <EconomicResourceLive object={@object} />
        """
      end

    assert html =~ "https://remote.local/bike%20one.png"
  end
end
