defmodule MessagingService.Providers.SmsProvider do
  @moduledoc """
  Mock SMS/MMS provider that simulates external API calls.
  Randomly returns errors (500, 429) to simulate real provider behavior.
  """

  require Logger

  @doc """
  Simulates sending an SMS or MMS message to an external provider.
  Returns {:ok, provider_message_id} or {:error, reason}
  """
  def send_message(message_params) do
    Logger.info("SMS Provider: Sending #{message_params.type} message", %{
      from: message_params.from,
      to: message_params.to,
      type: message_params.type
    })

    # Simulate network delay
    Process.sleep(Enum.random(10..100))

    # Simulate provider responses (90% success, 5% rate limit, 5% server error)
    case Enum.random(1..100) do
      n when n <= 90 ->
        provider_id = "sms_#{:rand.uniform(1_000_000)}"
        Logger.info("SMS Provider: Successfully sent message #{provider_id}")
        {:ok, provider_id}

      n when n <= 95 ->
        Logger.warning("SMS Provider: Rate limit hit (429)")
        {:error, :rate_limit}

      _ ->
        Logger.error("SMS Provider: Server error (500)")
        {:error, :server_error}
    end
  end
end
