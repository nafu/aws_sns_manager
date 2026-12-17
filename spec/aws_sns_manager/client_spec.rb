# frozen_string_literal: true

require 'spec_helper'

describe AwsSnsManager::Client do
  describe '#message' do
    let(:client) { AwsSnsManager::Client.new(stub_responses: true) }
    let(:alert) { { 'title' => nil, 'subtitle' => nil, 'body' => 'Hi' } }

    around do |example|
      original = AwsSnsManager::Config.content_available_on_alerts
      example.run
      AwsSnsManager::Config.content_available_on_alerts = original
    end

    def aps(type, env = :prod)
      message = client.message('Hi', { sound: 'default' }, env, type)
      platform = env == :prod ? :APNS : :APNS_SANDBOX
      JSON.parse(message[platform])['aps']
    end

    context 'when content_available_on_alerts is false (default)' do
      it 'omits content-available from the pushes users see' do
        %i[prod dev].each do |env|
          expect(aps(:normal, env)).to eq(
            'alert' => alert, 'sound' => 'default', 'badge' => 1,
            'mutable-content' => 1
          )
          expect(aps(:nosound, env)).to eq(
            'alert' => alert, 'badge' => 1, 'mutable-content' => 1
          )
        end
      end

      it 'keeps content-available on silent pushes, which need it' do
        expect(aps(:silent)).to eq(
          'mutable-content' => 1, 'content-available' => 1
        )
      end
    end

    context 'when content_available_on_alerts is true' do
      before do
        AwsSnsManager.config do |config|
          config.content_available_on_alerts = true
        end
      end

      it 'adds content-available to every type' do
        %i[prod dev].each do |env|
          expect(aps(:normal, env)).to eq(
            'alert' => alert, 'sound' => 'default', 'badge' => 1,
            'mutable-content' => 1, 'content-available' => 1
          )
          expect(aps(:nosound, env)).to eq(
            'alert' => alert, 'badge' => 1,
            'mutable-content' => 1, 'content-available' => 1
          )
          expect(aps(:silent, env)).to eq(
            'mutable-content' => 1, 'content-available' => 1
          )
        end
      end
    end
  end

  describe '#send' do
    context 'when client arn is valid' do
      let(:client) do
        manager = AwsSnsManager::Client.new(stub_responses: true)
        manager.client.stub_responses(
          :publish, message_id: '606781ee-ff46-5f93-bd04-cc4ac4dd68c3'
        )
        manager
      end

      it 'should send SNS successfully' do
        # without message
        expect(client.send).to be true
        # with message
        expect(client.send('Hi')).to be true
      end
    end

    context 'when client arn is not valid' do
      let(:client) do
        manager = AwsSnsManager::Client.new(stub_responses: true)
        manager.client.stub_responses(
          :publish, 'InvalidParameter'
        )
        manager
      end

      let(:error) do
        begin
          client.send
        rescue => error
          # suppress for testing
        end
        error
      end

      it 'should raise Aws::SNS::Errors::InvalidParameter' do
        expect(error.class.name).to eq('Aws::SNS::Errors::InvalidParameter')
      end
    end
  end
end
