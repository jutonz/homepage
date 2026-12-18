defmodule ClientWeb.SessionResolverTest do
  use ClientWeb.ConnCase, async: true
  alias Client.TestUtils

  describe "current_user" do
    test "returns null if the user isn't logged in", %{conn: conn} do
      query = "{ getCurrentUser { id } }"

      res = conn |> post("/graphql", %{query: query}) |> json_response(200)

      %{"data" => %{"getCurrentUser" => current_user}} = res
      assert is_nil(current_user)
    end

    test "returns the user if the user is logged in", %{conn: conn} do
      conn = conn |> TestUtils.setup_current_user()
      query = "{ getCurrentUser { id } }"

      res = conn |> post("/graphql", %{query: query}) |> json_response(200)

      %{"data" => %{"getCurrentUser" => current_user}} = res
      refute is_nil(current_user)
      assert current_user["id"]
    end
  end

  describe "get_one_time_login_link" do
    test "builds the link on a known request host", %{conn: conn} do
      link = request_login_link(%{conn | host: "home.jutonz.com"})

      uri = URI.parse(link)
      assert uri.host == "home.jutonz.com"
      assert uri.path == "/api/login"
      assert %{"token" => _} = URI.decode_query(uri.query)
    end

    test "builds the link on the primary host for a primary request host", %{conn: conn} do
      link = request_login_link(%{conn | host: ClientWeb.Endpoint.host()})

      assert String.starts_with?(link, "#{ClientWeb.Endpoint.url()}/api/login?token=")
    end

    test "builds the link on the primary host for an unknown request host", %{conn: conn} do
      link = request_login_link(%{conn | host: "192.168.1.10"})

      assert String.starts_with?(link, "#{ClientWeb.Endpoint.url()}/api/login?token=")
    end
  end

  defp request_login_link(conn) do
    query = "{ getOneTimeLoginLink }"

    res =
      conn
      |> TestUtils.setup_current_user()
      |> post("/graphql", %{query: query})
      |> json_response(200)

    %{"data" => %{"getOneTimeLoginLink" => link}} = res
    link
  end
end
