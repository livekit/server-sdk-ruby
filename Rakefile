require "bundler/gem_tasks"
require "rspec/core/rake_task"

RSpec::Core::RakeTask.new(:spec)

task default: %i[spec]

# The code generators are pinned in tools/: protoc's release in
# tools/protoc-version (the Generate Protobufs workflow installs the same one),
# and protoc-gen-twirp_ruby as a tool directive in tools/go.mod.
def protoc_gen_twirp_ruby
  path = Dir.chdir("tools") { `go tool -n protoc-gen-twirp_ruby`.strip }
  abort("could not build protoc-gen-twirp_ruby from tools/go.mod") unless $?.success? && !path.empty?
  path
end

def check_protoc_version
  want = File.read("tools/protoc-version").strip
  have = `protoc --version`.strip
  abort("protoc #{want} is required (tools/protoc-version), found: #{have}") unless have == "libprotoc #{want}"
end

desc "Generate protobuf stubs"
task :proto do
  check_protoc_version
  ok = system("protoc",
         # The full plugin name is required: protoc ignores a short
         # --plugin=twirp_ruby=... and falls back to the binary on PATH.
         "--plugin=protoc-gen-twirp_ruby=#{protoc_gen_twirp_ruby}",
         "--proto_path=protocol/protobufs",
         "--ruby_out=lib/livekit/proto",
         "--twirp_ruby_out=lib/livekit/proto",
         "-Iprotocol",
         "./protocol/protobufs/livekit_agent.proto",
         "./protocol/protobufs/livekit_agent_dispatch.proto",
         "./protocol/protobufs/livekit_egress.proto",
         "./protocol/protobufs/livekit_ingress.proto",
         "./protocol/protobufs/livekit_sip.proto",
         "./protocol/protobufs/livekit_metrics.proto",
         "./protocol/protobufs/livekit_models.proto",
         "./protocol/protobufs/livekit_room.proto",
         "./protocol/protobufs/livekit_rtc.proto",
         "./protocol/protobufs/livekit_webhook.proto",
         "./protocol/protobufs/livekit_connector.proto",
         "./protocol/protobufs/livekit_connector_twilio.proto",
         "./protocol/protobufs/livekit_connector_whatsapp.proto",
         "./protocol/protobufs/exposure/options.proto",
         "./protocol/protobufs/logger/options.proto")
  abort("protoc failed to generate protobuf stubs") unless ok
end
