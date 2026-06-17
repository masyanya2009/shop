require 'net/http'
require 'uri'
require 'json'

class NovaPoshtaService
  API_URL = 'https://api.novaposhta.ua/v2.0/json/'

  def initialize
    @api_key = '98cdc4832fff49d8d5beaf4f8b9b4050'
  end

  def request_api(model, method, params = {})
    uri = URI.parse(API_URL)

    # Додаємо User-Agent, щоб обійти захист Cloudflare від ботів
    header = {
      'Content-Type' => 'application/json',
      'User-Agent' => 'Mozilla/5.0 (Windows NT 10.0; Win64; x64 AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36)'
    }

    body = {
      apiKey: @api_key,
      modelName: model,
      calledMethod: method,
      methodProperties: params
    }.to_json

    http = Net::HTTP.new(uri.host, uri.port)
    http.use_ssl = true

    request = Net::HTTP::Post.new(uri.request_uri, header)
    request.body = body

    begin
      response = http.request(request)

      if response.body.nil? || response.body.strip.empty?
        return { 'data' => [] }
      end

      JSON.parse(response.body)

    rescue JSON::ParserError
      { 'data' => [] }
    rescue StandardError
      { 'data' => [] }
    end
  end
end