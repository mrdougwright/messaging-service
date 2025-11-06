defmodule MessagingService.Providers.EmailProvider do
  @moduledoc """
  Mock Email provider that simulates external API calls.
  Randomly returns errors (500, 429) to simulate real provider behavior.
  """

  require Logger

  @doc """
  Simulates sending an email to an external provider.
  Returns {:ok, provider_message_id} or {:error, reason}
  """
  def send_message(message_params) do
    Logger.info("Email Provider: Sending email", %{
      from: message_params.from,
      to: message_params.to,
      has_attachments: length(message_params.attachments || []) > 0
    })

    # Simulate network delay (email typically slower than SMS)
    Process.sleep(Enum.random(10..150))

    # Simulate provider responses (90% success, 5% rate limit, 5% server error)
    case Enum.random(1..100) do
      n when n <= 90 ->
        provider_id = "email_#{:rand.uniform(1_000_000)}"
        Logger.info("Email Provider: Successfully sent message #{provider_id}")
        {:ok, provider_id}

      n when n <= 95 ->
        Logger.warning("Email Provider: Rate limit hit (429)")
        {:error, :rate_limit}

      _ ->
        Logger.error("Email Provider: Server error (500)")
        {:error, :server_error}
    end
  end
end
