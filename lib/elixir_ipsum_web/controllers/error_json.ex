defmodule ElixirIpsumWeb.ErrorJSON do
  def render(template, _assigns) do
    %{errors: [%{message: Phoenix.Controller.status_message_from_template(template)}]}
  end
end
