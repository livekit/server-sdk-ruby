require 'livekit'

RSpec.describe LiveKit::EgressServiceClient do
  subject(:client) do
    described_class.new('http://localhost:7880', api_key: 'key', api_secret: 's' * 32)
  end

  describe '#start_track_egress' do
    def request_for(output)
      request = nil
      allow(client).to receive(:rpc!) { |_, req, **| request = req }
      client.start_track_egress('room', output, 'TR_1')
      request
    end

    it 'sends a string as the websocket url' do
      request = request_for('wss://example.com/audio')
      expect(request.output).to eq(:websocket_url)
      expect(request.websocket_url).to eq('wss://example.com/audio')
    end

    it 'sends a DirectFileOutput as the file' do
      output = LiveKit::Proto::DirectFileOutput.new(filepath: 'track.ogg')
      request = request_for(output)
      expect(request.output).to eq(:file)
      expect(request.file).to eq(output)
    end
  end
end
